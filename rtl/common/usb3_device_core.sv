//==============================================================================
// Module Name  : usb3_device_core
// Description  : USB 3.2 device protocol core with optional Gen2 Bulk pairs.
//                - Instantiates the hand-written link layer.
//                - EP0 control endpoint with the standard device requests needed
//                  for enumeration (GET_DESCRIPTOR, SET_ADDRESS,
//                  SET_CONFIGURATION, GET_STATUS, GET_CONFIGURATION,
//                  GET_INTERFACE, SET_INTERFACE, SET/CLEAR_FEATURE),
//                  vendor IN/OUT requests, optional CDC-ACM class requests,
//                  multi-packet control data stages and EP1/EP2/EP3
//                  ENDPOINT_HALT.
//                - Bulk OUT endpoint (EP2) with MAX_BURST (8/16) 1024-byte
//                  packet slots; each DPP is acknowledged with the free-slot
//                  count and slots are drained to the user stream.
//                - Bulk IN endpoint (EP1) with MAX_BURST (8/16) 1024-byte
//                  packet slots; supports Seq/NumP windows, multi-DPH bursts,
//                  EOB, short packets, NRDY/ERDY flow control and optional
//                  automatic ZLP after exact 1024-byte CDC-ACM packets.
//                - Optional CDC-ACM Interrupt IN endpoint (EP3) with NRDY
//                  notification behavior and CDC class request handling.
//                - TX response arbitration for TP/DP headers and their DPPs.
//                  TP jobs may occupy the four TX header buffers; DP jobs hold
//                  their DPP source until the link layer reports tx_dpp_done.
//                - Received DPP payloads and end markers are queued in a
//                  2048-entry FIFO so multiple consecutive DPHs can be accepted
//                  while the protocol layer processes one DPP at a time.
//                - Descriptor ROM provided by usb3_ep0_rom.
//                - Exposes link-layer LGO_U1/U2/U3 handshakes and remote
//                  wakeup request (SET_FEATURE DEVICE_REMOTE_WAKEUP plus
//                  pending Bulk IN data).
//                - Reference-style EP0 class/vendor handler interface
//                  (req_setup/req_valid, req_stall, req_in, req_out, req_done).
//                  The handler can return up to 2048 bytes (512 words); the
//                  reference buffer is 512 bytes (128 words).
//                Limitations: complete Bulk retry edge cases, HotReset.Exit,
//                Compliance patterns and Loopback master remain incomplete.
// Clock Domain : sys_clk (125 MHz).
// Reset Type   : rst or link_reset, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_device_core #(
    parameter bit WITH_LPM            = 1'b1,
    parameter int MAX_BURST           = 8,
    parameter int BULK_IN_IDLE_CYCLES = 64,
    parameter bit ENABLE_CDC          = 1'b0,
    parameter int CDC_ZLP_IDLE_CYCLES = 12500,
    parameter bit WITH_SSP            = 1'b0,
    parameter bit WITH_FAST_TX_LC     = 1'b0,
    parameter bit WIDE_BULK           = 1'b0,
    parameter logic [1:0] BULK_T2_HOLD = 2'd0,
    parameter bit QUAD_TX = 1'b0
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        link_reset,
    input  wire        u0,
    input  wire        gen2_active,

    // PHY link interface.
    input  wire        phy_rx_valid,
    input  wire [31:0] phy_rx_data,
    input  wire [3:0]  phy_rx_ctrl,
    input  wire        phy_lc_valid,
    output wire        phy_lc_ready,
    input  wire [31:0] phy_lc_data,
    output wire        phy_tx_valid,
    input  wire        phy_tx_ready,
    output wire [31:0] phy_tx_data,
    output wire [3:0]  phy_tx_ctrl,
    output wire        phy_tx_first,
    output wire        phy_tx_last,
    output wire        phy_tx_lc_valid,
    input  wire        phy_tx_lc_ready = 1'b0,
    output wire [31:0] phy_tx_lc_data,

    // User endpoint streams. Only the final beat may have a partial keep;
    // valid bytes are contiguous starting at byte zero.
    output wire        bulk_out_valid,
    input  wire        bulk_out_ready,
    output wire [(WIDE_BULK ? 64 : 32)-1:0] bulk_out_data,
    output wire [(WIDE_BULK ? 8 : 4)-1:0]   bulk_out_keep,
    output wire        bulk_out_last,
    input  wire        bulk_in_valid,
    output wire        bulk_in_ready,
    input  wire [(WIDE_BULK ? 64 : 32)-1:0] bulk_in_data,
    input  wire [(WIDE_BULK ? 8 : 4)-1:0]   bulk_in_keep,
    input  wire        bulk_in_last,
    input  wire        bulk_in_flush,

    // EP0 class/vendor request handler interface.
    output wire        ep0_req_setup,
    output wire        ep0_req_valid,
    output wire [7:0]  ep0_req_type,
    output wire [7:0]  ep0_req_request,
    output wire [15:0] ep0_req_value,
    output wire [15:0] ep0_req_index,
    output wire [15:0] ep0_req_length,
    input  wire        ep0_req_stall,
    input  wire        ep0_req_in_valid,
    output wire        ep0_req_in_ready,
    input  wire [31:0] ep0_req_in_data,
    input  wire [3:0]  ep0_req_in_be,
    input  wire        ep0_req_in_last,
    output wire        ep0_req_out_valid,
    output wire [31:0] ep0_req_out_data,
    output wire [3:0]  ep0_req_out_be,
    output wire        ep0_req_out_last,
    output wire        ep0_req_done,

    output wire        link_activity,
    output wire        recovery_req,
    output wire        usb_configured,
    output wire        lgo_u1,
    output wire        lgo_u2,
    output wire        lgo_u3,
    output wire        lpma,
    output wire        tx_pending,
    output wire [7:0]  u2_timeout,
    output wire        remote_wakeup_req,
    output wire        u1_enable,
    output wire        u2_enable,

    // Optional second payload dword, sharing the low dword handshake.
    input  wire        phy_rx_hi_valid = 1'b0,
    input  wire [31:0] phy_rx_hi_data  = 32'd0,
    output wire        phy_tx_hi_valid,
    output wire [31:0] phy_tx_hi_data,
    output wire        phy_tx_quad_valid,
    output wire [63:0] phy_tx_quad_data
);
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    // -------------------------------------------------------------------------
    // Link layer.
    // -------------------------------------------------------------------------
    wire        link_rx_hp_valid;
    wire [31:0] link_rx_hp_dw0, link_rx_hp_dw1, link_rx_hp_dw2;
    wire        link_rx_dpp_valid;
    wire [31:0] link_rx_dpp_data;
    wire        link_rx_dpp_hi_valid;
    wire [31:0] link_rx_dpp_hi_data;
    wire [2:0]  link_rx_dpp_bytes;
    wire        link_rx_dpp_last;
    wire        link_rx_dpp_done;
    wire        link_rx_dpp_ok;
    wire        link_tx_hp_ready;
    wire        link_tx_hp_busy;
    wire        link_tx_dpp_ready;
    wire        link_tx_dpp_done;
    wire        link_recovery_req;
    wire        link_lpma;
    wire        link_tx_pending;
    wire [7:0]  link_u2_timeout;

    logic       proto_release_q;
    wire        link_rx_hp_release;

    logic       tx_hp_valid_w;
    logic [31:0] tx_hp_dw0_w, tx_hp_dw1_w, tx_hp_dw2_w;
    logic       tx_hp_dpp_w;
    logic       tx_dpp_valid_w;
    logic [31:0] tx_dpp_data_w;
    wire        tx_dpp_hi_valid_w;
    wire [31:0] tx_dpp_hi_data_w;
    wire        tx_dpp_quad_valid_w;
    wire [63:0] tx_dpp_quad_data_w;
    logic [2:0] tx_dpp_bytes_w;
    logic       tx_dpp_last_w;

    // Received DPP FIFO: decouples the Link Layer DPP parser from the
    // protocol layer's one-DPP-at-a-time capture path. Preserve bits 37:0
    // for EP0 and completion markers, prefixing {hi_valid, hi_data} if wide.
    localparam int DPP_FIFO_WIDTH = WIDE_BULK ? 71 : 38;
    wire        dpp_fifo_s_valid;
    wire [37:0] dpp_fifo_s_lo;
    wire [DPP_FIFO_WIDTH-1:0] dpp_fifo_s_data;
    wire        dpp_fifo_s_ready;
    wire        dpp_fifo_valid;
    wire [DPP_FIFO_WIDTH-1:0] dpp_fifo_data;
    wire        dpp_fifo_hi_valid;
    wire        dpp_word_accept;

    usb3_link #(
        .WITH_LPM        (WITH_LPM),
        .WITH_FAST_TX_LC (WITH_FAST_TX_LC)
    ) u_link (
        .t2_hold      ((WIDE_BULK && !ENABLE_CDC) ? BULK_T2_HOLD : 2'd0),
        .clk          (clk),
        .rst          (rst),
        .link_reset   (link_reset),
        .u0           (u0),
        .gen2_active  (gen2_active),
        .phy_rx_valid (phy_rx_valid),
        .phy_rx_data  (phy_rx_data),
        .phy_rx_hi_valid (WIDE_BULK && gen2_active && phy_rx_hi_valid),
        .phy_rx_hi_data  (phy_rx_hi_data),
        .phy_rx_ctrl  (phy_rx_ctrl),
        .phy_lc_valid (phy_lc_valid),
        .phy_lc_ready (phy_lc_ready),
        .phy_lc_data  (phy_lc_data),
        .phy_tx_valid (phy_tx_valid),
        .phy_tx_ready (phy_tx_ready),
        .phy_tx_data  (phy_tx_data),
        .phy_tx_hi_valid (phy_tx_hi_valid),
        .phy_tx_hi_data  (phy_tx_hi_data),
        .phy_tx_quad_valid (phy_tx_quad_valid),
        .phy_tx_quad_data  (phy_tx_quad_data),
        .phy_tx_ctrl  (phy_tx_ctrl),
        .phy_tx_first (phy_tx_first),
        .phy_tx_last  (phy_tx_last),
        .phy_tx_lc_valid (phy_tx_lc_valid),
        .phy_tx_lc_ready (phy_tx_lc_ready),
        .phy_tx_lc_data  (phy_tx_lc_data),
        .rx_hp_valid  (link_rx_hp_valid),
        .rx_hp_dw0    (link_rx_hp_dw0),
        .rx_hp_dw1    (link_rx_hp_dw1),
        .rx_hp_dw2    (link_rx_hp_dw2),
        .rx_dpp_valid (link_rx_dpp_valid),
        .rx_dpp_data  (link_rx_dpp_data),
        .rx_dpp_hi_valid (link_rx_dpp_hi_valid),
        .rx_dpp_hi_data  (link_rx_dpp_hi_data),
        .rx_dpp_bytes (link_rx_dpp_bytes),
        .rx_dpp_last  (link_rx_dpp_last),
        .rx_dpp_done  (link_rx_dpp_done),
        .rx_dpp_ok    (link_rx_dpp_ok),
        .rx_hp_release(link_rx_hp_release),
        .tx_hp_valid  (tx_hp_valid_w),
        .tx_hp_ready  (link_tx_hp_ready),
        .tx_hp_busy   (link_tx_hp_busy),
        .tx_hp_dw0    (tx_hp_dw0_w),
        .tx_hp_dw1    (tx_hp_dw1_w),
        .tx_hp_dw2    (tx_hp_dw2_w),
        .tx_hp_dpp    (tx_hp_dpp_w),
        .tx_dpp_valid (tx_dpp_valid_w),
        .tx_dpp_ready (link_tx_dpp_ready),
        .tx_dpp_data  (tx_dpp_data_w),
        .tx_dpp_hi_valid (tx_dpp_hi_valid_w),
        .tx_dpp_hi_data  (tx_dpp_hi_data_w),
        .tx_dpp_quad_valid (tx_dpp_quad_valid_w),
        .tx_dpp_quad_data  (tx_dpp_quad_data_w),
        .tx_dpp_bytes (tx_dpp_bytes_w),
        .tx_dpp_last  (tx_dpp_last_w),
        .tx_dpp_done  (link_tx_dpp_done),
        .link_activity(link_activity),
        .recovery_req (link_recovery_req),
        .lgo_u1       (lgo_u1),
        .lgo_u2       (lgo_u2),
        .lgo_u3       (lgo_u3),
        .lpma         (link_lpma),
        .tx_pending   (link_tx_pending)
        ,.u2_timeout  (link_u2_timeout)
    );
    assign recovery_req = link_recovery_req;
    assign lpma = link_lpma;
    assign tx_pending = link_tx_pending;
    assign u2_timeout = link_u2_timeout;

    // -------------------------------------------------------------------------
    // Protocol state.
    // -------------------------------------------------------------------------
    wire rst_p = rst | link_reset;

    assign dpp_fifo_s_valid = link_rx_dpp_valid | link_rx_dpp_done;
    assign dpp_fifo_s_lo    = link_rx_dpp_done ?
                              {1'b0, 1'b1, link_rx_dpp_ok, 3'd0, 32'd0} :
                              {link_rx_dpp_last, 1'b0, 1'b0,
                               link_rx_dpp_bytes, link_rx_dpp_data};

    if (WIDE_BULK) begin : g_dpp_pair
        assign dpp_fifo_s_data = {gen2_active && link_rx_dpp_hi_valid && !link_rx_dpp_done,
                                  link_rx_dpp_hi_data, dpp_fifo_s_lo};
        assign dpp_fifo_hi_valid = dpp_fifo_data[70];
    end else begin : g_dpp_single
        assign dpp_fifo_s_data = dpp_fifo_s_lo;
        assign dpp_fifo_hi_valid = 1'b0;
    end

    usb3_dpp_fifo #(
        .DATA_WIDTH (DPP_FIFO_WIDTH)
    ) u_dpp_fifo (
        .clk     (clk),
        .rst     (rst_p),
        .s_valid (dpp_fifo_s_valid),
        .s_data  (dpp_fifo_s_data),
        .s_ready (dpp_fifo_s_ready),
        .m_valid (dpp_fifo_valid),
        .m_ready (dpp_word_accept),
        .m_data  (dpp_fifo_data)
    );

    logic [6:0] dev_addr_q;
    logic       configured_q;
    assign usb_configured = configured_q;

    // Current received header fields.
    logic [4:0]  cur_type_q;
    logic [3:0]  cur_ept_q;
    logic        cur_dir_q, cur_setup_q, cur_retry_q;
    logic [4:0]  cur_seq_q, cur_tp_seq_q, cur_nump_q;
    logic [3:0]  cur_subtype_q;
    logic [15:0] cur_len_q;
    logic        hp_pending_q;

    // DPP sink.
    localparam logic [2:0] DPP_NONE     = 3'd0;
    localparam logic [2:0] DPP_EP0_SETUP = 3'd1;
    localparam logic [2:0] DPP_EP0_OUT  = 3'd2;
    localparam logic [2:0] DPP_BULK_OUT = 3'd3;
    localparam logic [2:0] DPP_IGNORE   = 3'd4;
    localparam logic [2:0] DPP_BO_HALT  = 3'd5;
    logic [2:0] dpp_sink_q;
    logic       dp_done_q, dp_ok_q;
    assign dpp_word_accept = dpp_fifo_valid && (dpp_sink_q != DPP_NONE) &&
                             !dp_done_q;
    logic [2:0] setup_word_idx_q;
    logic [31:0] setup_word0_q, setup_word1_q;

    // EP0 control state.
    localparam logic [2:0] E0_IDLE         = 3'd0;
    localparam logic [2:0] E0_WAIT_SETUP_DPP = 3'd1;
    localparam logic [2:0] E0_WAIT_IN_REQ  = 3'd2;
    localparam logic [2:0] E0_WAIT_STATUS  = 3'd3;
    localparam logic [2:0] E0_WAIT_STALL_STAGE = 3'd4;
    localparam logic [2:0] E0_HANDLER_WAIT = 3'd5;
    logic [2:0]  ep0_state_q;
    logic        ep0_stall_q;
    logic        ep0_is_set_address_q;
    logic [6:0]  ep0_set_address_value_q;
    logic        ep0_is_set_config_q;
    logic [7:0]  ep0_set_config_value_q;
    logic        remote_wakeup_enable_q;
    logic        u1_enable_q, u2_enable_q;
    logic        ep1_reset_seq_q, ep2_reset_seq_q;
    logic        ep0_resp_is_rom_q;
    logic        ep0_resp_is_handler_q;
    logic [5:0]  ep0_rom_base_q;
    logic [31:0] ep0_misc_word_q;
    logic [15:0] ep0_resp_len_q;
    logic [15:0] ep0_data_remaining_q;
    logic [9:0]  ep0_send_word_q;
    logic [15:0] ep0_send_remaining_q;
    logic        ep0_parse_pending_q;
    logic        ep0_is_handler_q;
    logic        ep0_req_valid_q, ep0_req_setup_q, ep0_handler_new_q;
    logic        ep0_handler_resp_ready_q;
    logic [9:0]  ep0_handler_words_q;
    logic [15:0] ep0_handler_len_q;
    logic        ep0_in_req_q;
    logic [4:0]  ep0_in_req_seq_q;
    logic        ep0_req_done_q;
    logic [31:0] ep0_handler_mem [0:511];

    assign u1_enable = u1_enable_q;
    assign u2_enable = u2_enable_q;

    // EP0 TX pending jobs.
    logic        ep0_tp_pend_q;
    logic [3:0]  ep0_tp_subtype_q;
    logic [4:0]  ep0_tp_nump_q, ep0_tp_seq_q;
    logic        ep0_tp_retry_q;
    logic [6:0]  ep0_tp_addr_q;
    logic        ep0_dp_pend_q;
    logic [4:0]  ep0_dp_seq_q;
    logic [15:0] ep0_dp_len_q;

    // Parameterized Bulk endpoint buffer geometry (8 or 16 x 1024-byte slots).
    localparam int SLOT_BITS = $clog2(MAX_BURST);
    localparam int PTR_BITS  = SLOT_BITS + 1;
    localparam int MEM_WORDS = MAX_BURST * 256;
    // Slot offsets always count dwords, even for 64-bit user streams.
    localparam logic [8:0] USER_DWORDS = WIDE_BULK ? 9'd2 : 9'd1;
    localparam int USER_BYTES = WIDE_BULK ? 8 : 4;
    localparam logic [PTR_BITS-1:0] MAX_BURST_PTR = MAX_BURST[PTR_BITS-1:0];
    localparam logic [PTR_BITS-1:0] PTR_ONE       = {{(PTR_BITS-1){1'b0}}, 1'b1};
    localparam logic [4:0]          MAX_BURST_U5  = MAX_BURST[4:0];
    localparam logic [10:0]         BI_IDLE_LIMIT = BULK_IN_IDLE_CYCLES[10:0];

    // Bulk OUT endpoint state: MAX_BURST x 1024-byte packet slots (BRAM).
    logic        bo_receiving_q;
    logic        bo_drain_active_q;
    logic [15:0] bo_len_q;
    logic [15:0] bo_drain_len_q;
    logic [4:0]  bo_seq_q;
    logic [4:0]  bo_recv_seq_q;
    logic        bo_ok_q;
    logic [PTR_BITS-1:0] bo_wr_ptr_q, bo_rd_ptr_q;
    logic [8:0]  bo_wr_idx_q, bo_rd_idx_q, bo_word_count_q;
    logic        bo_tp_pend_q;
    logic [3:0]  bo_tp_subtype_q;
    logic [4:0]  bo_tp_nump_q, bo_tp_seq_q;
    logic        bo_tp_retry_q;
    logic        bo_halt_pending_q;
    logic        bo_need_erdy_q;
    // 4-entry Bulk OUT DPH metadata FIFO so Bulk OUT headers can release
    // usb3_link's RX Header Buffer immediately (within 2 cycles) instead of
    // blocking LCRD and subsequent Bulk IN ACK TPs for an entire 1024 B DPP.
    logic [4:0]  bo_hdr_seq_mem  [0:3];
    logic [15:0] bo_hdr_len_mem  [0:3];
    logic        bo_hdr_halt_mem [0:3];
    logic [1:0]  bo_hdr_wr_q, bo_hdr_rd_q;
    logic [2:0]  bo_hdr_cnt_q;
    logic [15:0] bo_len_mem [0:MAX_BURST-1];

    // Bulk IN endpoint state: MAX_BURST x 1024-byte packet slots (BRAM).
    logic [15:0] bi_len_mem [0:MAX_BURST-1];
    logic [PTR_BITS-1:0] bi_wr_ptr_q, bi_ack_ptr_q, bi_snd_ptr_q;
    logic [4:0]  bi_ack_seq_q;
    logic [4:0]  bi_win_seq_q, bi_win_nump_q;
    logic        bi_fc_eob_q, bi_fc_data_q, bi_fc_short_q;
    logic [10:0] bi_wr_idle_q;
    logic        bi_need_zlp_q;
    logic [13:0] bi_zlp_timer_q;
    logic [8:0]  bi_wr_idx_q, bi_send_word_q;
    logic [11:0] bi_byte_count_q;
    logic        bi_dp_pend_q;
    logic [4:0]  bi_dp_seq_q;
    logic [15:0] bi_dp_len_q;
    logic        bi_dp_eob_q;
    logic [SLOT_BITS-1:0] bi_dp_slot_q;
    logic [15:0] bi_send_remaining_q;
    logic        bi_send_zlp_q;
    logic [SLOT_BITS-1:0] bi_send_slot_q;
    logic        bi_tp_pend_q;
    logic [3:0]  bi_tp_subtype_q;
    logic [4:0]  bi_tp_nump_q;
    logic        ep1_halt_q, ep2_halt_q;

    // CDC-ACM ZLP idle threshold and EP3 Interrupt IN notification endpoint state.
    localparam logic [13:0]             CDC_ZLP_LIMIT     = CDC_ZLP_IDLE_CYCLES[13:0];
    logic        ep3_halt_q;
    logic        cdc_int_tp_pend_q;
    logic [3:0]  cdc_int_tp_subtype_q;

    // Job arbiter.
    localparam logic [2:0] JK_EP0_TP     = 3'd0;
    localparam logic [2:0] JK_EP0_DP     = 3'd1;
    localparam logic [2:0] JK_BO_TP      = 3'd2;
    localparam logic [2:0] JK_CDC_INT_TP = 3'd3;
    localparam logic [2:0] JK_BI_TP      = 3'd4;
    localparam logic [2:0] JK_BI_DP      = 3'd5;
    logic        job_inprogress_q;
    logic [2:0]  job_kind_q;
    logic        job_dpp_q, job_release_rx_q;

    function automatic logic [2:0] popcount4(input logic [3:0] v);
        popcount4 = {2'b00, v[0]} + {2'b00, v[1]} + {2'b00, v[2]} + {2'b00, v[3]};
    endfunction

    function automatic logic [3:0] bytes_to_be(input logic [2:0] n);
        case (n)
            3'd1: bytes_to_be = 4'h1;
            3'd2: bytes_to_be = 4'h3;
            3'd3: bytes_to_be = 4'h7;
            3'd4: bytes_to_be = 4'hF;
            default: bytes_to_be = 4'h0;
        endcase
    endfunction

    // Descriptor ROM.
    logic [5:0]  rom_addr;
    wire  [31:0] rom_data;
    usb3_ep0_rom #(
        .WITH_LPM      (WITH_LPM),
        .MAX_BURST     (MAX_BURST),
        .ENABLE_CDC    (ENABLE_CDC),
        .WITH_SSP      (WITH_SSP)
    ) u_ep0_rom (
        .addr (rom_addr),
        .data (rom_data)
    );

    // -------------------------------------------------------------------------
    // Pending job selection and header construction.
    // -------------------------------------------------------------------------
    logic       sel_valid;
    logic [2:0] sel_kind;
    logic       sel_dpp;
    logic [6:0] sel_addr;
    wire        bi_retry_cancel_w;

    always_comb begin
        sel_valid = 1'b1;
        sel_kind  = JK_EP0_TP;
        if (ep0_tp_pend_q) begin
            sel_kind = JK_EP0_TP;
        end else if (ep0_dp_pend_q) begin
            sel_kind = JK_EP0_DP;
        end else if (bo_tp_pend_q) begin
            sel_kind = JK_BO_TP;
        end else if (ENABLE_CDC && cdc_int_tp_pend_q) begin
            sel_kind = JK_CDC_INT_TP;
        end else if (bi_tp_pend_q) begin
            sel_kind = JK_BI_TP;
        end else if (bi_dp_pend_q && !bi_retry_cancel_w) begin
            sel_kind = JK_BI_DP;
        end else begin
            sel_valid = 1'b0;
        end
    end

    always_comb begin
        tx_hp_valid_w = 1'b0;
        tx_hp_dw0_w   = 32'h0000_0000;
        tx_hp_dw1_w   = 32'h0000_0000;
        tx_hp_dw2_w   = 32'h0000_0000;
        tx_hp_dpp_w   = 1'b0;
        sel_dpp       = 1'b0;
        sel_addr      = dev_addr_q;
        case (sel_kind)
            JK_EP0_TP: begin
                sel_addr     = ep0_tp_addr_q;
                tx_hp_dw0_w  = {sel_addr, 20'b0, TYPE_TP};
                tx_hp_dw1_w  = usb3_tp_dw1(ep0_tp_subtype_q, 4'd0, 1'b0,
                                           ep0_tp_nump_q, ep0_tp_seq_q,
                                           ep0_tp_retry_q);
            end
            JK_EP0_DP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_DP};
                tx_hp_dw1_w  = usb3_dph_dw1(ep0_dp_seq_q, 4'd0, 1'b1,
                                            ep0_dp_len_q, 1'b0, 1'b0);
                sel_dpp      = 1'b1;
            end
            JK_BO_TP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_TP};
                tx_hp_dw1_w  = usb3_tp_dw1(bo_tp_subtype_q, 4'd2, 1'b0,
                                           bo_tp_nump_q, bo_tp_seq_q,
                                           bo_tp_retry_q);
            end
            JK_CDC_INT_TP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_TP};
                tx_hp_dw1_w  = usb3_tp_dw1(cdc_int_tp_subtype_q, 4'd3, 1'b1,
                                           5'd0, 5'd0, 1'b0);
            end
            JK_BI_DP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_DP};
                tx_hp_dw1_w  = usb3_dph_dw1(bi_dp_seq_q, 4'd1, 1'b1,
                                            bi_dp_len_q, bi_dp_eob_q, 1'b0);
                sel_dpp      = 1'b1;
            end
            JK_BI_TP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_TP};
                tx_hp_dw1_w  = usb3_tp_dw1(bi_tp_subtype_q, 4'd1, 1'b1,
                                           bi_tp_nump_q, 5'd0, 1'b0);
            end
            default: ;
        endcase
        tx_hp_valid_w = sel_valid & (~job_inprogress_q | ~sel_dpp);
        tx_hp_dpp_w = sel_dpp;
    end

    wire job_accept    = tx_hp_valid_w & link_tx_hp_ready;
    wire job_accept_dp = job_accept & sel_dpp;
    wire job_accept_tp = job_accept & ~sel_dpp;
    wire job_done_dp   = job_inprogress_q & link_tx_dpp_done;
    wire job_done      = job_done_dp;
    assign link_rx_hp_release = proto_release_q |
                                (job_accept_tp & (sel_kind == JK_EP0_TP)) |
                                (job_done_dp & job_release_rx_q);

    // -------------------------------------------------------------------------
    // RX header processing (one cycle after the link layer's pulse).
    // -------------------------------------------------------------------------
    logic cur_is_dp_q;

    // -------------------------------------------------------------------------
    // EP0 DPP data generation.
    // -------------------------------------------------------------------------
    logic [5:0]  ep0_rom_addr;
    always_comb begin
        ep0_rom_addr = ep0_rom_base_q + ep0_send_word_q[5:0];
    end
    assign rom_addr = ep0_rom_addr;

    wire ep0_dpp_valid = job_inprogress_q & (job_kind_q == JK_EP0_DP) &
                         (ep0_send_remaining_q != 16'd0);
    wire [2:0] ep0_dpp_bytes = (ep0_send_remaining_q >= 16'd4) ? 3'd4 :
                               ep0_send_remaining_q[2:0];
    wire ep0_dpp_last = (ep0_send_remaining_q <= 16'd4);
    wire [31:0] ep0_handler_data =
        ep0_handler_mem[ep0_send_word_q[8:0]];
    wire [31:0] ep0_dpp_data =
        ep0_resp_is_rom_q ? rom_data :
        ep0_resp_is_handler_q ? ep0_handler_data :
        (ep0_misc_word_q >> (8 * ep0_send_word_q[1:0]));
    wire [15:0] ep0_first_chunk_w =
        (ep0_resp_len_q > 16'd512) ? 16'd512 : ep0_resp_len_q;
    wire [15:0] ep0_first_rem_w = ep0_resp_len_q - ep0_first_chunk_w;
    wire [15:0] ep0_next_chunk_w =
        (ep0_data_remaining_q > 16'd512) ? 16'd512 : ep0_data_remaining_q;
    wire [15:0] ep0_next_rem_w = ep0_data_remaining_q - ep0_next_chunk_w;

    // Request handler interface.
    assign ep0_req_setup   = ep0_req_setup_q;
    assign ep0_req_valid   = ep0_req_valid_q;
    assign ep0_req_type    = setup_word0_q[7:0];
    assign ep0_req_request = setup_word0_q[15:8];
    assign ep0_req_value   = setup_word0_q[31:16];
    assign ep0_req_index   = setup_word1_q[15:0];
    assign ep0_req_length  = setup_word1_q[31:16];
    assign ep0_req_in_ready = ep0_is_handler_q && ep0_req_valid_q &&
                              !ep0_handler_resp_ready_q &&
                              (ep0_handler_words_q < 10'd512);
    assign ep0_req_out_valid = dpp_word_accept &&
                               (dpp_sink_q == DPP_EP0_OUT) &&
                               ep0_is_handler_q && !dpp_fifo_data[36] &&
                               !setup_word0_q[7];
    assign ep0_req_out_data = dpp_fifo_data[31:0];
    assign ep0_req_out_last = dpp_fifo_data[37];
    assign ep0_req_out_be   = ep0_req_out_last ?
                              bytes_to_be(dpp_fifo_data[34:32]) : 4'hF;
    assign ep0_req_done     = ep0_req_done_q;
    wire ep0_stall_eff = ep0_stall_q | (ep0_is_handler_q & ep0_req_stall);
    wire [15:0] ep0_handler_eff_len_w =
        (setup_word1_q[31:16] < ep0_handler_len_q) ?
        setup_word1_q[31:16] : ep0_handler_len_q;
    wire [15:0] ep0_handler_first_chunk_w =
        (ep0_handler_eff_len_w > 16'd512) ? 16'd512 :
        ep0_handler_eff_len_w;
    wire [15:0] ep0_handler_first_rem_w =
        ep0_handler_eff_len_w - ep0_handler_first_chunk_w;

    // -------------------------------------------------------------------------
    // Bulk IN DPP data generation (supports 0-byte ZLP when ENABLE_CDC=1).
    // -------------------------------------------------------------------------
    wire bi_dpp_valid = job_inprogress_q & (job_kind_q == JK_BI_DP) &
                        ((bi_send_remaining_q != 16'd0) | bi_send_zlp_q);
    wire [2:0] bi_dpp_bytes = bi_send_zlp_q ? 3'd0 :
                              ((bi_send_remaining_q >= 16'd4) ? 3'd4 :
                               bi_send_remaining_q[2:0]);
    // Only complete pairs use the high lane. For 5..7 bytes, send a full
    // low dword followed by one partial dword from the odd bank.
    assign tx_dpp_hi_valid_w = WIDE_BULK && gen2_active && bi_dpp_valid &&
                               (bi_send_remaining_q >= 16'd8);
    // Widen only aligned full EP1 IN packets. Short packets and Gen 1
    // retain the standard pair/single tail handling.
    logic bi_quad_q;
    always_ff @(posedge clk) begin
        if (rst_p) bi_quad_q <= 1'b0;
        else if (job_accept_dp) bi_quad_q <= (sel_kind == JK_BI_DP) &&
                                             gen2_active && (bi_dp_len_q == 16'd1024);
    end
    assign tx_dpp_quad_valid_w = QUAD_TX && bi_quad_q && tx_dpp_hi_valid_w;
    wire bi_dpp_last = bi_send_zlp_q || (bi_send_remaining_q <= 16'd4) ||
                       (tx_dpp_quad_valid_w && bi_send_remaining_q == 16'd16) ||
                       (tx_dpp_hi_valid_w && (bi_send_remaining_q == 16'd8));
    wire [8:0] bi_next_word_w = bi_send_word_q + (tx_dpp_quad_valid_w ? 9'd4 :
                                                 tx_dpp_hi_valid_w ? 9'd2 : 9'd1);
    wire [31:0] bi_dpp_data;

    always_comb begin
        tx_dpp_valid_w = 1'b0;
        tx_dpp_data_w  = 32'h0000_0000;
        tx_dpp_bytes_w = 3'd0;
        tx_dpp_last_w  = 1'b0;
        if (job_inprogress_q) begin
            if (job_kind_q == JK_EP0_DP) begin
                tx_dpp_valid_w = ep0_dpp_valid;
                tx_dpp_data_w  = ep0_dpp_data;
                tx_dpp_bytes_w = ep0_dpp_bytes;
                tx_dpp_last_w  = ep0_dpp_last;
            end else if (job_kind_q == JK_BI_DP) begin
                tx_dpp_valid_w = bi_dpp_valid;
                tx_dpp_data_w  = bi_dpp_data;
                tx_dpp_bytes_w = bi_dpp_bytes;
                tx_dpp_last_w  = bi_dpp_last;
            end
        end
    end

    // -------------------------------------------------------------------------
    // Bulk stream outputs.
    // -------------------------------------------------------------------------
    wire [2:0] bo_last_rem = WIDE_BULK ? bo_drain_len_q[2:0] : {1'b0, bo_drain_len_q[1:0]};
    wire [USER_BYTES-1:0] bo_last_keep = ~({USER_BYTES{1'b1}} << bo_last_rem);
    wire [8:0] bo_next_word_w = bo_rd_idx_q + USER_DWORDS;
    wire       bo_last_word = bo_drain_active_q && (bo_next_word_w >= bo_word_count_q);
    assign bulk_out_valid = bo_drain_active_q;
    assign bulk_out_keep  = (bo_last_word && bo_last_rem != 3'd0) ? bo_last_keep : '1;
    assign bulk_out_last  = bo_last_word;

    wire [PTR_BITS-1:0] bo_occ_good = bo_wr_ptr_q + PTR_ONE - bo_rd_ptr_q;
    wire [PTR_BITS-1:0] bo_occ_bad  = bo_wr_ptr_q - bo_rd_ptr_q;
    wire [5:0] bo_occ_good_ext = {{(6-PTR_BITS){1'b0}}, bo_occ_good};
    wire [5:0] bo_occ_bad_ext  = {{(6-PTR_BITS){1'b0}}, bo_occ_bad};
    wire [4:0] bo_nump_good = MAX_BURST_U5 - bo_occ_good_ext[4:0];
    wire [4:0] bo_nump_bad  = MAX_BURST_U5 - bo_occ_bad_ext[4:0];
    wire [8:0] bo_rd_words  = (bo_len_mem[bo_rd_ptr_q[SLOT_BITS-1:0]] + 16'd3) >> 2;

    wire [PTR_BITS-1:0] bi_occ = bi_wr_ptr_q - bi_ack_ptr_q;
    wire [PTR_BITS-1:0] bi_inflight = bi_snd_ptr_q - bi_ack_ptr_q;
    wire [5:0] bi_inflight_ext = {{(6-PTR_BITS){1'b0}}, bi_inflight};
    wire [4:0] bi_inflight_u5  = bi_inflight_ext[4:0];
    wire [4:0] bi_snd_seq = bi_ack_seq_q + bi_inflight_u5;
    wire [15:0] bi_snd_len = bi_len_mem[bi_snd_ptr_q[SLOT_BITS-1:0]];
    wire bi_snd_last = ((bi_snd_ptr_q + PTR_ONE) == bi_wr_ptr_q);
    wire bi_snd_next_in_win =
        (((bi_snd_seq + 5'd1) - bi_win_seq_q) & 5'h1F) < bi_win_nump_q;
    wire bi_snd_eob = bi_snd_last & bi_snd_next_in_win &
                      (bi_snd_len == 16'd1024);
    wire bi_wr_busy = bulk_in_valid | (bi_wr_idle_q != BI_IDLE_LIMIT);
    // Hold the last queued 1024-byte packet while more data may arrive ONLY
    // when sending it now would trigger EOB=1 (bi_snd_next_in_win == 1).
    wire bi_snd_hold = bi_snd_last & bi_snd_next_in_win & bi_wr_busy &
                       (bi_snd_len == 16'd1024);
    wire bi_in_win = (((bi_snd_seq - bi_win_seq_q) & 5'h1F) < bi_win_nump_q);
    wire [4:0] bi_acked_w = cur_tp_seq_q - bi_ack_seq_q;
    wire [PTR_BITS-1:0] bi_inflight_w = bi_snd_ptr_q - bi_ack_ptr_q;
    wire [5:0] bi_inflight_w_ext = {{(6-PTR_BITS){1'b0}}, bi_inflight_w};
    wire [4:0] bi_inflight_w_u5  = bi_inflight_w_ext[4:0];
    wire bi_ack_ok_w = (bi_acked_w <= bi_inflight_w_u5);
    wire bi_data_avail_w = (bi_snd_ptr_q != bi_wr_ptr_q);
    // Defer launching a new Bulk IN DPH by 1 cycle when a Bulk IN ACK TP is
    // being processed in the same cycle, eliminating same-cycle race between
    // bi_ack_ptr_q/bi_win_* updates and bi_snd_ptr_q/bi_fc_eob_q/bi_fc_short_q.
    wire bi_ack_tp_now_w = hp_pending_q && (cur_type_q == TYPE_TP) &&
                           (cur_ept_q == 4'd1) && cur_dir_q &&
                           (cur_subtype_q == TP_SUB_ACK);
    // Cancel at the handshake as well as clearing the pending register.
    // Otherwise a stale DPH can enter usb3_link on the rewind edge.
    assign bi_retry_cancel_w = bi_ack_tp_now_w && cur_retry_q && bi_ack_ok_w &&
                               !ep1_halt_q;
    wire bi_dp_start_w = configured_q && bi_data_avail_w && bi_in_win &&
                         !bi_ack_tp_now_w &&
                         !bi_fc_eob_q && !bi_fc_short_q && !bi_fc_data_q &&
                         !bi_dp_pend_q && !bi_tp_pend_q && !bi_snd_hold &&
                         !ep1_halt_q &&
                         !(job_inprogress_q && !job_done_dp &&
                           (job_kind_q == JK_BI_DP));
    wire bo_hdr_push = hp_pending_q && (cur_type_q == TYPE_DP) &&
                       (cur_ept_q == 4'd2) &&
                       !cur_dir_q &&
                       (bo_hdr_cnt_q < 3'd3) &&
                       ((dpp_sink_q == DPP_NONE) ||
                        (dpp_sink_q == DPP_BULK_OUT) ||
                        (dpp_sink_q == DPP_BO_HALT));
    wire bo_hdr_pop  = (bo_hdr_cnt_q != 3'd0) && (dpp_sink_q == DPP_NONE) &&
                       !dp_done_q && !bo_tp_pend_q;

    wire bi_ack_stale_w =
        (bi_fc_short_q && (bi_inflight_w_u5 != bi_acked_w)) ||
        (bi_dp_start_w && (bi_snd_eob || (bi_snd_len != 16'd1024)));
    wire [3:0] bi_wr_bytes_w;
    wire [15:0] bi_wr_next_len_w = {4'd0, bi_byte_count_q} + {12'd0, bi_wr_bytes_w};
    wire [8:0] bi_wr_next_idx_w = bi_wr_idx_q + USER_DWORDS;

    assign bulk_in_ready  = configured_q & (bi_occ < MAX_BURST_PTR) & ~rst_p;
    assign remote_wakeup_req = remote_wakeup_enable_q & configured_q &
                               bi_data_avail_w;

    // -------------------------------------------------------------------------
    // Protocol control, endpoint FSMs and job arbiter.
    // -------------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst_p) begin
            dev_addr_q <= 7'd0;
            configured_q <= 1'b0;
            cur_type_q <= 5'd0;
            cur_ept_q <= 4'd0;
            cur_dir_q <= 1'b0;
            cur_setup_q <= 1'b0;
            cur_retry_q <= 1'b0;
            cur_seq_q <= 5'd0;
            cur_tp_seq_q <= 5'd0;
            cur_nump_q <= 5'd0;
            cur_subtype_q <= 4'd0;
            cur_len_q <= 16'd0;
            cur_is_dp_q <= 1'b0;
            hp_pending_q <= 1'b0;
            dpp_sink_q <= DPP_NONE;
            dp_done_q <= 1'b0;
            dp_ok_q <= 1'b0;
            setup_word_idx_q <= 3'd0;
            setup_word0_q <= 32'h0000_0000;
            setup_word1_q <= 32'h0000_0000;
            ep0_state_q <= E0_IDLE;
            ep0_stall_q <= 1'b0;
            ep0_is_set_address_q <= 1'b0;
            ep0_set_address_value_q <= 7'd0;
            ep0_is_set_config_q <= 1'b0;
            ep0_set_config_value_q <= 8'd0;
            remote_wakeup_enable_q <= 1'b0;
            u1_enable_q <= 1'b0;
            u2_enable_q <= 1'b0;
            ep1_reset_seq_q <= 1'b0;
            ep2_reset_seq_q <= 1'b0;
            ep0_resp_is_rom_q <= 1'b0;
            ep0_resp_is_handler_q <= 1'b0;
            ep0_rom_base_q <= 6'd0;
            ep0_misc_word_q <= 32'h0000_0000;
            ep0_resp_len_q <= 16'd0;
            ep0_data_remaining_q <= 16'd0;
            ep0_send_word_q <= 10'd0;
            ep0_send_remaining_q <= 16'd0;
            ep0_parse_pending_q <= 1'b0;
            ep0_is_handler_q <= 1'b0;
            ep0_req_valid_q <= 1'b0;
            ep0_req_setup_q <= 1'b0;
            ep0_handler_new_q <= 1'b0;
            ep0_handler_resp_ready_q <= 1'b0;
            ep0_handler_words_q <= 10'd0;
            ep0_handler_len_q <= 16'd0;
            ep0_in_req_q <= 1'b0;
            ep0_in_req_seq_q <= 5'd0;
            ep0_req_done_q <= 1'b0;
            ep0_tp_pend_q <= 1'b0;
            ep0_tp_subtype_q <= 4'd0;
            ep0_tp_nump_q <= 5'd0;
            ep0_tp_seq_q <= 5'd0;
            ep0_tp_retry_q <= 1'b0;
            ep0_tp_addr_q <= 7'd0;
            ep0_dp_pend_q <= 1'b0;
            ep0_dp_seq_q <= 5'd0;
            ep0_dp_len_q <= 16'd0;
            bo_receiving_q <= 1'b0;
            bo_drain_active_q <= 1'b0;
            bo_len_q <= 16'd0;
            bo_drain_len_q <= 16'd0;
            bo_seq_q <= 5'd0;
            bo_recv_seq_q <= 5'd0;
            bo_ok_q <= 1'b0;
            bo_wr_ptr_q <= {PTR_BITS{1'b0}};
            bo_rd_ptr_q <= {PTR_BITS{1'b0}};
            bo_wr_idx_q <= 9'd0;
            bo_rd_idx_q <= 9'd0;
            bo_word_count_q <= 9'd0;
            bo_tp_pend_q <= 1'b0;
            bo_tp_subtype_q <= 4'd0;
            bo_tp_nump_q <= 5'd0;
            bo_tp_seq_q <= 5'd0;
            bo_tp_retry_q <= 1'b0;
            bo_halt_pending_q <= 1'b0;
            bo_need_erdy_q <= 1'b0;
            bo_hdr_wr_q <= 2'd0;
            bo_hdr_rd_q <= 2'd0;
            bo_hdr_cnt_q <= 3'd0;
            bi_wr_ptr_q <= {PTR_BITS{1'b0}};
            bi_ack_ptr_q <= {PTR_BITS{1'b0}};
            bi_snd_ptr_q <= {PTR_BITS{1'b0}};
            bi_ack_seq_q <= 5'd0;
            bi_win_seq_q <= 5'd0;
            bi_win_nump_q <= 5'd0;
            bi_fc_eob_q <= 1'b0;
            bi_fc_data_q <= 1'b0;
            bi_fc_short_q <= 1'b0;
            bi_wr_idle_q <= 11'd0;
            bi_need_zlp_q <= 1'b0;
            bi_zlp_timer_q <= 14'd0;
            bi_wr_idx_q <= 9'd0;
            bi_send_word_q <= 9'd0;
            bi_byte_count_q <= 12'd0;
            bi_dp_pend_q <= 1'b0;
            bi_dp_seq_q <= 5'd0;
            bi_dp_len_q <= 16'd0;
            bi_dp_eob_q <= 1'b0;
            bi_dp_slot_q <= {SLOT_BITS{1'b0}};
            bi_send_remaining_q <= 16'd0;
            bi_send_zlp_q <= 1'b0;
            bi_send_slot_q <= {SLOT_BITS{1'b0}};
            bi_tp_pend_q <= 1'b0;
            bi_tp_subtype_q <= 4'd0;
            bi_tp_nump_q <= 5'd0;
            ep1_halt_q <= 1'b0;
            ep2_halt_q <= 1'b0;
            ep3_halt_q <= 1'b0;
            cdc_int_tp_pend_q <= 1'b0;
            cdc_int_tp_subtype_q <= 4'd0;
            job_inprogress_q <= 1'b0;
            job_kind_q <= JK_EP0_TP;
            job_dpp_q <= 1'b0;
            job_release_rx_q <= 1'b0;
            proto_release_q <= 1'b0;
        end else begin
            // Defaults.
            proto_release_q <= 1'b0;
            ep1_reset_seq_q <= 1'b0;
            ep2_reset_seq_q <= 1'b0;
            ep0_req_setup_q <= 1'b0;
            ep0_req_done_q <= 1'b0;

            // Request handler setup pulse and level valid.
            if (ep0_handler_new_q) begin
                ep0_req_setup_q <= 1'b1;
                ep0_req_valid_q <= 1'b1;
                ep0_handler_new_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // Latch the received header and schedule processing.
            // ----------------------------------------------------------------
            if (link_rx_hp_valid) begin
                cur_type_q <= link_rx_hp_dw0[4:0];
                cur_ept_q <= link_rx_hp_dw1[11:8];
                cur_dir_q <= link_rx_hp_dw1[7];
                cur_setup_q <= link_rx_hp_dw1[15];
                cur_retry_q <= link_rx_hp_dw1[6];
                cur_seq_q <= link_rx_hp_dw1[4:0];
                cur_tp_seq_q <= link_rx_hp_dw1[25:21];
                cur_nump_q <= link_rx_hp_dw1[20:16];
                cur_subtype_q <= link_rx_hp_dw1[3:0];
                cur_len_q <= link_rx_hp_dw1[31:16];
                cur_is_dp_q <= (link_rx_hp_dw0[4:0] == TYPE_DP);
                hp_pending_q <= 1'b1;
            end

            // ----------------------------------------------------------------
            // RX header processing.
            // ----------------------------------------------------------------
            if (hp_pending_q) begin
                hp_pending_q <= 1'b0;
                if (cur_type_q == TYPE_TP) begin
                    if (cur_ept_q == 4'd0) begin
                        // ----------------------------------------------------
                        // EP0 transaction packets.
                        // ----------------------------------------------------
                        case (ep0_state_q)
                            E0_WAIT_IN_REQ: begin
                                if (cur_subtype_q == TP_SUB_ACK &&
                                    cur_nump_q != 5'd0) begin
                                    if (ep0_stall_q) begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_state_q       <= E0_IDLE;
                                        ep0_stall_q       <= 1'b0;
                                    end else if (ep0_resp_len_q != 16'd0) begin
                                        ep0_dp_pend_q    <= 1'b1;
                                        ep0_dp_seq_q     <= cur_tp_seq_q;
                                        ep0_dp_len_q     <= ep0_first_chunk_w;
                                        ep0_send_word_q  <= 10'd0;
                                        ep0_send_remaining_q <= ep0_first_chunk_w;
                                        ep0_data_remaining_q <= ep0_first_rem_w;
                                        ep0_state_q      <= E0_WAIT_STATUS;
                                    end else begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_state_q       <= E0_IDLE;
                                        ep0_stall_q       <= 1'b0;
                                    end
                                end else begin
                                    proto_release_q <= 1'b1;
                                end
                            end

                            E0_WAIT_STATUS: begin
                                if (cur_subtype_q == TP_SUB_STATUS) begin
                                    if (ep0_stall_eff) begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_stall_q       <= 1'b0;
                                    end else begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_ACK;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd1;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_req_done_q    <= 1'b1;
                                        if (ep0_is_set_address_q) begin
                                            dev_addr_q <= ep0_set_address_value_q;
                                        end
                                        if (ep0_is_set_config_q) begin
                                            configured_q <= (ep0_set_config_value_q != 8'd0);
                                        end
                                        ep0_is_set_address_q <= 1'b0;
                                        ep0_is_set_config_q  <= 1'b0;
                                    end
                                    ep0_state_q <= E0_IDLE;
                                end else begin
                                    // ACK TP for the data DPH: send the next
                                    // control data chunk if one remains.
                                    if (ep0_stall_eff) begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_state_q       <= E0_WAIT_STALL_STAGE;
                                    end else begin
                                        proto_release_q <= 1'b1;
                                        if ((ep0_data_remaining_q != 16'd0) &&
                                            (cur_nump_q != 5'd0)) begin
                                            ep0_dp_pend_q <= 1'b1;
                                            ep0_dp_seq_q <= cur_tp_seq_q;
                                            ep0_dp_len_q <= ep0_next_chunk_w;
                                            ep0_send_remaining_q <= ep0_next_chunk_w;
                                            ep0_data_remaining_q <= ep0_next_rem_w;
                                        end
                                    end
                                end
                            end

                            E0_WAIT_STALL_STAGE: begin
                                if (cur_subtype_q == TP_SUB_ACK ||
                                    cur_subtype_q == TP_SUB_STATUS) begin
                                    ep0_tp_pend_q     <= 1'b1;
                                    ep0_tp_subtype_q  <= TP_SUB_STALL;
                                    ep0_tp_nump_q     <= 5'd0;
                                    ep0_tp_seq_q      <= 5'd0;
                                    ep0_tp_retry_q    <= 1'b0;
                                    ep0_tp_addr_q     <= dev_addr_q;
                                    ep0_stall_q       <= 1'b0;
                                    ep0_state_q       <= E0_IDLE;
                                end else begin
                                    proto_release_q <= 1'b1;
                                end
                            end

                            E0_HANDLER_WAIT: begin
                                if (ep0_req_stall) begin
                                    if (cur_subtype_q == TP_SUB_ACK ||
                                        cur_subtype_q == TP_SUB_STATUS) begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_state_q       <=
                                            (cur_subtype_q == TP_SUB_STATUS) ?
                                            E0_IDLE : E0_WAIT_STALL_STAGE;
                                    end else begin
                                        proto_release_q <= 1'b1;
                                    end
                                end else if (cur_subtype_q == TP_SUB_ACK &&
                                             cur_nump_q != 5'd0 &&
                                             setup_word0_q[7]) begin
                                    // Host requests IN data. Hold the request
                                    // until the handler IN buffer is complete.
                                    proto_release_q <= 1'b1;
                                    if (!ep0_in_req_q) begin
                                        ep0_in_req_q <= 1'b1;
                                        ep0_in_req_seq_q <= cur_tp_seq_q;
                                    end
                                end else if (cur_subtype_q == TP_SUB_STATUS) begin
                                    ep0_tp_pend_q     <= 1'b1;
                                    ep0_tp_subtype_q  <= TP_SUB_ACK;
                                    ep0_tp_nump_q     <= 5'd0;
                                    ep0_tp_seq_q      <= 5'd1;
                                    ep0_tp_retry_q    <= 1'b0;
                                    ep0_tp_addr_q     <= dev_addr_q;
                                    ep0_req_done_q    <= 1'b1;
                                    ep0_state_q       <= E0_IDLE;
                                end else begin
                                    proto_release_q <= 1'b1;
                                end
                            end

                            E0_WAIT_SETUP_DPP: begin
                                proto_release_q <= 1'b1;
                            end

                            default: begin
                                if (cur_subtype_q == TP_SUB_STATUS) begin
                                    ep0_tp_pend_q     <= 1'b1;
                                    ep0_tp_subtype_q  <= TP_SUB_ACK;
                                    ep0_tp_nump_q     <= 5'd0;
                                    ep0_tp_seq_q      <= 5'd1;
                                    ep0_tp_retry_q    <= 1'b0;
                                    ep0_tp_addr_q     <= dev_addr_q;
                                end else begin
                                    proto_release_q <= 1'b1;
                                end
                            end
                        endcase
                    end else if (cur_ept_q == 4'd1 && cur_dir_q) begin
                        // ----------------------------------------------------
                        // Bulk IN ACK TP: acknowledge slots and update the
                        // host window. The header is released immediately.
                        // ----------------------------------------------------
                        proto_release_q <= 1'b1;
                        if (ep1_halt_q) begin
                            if (!bi_tp_pend_q) begin
                                bi_tp_pend_q <= 1'b1;
                                bi_tp_subtype_q <= TP_SUB_STALL;
                                bi_tp_nump_q <= 5'd0;
                            end
                        end else if (cur_subtype_q == TP_SUB_ACK) begin
                            if (cur_retry_q) begin
                                if (bi_ack_ok_w) begin
                                    bi_ack_ptr_q <= bi_ack_ptr_q + bi_acked_w[PTR_BITS-1:0];
                                    bi_ack_seq_q <= cur_tp_seq_q;
                                    bi_snd_ptr_q <= bi_ack_ptr_q + bi_acked_w[PTR_BITS-1:0];
                                    bi_win_seq_q <= cur_tp_seq_q;
                                    bi_win_nump_q <= cur_nump_q;
                                    bi_fc_eob_q <= 1'b0;
                                    bi_fc_short_q <= 1'b0;
                                    bi_fc_data_q <= 1'b0;
                                    bi_tp_pend_q <= 1'b0;
                                    // CRITICAL: If a Bulk IN DP was already
                                    // queued in bi_dp_pend_q before this Retry
                                    // ACK rewound bi_snd_ptr_q, cancel it so we
                                    // do NOT send a stale/out-of-order DP!
                                    bi_dp_pend_q <= 1'b0;
                                end
                            end else if (bi_ack_ok_w) begin
                                bi_ack_ptr_q <= bi_ack_ptr_q + bi_acked_w[PTR_BITS-1:0];
                                bi_ack_seq_q <= cur_tp_seq_q;
                                if (bi_fc_eob_q) begin
                                    // ACK TPs for packets sent before the EOB
                                    // do not reopen the window. Once the EOB
                                    // packet itself is acknowledged:
                                    // Per USB 3.2 8.12.1.4.3 / 8.10.1:
                                    //  - Upon receiving a DP with EOB=1, the
                                    //    host MUST transition the endpoint to
                                    //    Flow Control after sending ACK TP
                                    //    (regardless of NumP in that ACK TP!)
                                    //    and wait for ERDY!
                                    //  - NEVER reply NRDY to an ACK for an
                                    //    EOB=1 packet (host is already in FC),
                                    //    and NEVER send more DPs until ERDY
                                    //    is sent and host replies with a fresh
                                    //    ACK TP (NumP>0)!
                                    if (bi_inflight_w_u5 == bi_acked_w) begin
                                        bi_fc_eob_q <= 1'b0;
                                        bi_win_nump_q <= 5'd0;
                                        bi_fc_data_q <= 1'b1;
                                    end
                                end else if (bi_ack_stale_w) begin
                                    // Stale ACK before the short packet is
                                    // acknowledged; wait for its final ACK.
                                end else begin
                                    bi_fc_short_q <= 1'b0;
                                    bi_win_seq_q <= cur_tp_seq_q;
                                    bi_win_nump_q <= cur_nump_q;
                                    bi_fc_data_q <= 1'b0;
                                    if (bi_tp_pend_q &&
                                        (bi_tp_subtype_q == TP_SUB_ERDY))
                                        bi_tp_pend_q <= 1'b0;
                                    if (cur_nump_q == 5'd0) begin
                                        // USB 3.2 8.10.1: Host ACK(NumP=0)
                                        // does NOT park the endpoint in Flow
                                        // Control — host simply says its
                                        // current burst buffer is full and WILL
                                        // send another ACK(NumP>0) when ready
                                        // (unless we had sent EOB=1 / NRDY).
                                        // Wait: on some xHCI hosts (e.g.
                                        // Intel/AMD), ACK(NumP=0) at end of TD
                                        // is followed by a new ACK(NumP>0) for
                                        // the next TD, OR if host parked it
                                        // expects ERDY — setting bi_fc_data_q
                                        // when ALL inflight are acked is safe
                                        // (host ignores unsolicited ERDY if
                                        // already polling), EXCEPT never clear
                                        // bi_win_nump_q while more packets are
                                        // still in flight (bi_inflight > acked)
                                        // unless it was the final ACK!
                                        bi_win_nump_q <= 5'd0;
                                        if (bi_inflight_w_u5 == bi_acked_w)
                                            bi_fc_data_q <= 1'b1;
                                    end else if (!bi_data_avail_w &&
                                                 (bi_inflight_w_u5 == bi_acked_w)) begin
                                        bi_win_nump_q <= 5'd0;
                                        bi_fc_data_q <= 1'b1;
                                        if (!bi_tp_pend_q ||
                                            (bi_tp_subtype_q == TP_SUB_ERDY)) begin
                                            bi_tp_pend_q <= 1'b1;
                                            bi_tp_subtype_q <= TP_SUB_NRDY;
                                            bi_tp_nump_q <= 5'd0;
                                        end
                                    end else begin
                                        // Data available or packets still in
                                        // flight: keep window open (do NOT send
                                        // NRDY while inflight DPHs remain!).
                                    end
                                end
                            end else if (cur_nump_q != 5'd0 && !bi_data_avail_w &&
                                         (bi_inflight_w_u5 == 5'd0)) begin
                                // Host sent an unexpected-seq IN poll while
                                // nothing is in flight and our buffer is empty
                                // (e.g. after a dropped IN packet / host reset).
                                // Reply NRDY so the host does not stall waiting
                                // forever for a DP or NRDY!
                                bi_win_nump_q <= 5'd0;
                                bi_fc_data_q  <= 1'b1;
                                if (!bi_tp_pend_q || (bi_tp_subtype_q == TP_SUB_ERDY)) begin
                                    bi_tp_pend_q    <= 1'b1;
                                    bi_tp_subtype_q <= TP_SUB_NRDY;
                                    bi_tp_nump_q    <= 5'd0;
                                end
                            end
                        end
                    end else if (ENABLE_CDC && cur_ept_q == 4'd3 && cur_dir_q) begin
                        // ----------------------------------------------------
                        // CDC Interrupt IN (EP3 IN): notification pipe (no
                        // notifications sent -> reply NRDY or STALL).
                        // ----------------------------------------------------
                        proto_release_q <= 1'b1;
                        if (ep3_halt_q) begin
                            if (!cdc_int_tp_pend_q) begin
                                cdc_int_tp_pend_q    <= 1'b1;
                                cdc_int_tp_subtype_q <= TP_SUB_STALL;
                            end
                        end else if (cur_subtype_q == TP_SUB_ACK &&
                                     cur_nump_q != 5'd0) begin
                            if (!cdc_int_tp_pend_q) begin
                                cdc_int_tp_pend_q    <= 1'b1;
                                cdc_int_tp_subtype_q <= TP_SUB_NRDY;
                            end
                        end
                    end else begin
                        proto_release_q <= 1'b1;
                    end
                end else if (cur_type_q == TYPE_DP) begin
                    // --------------------------------------------------------
                    // Data Packet Headers.
                    // --------------------------------------------------------
                    if (cur_ept_q == 4'd2 && !cur_dir_q) begin
                        if (bo_hdr_push) begin
                            bo_hdr_seq_mem[bo_hdr_wr_q]  <= cur_seq_q;
                            bo_hdr_len_mem[bo_hdr_wr_q]  <= cur_len_q;
                            bo_hdr_halt_mem[bo_hdr_wr_q] <= ep2_halt_q;
                            bo_hdr_wr_q                  <= bo_hdr_wr_q + 2'd1;
                            proto_release_q              <= 1'b1;
                        end else begin
                            // Hold until bo_hdr_fifo has room and any active
                            // EP0 DPP has drained from u_dpp_fifo.
                            hp_pending_q <= 1'b1;
                        end
                    end else if ((dpp_sink_q != DPP_NONE) || dp_done_q ||
                                 (bo_hdr_cnt_q != 3'd0)) begin
                        // Preserve strict u_dpp_fifo ordering with queued Bulk OUT DPPs.
                        hp_pending_q <= 1'b1;
                    end else if (cur_ept_q == 4'd0 && cur_setup_q) begin
                        dpp_sink_q <= DPP_EP0_SETUP;
                        setup_word_idx_q <= 3'd0;
                        setup_word0_q <= 32'h0000_0000;
                        setup_word1_q <= 32'h0000_0000;
                        ep0_state_q <= E0_WAIT_SETUP_DPP;
                        ep0_req_valid_q <= 1'b0;
                        ep0_req_setup_q <= 1'b0;
                        ep0_handler_new_q <= 1'b0;
                        ep0_handler_resp_ready_q <= 1'b0;
                        ep0_handler_words_q <= 10'd0;
                        ep0_in_req_q <= 1'b0;
                    end else if (cur_ept_q == 4'd0 && !cur_dir_q) begin
                        dpp_sink_q <= DPP_EP0_OUT;
                    end else begin
                        dpp_sink_q <= DPP_IGNORE;
                    end
                end else begin
                    proto_release_q <= 1'b1;
                end
            end

            // Pop the next queued Bulk OUT DPH metadata into the DPP sink.
            if (bo_hdr_pop) begin
                bo_hdr_rd_q <= bo_hdr_rd_q + 2'd1;
                if (bo_hdr_halt_mem[bo_hdr_rd_q] || ep2_halt_q) begin
                    dpp_sink_q     <= DPP_BO_HALT;
                    bo_receiving_q <= 1'b1;
                end else begin
                    dpp_sink_q <= DPP_BULK_OUT;
                    bo_wr_idx_q <= 9'd0;
                    bo_len_q <= bo_hdr_len_mem[bo_hdr_rd_q];
                    if (bo_occ_bad < MAX_BURST_PTR)
                        bo_len_mem[bo_wr_ptr_q[SLOT_BITS-1:0]] <= bo_hdr_len_mem[bo_hdr_rd_q];
                    bo_recv_seq_q <= bo_hdr_seq_mem[bo_hdr_rd_q];
                    bo_receiving_q <= 1'b1;
                end
            end
            case ({bo_hdr_push, bo_hdr_pop})
                2'b10: bo_hdr_cnt_q <= bo_hdr_cnt_q + 3'd1;
                2'b01: bo_hdr_cnt_q <= bo_hdr_cnt_q - 3'd1;
                default: ;
            endcase

            // ----------------------------------------------------------------
            // DPP data capture.
            // ----------------------------------------------------------------
            if (dpp_word_accept) begin
                if (dpp_fifo_data[36]) begin
                    dp_done_q <= 1'b1;
                    dp_ok_q <= dpp_fifo_data[35];
                end else begin
                    case (dpp_sink_q)
                        DPP_EP0_SETUP: begin
                            if (setup_word_idx_q == 3'd0) begin
                                setup_word0_q <= dpp_fifo_data[31:0];
                            end else if (setup_word_idx_q == 3'd1) begin
                                setup_word1_q <= dpp_fifo_data[31:0];
                            end
                            setup_word_idx_q <= setup_word_idx_q + 3'd1;
                        end
                        DPP_BULK_OUT: begin
                            if (bo_wr_idx_q < 9'd256) begin
                                bo_wr_idx_q <= bo_wr_idx_q + (dpp_fifo_hi_valid ? 9'd2 : 9'd1);
                            end
                        end
                        default: ;
                    endcase
                end
            end

            // ----------------------------------------------------------------
            // Deferred DPP completion. At this point the last payload word has
            // been captured into the setup / bulk buffer.
            // ----------------------------------------------------------------
            if (dp_done_q) begin
                dp_done_q <= 1'b0;
                case (dpp_sink_q)
                    DPP_EP0_SETUP: begin
                        // Setup ACK TP is sent even when the Setup DPP failed;
                        // retry=1 asks the host to retransmit.
                        ep0_tp_pend_q     <= 1'b1;
                        ep0_tp_subtype_q  <= TP_SUB_ACK;
                        ep0_tp_nump_q     <= 5'd1;
                        ep0_tp_seq_q      <= 5'd1;
                        ep0_tp_retry_q    <= ~(dp_ok_q &&
                                               (cur_len_q == 16'd8) &&
                                               (setup_word_idx_q >= 3'd2));
                        ep0_tp_addr_q     <= dev_addr_q;
                        ep0_state_q       <= E0_IDLE;
                        ep0_stall_q       <= 1'b0;
                        if (dp_ok_q && (cur_len_q == 16'd8) &&
                            (setup_word_idx_q >= 3'd2)) begin
                            // Parse the setup packet.
                            ep0_is_set_address_q <= 1'b0;
                            ep0_is_set_config_q  <= 1'b0;
                            ep0_stall_q          <= 1'b0;
                            ep0_resp_len_q       <= 16'd0;
                            ep0_resp_is_rom_q    <= 1'b0;
                            ep0_resp_is_handler_q <= 1'b0;
                            ep0_data_remaining_q <= 16'd0;
                            ep0_misc_word_q      <= 32'h0000_0000;
                            ep0_is_handler_q     <= 1'b0;
                            ep0_req_valid_q      <= 1'b0;
                            ep0_handler_new_q    <= 1'b0;
                            ep0_handler_resp_ready_q <= 1'b0;
                            ep0_handler_words_q  <= 10'd0;
                            ep0_in_req_q         <= 1'b0;
                            if (setup_word0_q[6:5] != 2'b00) begin
                                ep0_is_handler_q  <= 1'b1;
                                ep0_handler_new_q <= 1'b1;
                                ep0_stall_q       <= 1'b0;
                            end else begin
                            case (setup_word0_q[15:8])
                                REQ_GET_DESCRIPTOR: begin
                                    if (setup_word0_q[7] == 1'b1) begin
                                        ep0_resp_is_rom_q <= 1'b1;
                                        case (setup_word0_q[31:24])
                                            DESC_DEVICE: begin
                                                ep0_rom_base_q <= 6'd0;
                                                ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd18) ?
                                                    setup_word1_q[31:16] : 16'd18;
                                            end
                                            DESC_CONFIG: begin
                                                ep0_rom_base_q <= 6'd5;
                                                if (ENABLE_CDC) begin
                                                    ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd85) ?
                                                        setup_word1_q[31:16] : 16'd85;
                                                end else begin
                                                    ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd44) ?
                                                        setup_word1_q[31:16] : 16'd44;
                                                end
                                            end
                                            DESC_BOS: begin
                                                ep0_rom_base_q <= ENABLE_CDC ? 6'd27 : 6'd16;
                                                if (WITH_SSP) begin
                                                    ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd42) ?
                                                        setup_word1_q[31:16] : 16'd42;
                                                end else begin
                                                    ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd22) ?
                                                        setup_word1_q[31:16] : 16'd22;
                                                end
                                            end
                                            DESC_STRING: begin
                                                case (setup_word0_q[23:16])
                                                    8'd0: begin
                                                        ep0_rom_base_q <= (ENABLE_CDC ? 6'd33 : 6'd22) +
                                                                          (WITH_SSP ? 6'd5 : 6'd0);
                                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd4) ?
                                                            setup_word1_q[31:16] : 16'd4;
                                                    end
                                                    8'd1: begin
                                                        ep0_rom_base_q <= (ENABLE_CDC ? 6'd34 : 6'd23) +
                                                                          (WITH_SSP ? 6'd5 : 6'd0);
                                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd18) ?
                                                            setup_word1_q[31:16] : 16'd18;
                                                    end
                                                    8'd2: begin
                                                        ep0_rom_base_q <= (ENABLE_CDC ? 6'd39 : 6'd28) +
                                                                          (WITH_SSP ? 6'd5 : 6'd0);
                                                        if (ENABLE_CDC || WITH_SSP) begin
                                                            ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd32) ?
                                                                setup_word1_q[31:16] : 16'd32;
                                                        end else begin
                                                            ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd30) ?
                                                                setup_word1_q[31:16] : 16'd30;
                                                        end
                                                    end
                                                    8'd3: begin
                                                        ep0_rom_base_q <= (ENABLE_CDC ? 6'd47 : 6'd36) +
                                                                          (WITH_SSP ? 6'd5 : 6'd0);
                                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd10) ?
                                                            setup_word1_q[31:16] : 16'd10;
                                                    end
                                                    default: begin
                                                        ep0_resp_is_rom_q <= 1'b0;
                                                        ep0_stall_q <= 1'b1;
                                                    end
                                                endcase
                                            end
                                            default: begin
                                                ep0_resp_is_rom_q <= 1'b0;
                                                ep0_stall_q <= 1'b1;
                                            end
                                        endcase
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_GET_STATUS: begin
                                    if (setup_word0_q[7] == 1'b1) begin
                                        if (setup_word0_q[4:0] == 5'd0) begin
                                            ep0_misc_word_q <=
                                                {28'd0, u2_enable_q, u1_enable_q,
                                                 remote_wakeup_enable_q, 1'b1};
                                        end else if (setup_word0_q[4:0] == 5'd2) begin
                                            if (setup_word1_q[7:0] == 8'h81)
                                                ep0_misc_word_q <=
                                                    {31'd0, ep1_halt_q};
                                            else if (setup_word1_q[7:0] == 8'h02)
                                                ep0_misc_word_q <=
                                                    {31'd0, ep2_halt_q};
                                            else if (ENABLE_CDC && setup_word1_q[7:0] == 8'h83)
                                                ep0_misc_word_q <=
                                                    {31'd0, ep3_halt_q};
                                            else
                                                ep0_misc_word_q <= 32'd0;
                                        end else begin
                                            ep0_misc_word_q <= 32'd0;
                                        end
                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd2) ?
                                            setup_word1_q[31:16] : 16'd2;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_GET_CONFIGURATION: begin
                                    if (setup_word0_q[7] == 1'b1) begin
                                        ep0_misc_word_q <= {31'd0, configured_q};
                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd1) ?
                                            setup_word1_q[31:16] : 16'd1;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_GET_INTERFACE: begin
                                    if (setup_word0_q[7] == 1'b1) begin
                                        ep0_misc_word_q <= 32'h0000_0000;
                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd1) ?
                                            setup_word1_q[31:16] : 16'd1;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_SET_ADDRESS: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word0_q[4:0] == 5'd0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        ep0_is_set_address_q <= 1'b1;
                                        ep0_set_address_value_q <= setup_word0_q[22:16];
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_SET_CONFIGURATION: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word0_q[4:0] == 5'd0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        ep0_is_set_config_q <= 1'b1;
                                        ep0_set_config_value_q <= setup_word0_q[23:16];
                                        ep1_halt_q <= 1'b0;
                                        ep2_halt_q <= 1'b0;
                                        ep3_halt_q <= 1'b0;
                                        ep1_reset_seq_q <= 1'b1;
                                        ep2_reset_seq_q <= 1'b1;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_SET_INTERFACE: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        ep0_stall_q <= 1'b0;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_SET_FEATURE: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        if (setup_word0_q[31:16] == 16'd0) begin
                                            if (setup_word1_q[7:0] == 8'h81)
                                                ep1_halt_q <= 1'b1;
                                            if (setup_word1_q[7:0] == 8'h02)
                                                ep2_halt_q <= 1'b1;
                                            if (ENABLE_CDC && setup_word1_q[7:0] == 8'h83)
                                                ep3_halt_q <= 1'b1;
                                        end else if (setup_word0_q[31:16] == 16'd1 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            remote_wakeup_enable_q <= 1'b1;
                                        end else if (setup_word0_q[31:16] == 16'd48 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            u1_enable_q <= 1'b1;
                                        end else if (setup_word0_q[31:16] == 16'd49 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            u2_enable_q <= 1'b1;
                                        end
                                        ep0_stall_q <= 1'b0;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_CLEAR_FEATURE: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        if (setup_word0_q[31:16] == 16'd0) begin
                                            if (setup_word1_q[7:0] == 8'h81)
                                                ep1_halt_q <= 1'b0;
                                            if (setup_word1_q[7:0] == 8'h02)
                                                ep2_halt_q <= 1'b0;
                                            if (ENABLE_CDC && setup_word1_q[7:0] == 8'h83)
                                                ep3_halt_q <= 1'b0;
                                            if (setup_word1_q[7:0] == 8'h81)
                                                ep1_reset_seq_q <= 1'b1;
                                            if (setup_word1_q[7:0] == 8'h02)
                                                ep2_reset_seq_q <= 1'b1;
                                        end else if (setup_word0_q[31:16] == 16'd1 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            remote_wakeup_enable_q <= 1'b0;
                                        end else if (setup_word0_q[31:16] == 16'd48 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            u1_enable_q <= 1'b0;
                                        end else if (setup_word0_q[31:16] == 16'd49 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            u2_enable_q <= 1'b0;
                                        end
                                        ep0_stall_q <= 1'b0;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                default: ep0_stall_q <= 1'b1;
                            endcase
                            end

                            ep0_parse_pending_q <= 1'b1;
                        end
                    end

                    DPP_EP0_OUT: begin
                        if (ep0_stall_eff) begin
                            ep0_tp_pend_q     <= 1'b1;
                            ep0_tp_subtype_q  <= TP_SUB_STALL;
                            ep0_tp_nump_q     <= 5'd0;
                            ep0_tp_seq_q      <= 5'd0;
                            ep0_tp_retry_q    <= 1'b0;
                            ep0_tp_addr_q     <= dev_addr_q;
                            ep0_stall_q       <= 1'b0;
                            ep0_state_q       <= E0_IDLE;
                        end else begin
                            ep0_tp_pend_q     <= 1'b1;
                            ep0_tp_subtype_q  <= TP_SUB_ACK;
                            ep0_tp_nump_q     <= 5'd1;
                            ep0_tp_seq_q      <= dp_ok_q ? (cur_seq_q + 5'd1) : cur_seq_q;
                            ep0_tp_retry_q    <= ~dp_ok_q;
                            ep0_tp_addr_q     <= dev_addr_q;
                            ep0_state_q       <= E0_WAIT_STATUS;
                        end
                    end

                    DPP_BULK_OUT: begin
                        bo_receiving_q <= 1'b0;
                        if (dp_ok_q && (bo_recv_seq_q == bo_seq_q) && (bo_occ_bad < MAX_BURST_PTR)) begin
                            bo_ok_q <= 1'b1;
                            bo_seq_q <= bo_seq_q + 5'd1;
                            bo_wr_ptr_q <= bo_wr_ptr_q + PTR_ONE;
                            bo_tp_pend_q <= 1'b1;
                            bo_tp_subtype_q <= TP_SUB_ACK;
                            bo_tp_nump_q <= bo_nump_good;
                            bo_tp_seq_q <= bo_seq_q + 5'd1;
                            bo_tp_retry_q <= 1'b0;
                            if (bo_nump_good == 5'd0)
                                bo_need_erdy_q <= 1'b1;
                        end else if (dp_ok_q && (bo_recv_seq_q == bo_seq_q)) begin
                            // All 8 slots already full: reject with NRDY and
                            // send ERDY once a slot drains.
                            bo_ok_q <= 1'b0;
                            bo_tp_pend_q <= 1'b1;
                            bo_tp_subtype_q <= TP_SUB_NRDY;
                            bo_tp_nump_q <= 5'd0;
                            bo_tp_seq_q <= bo_seq_q;
                            bo_tp_retry_q <= 1'b0;
                            bo_need_erdy_q <= 1'b1;
                        end else if (bo_recv_seq_q == bo_seq_q) begin
                            // Expected sequence, but the DPP was corrupt: keep
                            // the expected sequence and request a retry.
                            bo_ok_q <= 1'b0;
                            bo_tp_pend_q <= 1'b1;
                            bo_tp_subtype_q <= TP_SUB_ACK;
                            bo_tp_nump_q <= bo_nump_bad;
                            bo_tp_seq_q <= bo_seq_q;
                            bo_tp_retry_q <= 1'b1;
                            if (bo_nump_bad == 5'd0)
                                bo_need_erdy_q <= 1'b1;
                        end else begin
                            // Out-of-window sequence: discard the DPP, do not
                            // advance the sequence, and ACK the expected one.
                            bo_ok_q <= 1'b0;
                            bo_tp_pend_q <= 1'b1;
                            bo_tp_subtype_q <= TP_SUB_ACK;
                            bo_tp_nump_q <= bo_nump_bad;
                            bo_tp_seq_q <= bo_seq_q;
                            bo_tp_retry_q <= 1'b0;
                            if (bo_nump_bad == 5'd0)
                                bo_need_erdy_q <= 1'b1;
                        end
                    end

                    DPP_BO_HALT: begin
                        bo_receiving_q  <= 1'b0;
                        bo_tp_pend_q    <= 1'b1;
                        bo_tp_subtype_q <= TP_SUB_STALL;
                        bo_tp_nump_q    <= 5'd0;
                        bo_tp_seq_q     <= 5'd0;
                        bo_tp_retry_q   <= 1'b0;
                    end

                    DPP_IGNORE: begin
                        proto_release_q <= 1'b1;
                    end

                    default: begin
                        proto_release_q <= 1'b1;
                    end
                endcase
                dpp_sink_q <= DPP_NONE;
            end

            // ----------------------------------------------------------------
            // Bulk OUT ERDY after the host saw NumP=0 and a slot is free.
            // ----------------------------------------------------------------
            if (configured_q && bo_need_erdy_q && !bo_tp_pend_q &&
                !bo_receiving_q && !dp_done_q && !link_rx_hp_valid && !hp_pending_q &&
                (bo_hdr_cnt_q == 3'd0) &&
                (bo_occ_bad < MAX_BURST_PTR)) begin
                bo_tp_pend_q <= 1'b1;
                bo_tp_subtype_q <= TP_SUB_ERDY;
                bo_tp_nump_q <= bo_nump_bad;
                bo_tp_seq_q <= 5'd0;
                bo_tp_retry_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // Bulk OUT drain to the user stream.
            // ----------------------------------------------------------------
            if (!bo_drain_active_q) begin
                if (bo_rd_ptr_q != bo_wr_ptr_q) begin
                    if (bo_len_mem[bo_rd_ptr_q[SLOT_BITS-1:0]] == 16'd0) begin
                        bo_rd_ptr_q <= bo_rd_ptr_q + PTR_ONE;
                    end else begin
                        bo_drain_len_q <= bo_len_mem[bo_rd_ptr_q[SLOT_BITS-1:0]];
                        bo_word_count_q <= bo_rd_words;
                        bo_rd_idx_q <= 9'd0;
                        bo_drain_active_q <= 1'b1;
                    end
                end
            end else if (bulk_out_ready) begin
                if (bo_last_word) begin
                    bo_drain_active_q <= 1'b0;
                    bo_rd_ptr_q <= bo_rd_ptr_q + PTR_ONE;
                end else begin
                    bo_rd_idx_q <= bo_next_word_w;
                end
            end

            // ----------------------------------------------------------------
            // Bulk IN buffer fill (with automatic ZLP idle flush for CDC-ACM).
            // ----------------------------------------------------------------
            if (bulk_in_valid && bulk_in_ready) begin
                bi_zlp_timer_q <= 14'd0;
                if (bulk_in_last || (bi_wr_next_idx_w == 9'd256)) begin
                    bi_len_mem[bi_wr_ptr_q[SLOT_BITS-1:0]] <= bi_wr_next_len_w;
                    bi_wr_ptr_q <= bi_wr_ptr_q + PTR_ONE;
                    bi_wr_idx_q <= 9'd0;
                    bi_byte_count_q <= 12'd0;
                    bi_need_zlp_q <= ENABLE_CDC && (bi_wr_next_len_w == 16'd1024);
                end else begin
                    bi_wr_idx_q <= bi_wr_next_idx_w;
                    bi_byte_count_q <= bi_wr_next_len_w[11:0];
                    bi_need_zlp_q <= 1'b0;
                end
            end else if (ENABLE_CDC && configured_q && bi_need_zlp_q &&
                         !bulk_in_valid && (bi_wr_idx_q == 9'd0) &&
                         (bi_occ < MAX_BURST_PTR)) begin
                if (bi_zlp_timer_q >= CDC_ZLP_LIMIT) begin
                    bi_len_mem[bi_wr_ptr_q[SLOT_BITS-1:0]] <= 16'd0;
                    bi_wr_ptr_q <= bi_wr_ptr_q + PTR_ONE;
                    bi_need_zlp_q <= 1'b0;
                    bi_zlp_timer_q <= 14'd0;
                end else begin
                    bi_zlp_timer_q <= bi_zlp_timer_q + 14'd1;
                end
            end else begin
                bi_zlp_timer_q <= 14'd0;
            end

            if (bulk_in_valid) begin
                bi_wr_idle_q <= 11'd0;
            end else if (bi_wr_idle_q != BI_IDLE_LIMIT) begin
                bi_wr_idle_q <= bi_wr_idle_q + 11'd1;
            end

            // User-requested IN flush: drop complete unsent packets and the
            // packet being written. Sent packets remain until acknowledged,
            // so the host sequence numbers stay in step.
            if (bulk_in_flush) begin
                bi_wr_ptr_q <= bi_snd_ptr_q;
                bi_wr_idx_q <= 9'd0;
                bi_byte_count_q <= 12'd0;
                bi_fc_data_q <= 1'b0;
                bi_need_zlp_q <= 1'b0;
                bi_zlp_timer_q <= 14'd0;
                if (bi_tp_pend_q && (bi_tp_subtype_q == TP_SUB_ERDY))
                    bi_tp_pend_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // Bulk IN DPH issuing.
            // ----------------------------------------------------------------
            // After an NRDY, advertise readiness when a packet is queued.
            // Do not overwrite bi_fc_data_q on the same cycle a Bulk IN ACK TP
            // arrives (the ACK handler above already processed the new window).
            // Note: bi_fc_data_q is asserted ONLY when the host is parked in
            // flow control (after NRDY, EOB, or NumP=0). Even if bi_fc_data_q
            // was cleared when queuing ERDY, if the host receives a duplicate
            // or stale ACK while data sits waiting, never hold ERDY back
            // once bi_fc_data_q is set and data is available!
            if (configured_q && bi_fc_data_q && bi_data_avail_w &&
                !bi_fc_eob_q && !bi_fc_short_q &&
                !bi_tp_pend_q && !ep1_halt_q &&
                !(hp_pending_q && (cur_type_q == TYPE_TP) &&
                  (cur_ept_q == 4'd1) && cur_dir_q) &&
                !(job_inprogress_q && (job_kind_q == JK_BI_DP))) begin
                bi_tp_pend_q <= 1'b1;
                bi_tp_subtype_q <= TP_SUB_ERDY;
                bi_tp_nump_q <= MAX_BURST_U5;
                bi_fc_data_q <= 1'b0;
            end

            if (bi_dp_start_w) begin
                bi_dp_pend_q <= 1'b1;
                bi_dp_seq_q <= bi_snd_seq;
                bi_dp_len_q <= bi_snd_len;
                bi_dp_eob_q <= bi_snd_eob;
                bi_dp_slot_q <= bi_snd_ptr_q[SLOT_BITS-1:0];
                bi_snd_ptr_q <= bi_snd_ptr_q + PTR_ONE;
                if (bi_snd_eob) begin
                    bi_fc_eob_q <= 1'b1;
                    bi_win_nump_q <= 5'd0;
                end
                if (bi_snd_len != 16'd1024) begin
                    bi_fc_short_q <= 1'b1;
                    bi_win_nump_q <= 5'd0;
                end
            end

            // Note: bi_fc_eob_q / bi_fc_short_q clear on final ACK above.

            // ----------------------------------------------------------------
            // EP0 setup parse decision (one cycle after the setup packet, so
            // the registered stall/length results are stable).
            // ----------------------------------------------------------------
            if (ep0_parse_pending_q) begin
                ep0_parse_pending_q <= 1'b0;
                if (ep0_stall_q) begin
                    ep0_state_q <= E0_WAIT_STALL_STAGE;
                end else if (ep0_is_handler_q) begin
                    ep0_state_q <= E0_HANDLER_WAIT;
                end else if (setup_word0_q[7] == 1'b1 &&
                             ep0_resp_len_q != 16'd0) begin
                    ep0_state_q <= E0_WAIT_IN_REQ;
                end else begin
                    ep0_state_q <= E0_WAIT_STATUS;
                end
            end

            // EP0 request handler IN buffer fill.
            if (ep0_req_in_valid && ep0_req_in_ready) begin
                if (ep0_req_in_last) begin
                    ep0_handler_resp_ready_q <= 1'b1;
                    ep0_handler_len_q <=
                        {4'd0, ep0_handler_words_q, 2'b00} +
                        {13'd0, popcount4(ep0_req_in_be)};
                end
                ep0_handler_words_q <= ep0_handler_words_q + 10'd1;
            end

            // Start the handler IN data stage once the response is complete
            // and the host has requested it.
            if (ep0_state_q == E0_HANDLER_WAIT && ep0_is_handler_q &&
                ep0_in_req_q && ep0_handler_resp_ready_q &&
                !ep0_req_stall) begin
                ep0_resp_len_q       <= ep0_handler_eff_len_w;
                ep0_resp_is_handler_q <= 1'b1;
                ep0_data_remaining_q <= ep0_handler_first_rem_w;
                ep0_dp_pend_q        <= 1'b1;
                ep0_dp_seq_q         <= ep0_in_req_seq_q;
                ep0_dp_len_q         <= ep0_handler_first_chunk_w;
                ep0_send_word_q      <= 10'd0;
                ep0_send_remaining_q <= ep0_handler_first_chunk_w;
                ep0_in_req_q         <= 1'b0;
                ep0_state_q          <= E0_WAIT_STATUS;
            end

            // ----------------------------------------------------------------
            // Bulk IN ACK TP handling was done above. Retry handling is kept
            // small: rewind the sequence and let the datapath resend.
            // ----------------------------------------------------------------

            // ----------------------------------------------------------------
            // Job arbiter and completion.
            // ----------------------------------------------------------------
            if (job_accept) begin
                if (job_accept_dp) begin
                    job_inprogress_q <= 1'b1;
                    job_kind_q <= sel_kind;
                    job_dpp_q <= 1'b1;
                    job_release_rx_q <= (sel_kind == JK_EP0_DP);
                end
                case (sel_kind)
                    JK_EP0_TP: ep0_tp_pend_q <= 1'b0;
                    JK_EP0_DP: ep0_dp_pend_q <= 1'b0;
                    JK_BO_TP: begin
                        bo_tp_pend_q <= 1'b0;
                        if (bo_tp_subtype_q == TP_SUB_ERDY)
                            bo_need_erdy_q <= 1'b0;
                    end
                    JK_CDC_INT_TP: begin
                        cdc_int_tp_pend_q <= 1'b0;
                    end
                    JK_BI_DP: begin
                        bi_dp_pend_q <= 1'b0;
                        bi_send_slot_q <= bi_dp_slot_q;
                        bi_send_word_q <= 9'd0;
                        bi_send_remaining_q <= bi_dp_len_q;
                        bi_send_zlp_q <= (bi_dp_len_q == 16'd0);
                    end
                    JK_BI_TP: begin
                        bi_tp_pend_q <= 1'b0;
                        if (bi_tp_subtype_q == TP_SUB_ERDY) begin
                            bi_fc_data_q <= 1'b0;
                        end else if (bi_tp_subtype_q == TP_SUB_NRDY) begin
                            bi_fc_data_q <= 1'b1;
                        end
                    end
                    default: ;
                endcase
            end

            if (job_done) begin
                job_inprogress_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // DPP source pointer updates.
            // ----------------------------------------------------------------
            if (job_inprogress_q && link_tx_dpp_ready) begin
                if (job_kind_q == JK_EP0_DP && ep0_dpp_valid) begin
                    if (ep0_send_remaining_q >= 16'd4) begin
                        ep0_send_remaining_q <= ep0_send_remaining_q - 16'd4;
                        ep0_send_word_q <= ep0_send_word_q + 10'd1;
                    end else begin
                        ep0_send_remaining_q <= 16'd0;
                    end
                end else if (job_kind_q == JK_BI_DP && bi_dpp_valid) begin
                    if (bi_send_zlp_q) begin
                        bi_send_zlp_q <= 1'b0;
                    end else if (bi_send_remaining_q >= 16'd4) begin
                        bi_send_remaining_q <= bi_send_remaining_q -
                                               (tx_dpp_quad_valid_w ? 16'd16 : tx_dpp_hi_valid_w ? 16'd8 : 16'd4);
                        bi_send_word_q <= bi_next_word_w;
                    end else begin
                        bi_send_remaining_q <= 16'd0;
                    end
                end
            end

            // CLEAR_FEATURE(ENDPOINT_HALT) / SET_CONFIGURATION sequence reset.
            if (ep1_reset_seq_q) begin
                bi_ack_seq_q <= 5'd0;
                bi_snd_ptr_q <= bi_ack_ptr_q;
                bi_win_seq_q <= 5'd0;
                bi_win_nump_q <= 5'd0;
                bi_fc_eob_q <= 1'b0;
                bi_fc_short_q <= 1'b0;
                bi_fc_data_q <= 1'b0;
                bi_tp_pend_q <= 1'b0;
                bi_need_zlp_q <= 1'b0;
                bi_zlp_timer_q <= 14'd0;
            end
            if (ep2_reset_seq_q) begin
                bo_seq_q <= 5'd0;
                bo_need_erdy_q <= 1'b0;
            end

        end
    end

    // -------------------------------------------------------------------------
    // Bulk memory read/write ports (synchronous reads infer Block RAM).
    // -------------------------------------------------------------------------
    wire bo_mem_we_w = dpp_word_accept && !dpp_fifo_data[36] &&
                       (dpp_sink_q == DPP_BULK_OUT) && (bo_occ_bad < MAX_BURST_PTR) &&
                       (bo_wr_idx_q < 9'd256);
    wire [SLOT_BITS+7:0] bo_mem_waddr_w = {bo_wr_ptr_q[SLOT_BITS-1:0], bo_wr_idx_q[7:0]};
    wire [SLOT_BITS+7:0] bo_mem_raddr_w =
        (!bo_drain_active_q) ? {bo_rd_ptr_q[SLOT_BITS-1:0], 8'd0} :
        (bulk_out_ready ? {bo_rd_ptr_q[SLOT_BITS-1:0], bo_next_word_w[7:0]} :
                          {bo_rd_ptr_q[SLOT_BITS-1:0], bo_rd_idx_q[7:0]});

    wire bi_mem_we_w = bulk_in_valid && bulk_in_ready;
    wire [SLOT_BITS+7:0] bi_mem_waddr_w = {bi_wr_ptr_q[SLOT_BITS-1:0], bi_wr_idx_q[7:0]};
    wire bi_mem_re_w = (job_accept_dp && (sel_kind == JK_BI_DP)) ||
                       (job_inprogress_q && (job_kind_q == JK_BI_DP) &&
                        link_tx_dpp_ready && bi_dpp_valid);
    wire [SLOT_BITS+7:0] bi_mem_raddr_w =
        (job_accept_dp && (sel_kind == JK_BI_DP)) ?
        {bi_dp_slot_q, 8'd0} :
        {bi_send_slot_q, bi_next_word_w[7:0]};

    if (WIDE_BULK) begin : g_wide_bulk_ram
        // Each DPP starts at dword zero. Gen2 pairs precede any single-word
        // tail, so a pair always occupies one row of the even and odd banks.
        logic [31:0] bo_even [0:MEM_WORDS/2-1];
        logic [31:0] bo_odd  [0:MEM_WORDS/2-1];
        logic [31:0] bo_even_q, bo_odd_q;
        wire [63:0] bi_pair;

        always_ff @(posedge clk) begin
            if (bo_mem_we_w && !bo_wr_idx_q[0])
                bo_even[bo_mem_waddr_w[SLOT_BITS+7:1]] <= dpp_fifo_data[31:0];
            if (bo_mem_we_w && (bo_wr_idx_q[0] || dpp_fifo_hi_valid))
                bo_odd[bo_mem_waddr_w[SLOT_BITS+7:1]] <= dpp_fifo_hi_valid ?
                                                        dpp_fifo_data[69:38] : dpp_fifo_data[31:0];
            bo_even_q <= bo_even[bo_mem_raddr_w[SLOT_BITS+7:1]];
            bo_odd_q  <= bo_odd[bo_mem_raddr_w[SLOT_BITS+7:1]];
        end
        assign bulk_out_data = {bo_odd_q, bo_even_q};

        if (QUAD_TX) begin : g_quad
            // Alternate 64-bit writes between banks, read both at once.
            // The read enable holds both halves together during a stall.
            logic [63:0] bank0 [0:MEM_WORDS/4-1];
            logic [63:0] bank1 [0:MEM_WORDS/4-1];
            logic [63:0] lo_q, hi_q;
            always_ff @(posedge clk) begin
                if (bi_mem_we_w && !bi_mem_waddr_w[1]) bank0[bi_mem_waddr_w[SLOT_BITS+7:2]] <= bulk_in_data;
                if (bi_mem_we_w &&  bi_mem_waddr_w[1]) bank1[bi_mem_waddr_w[SLOT_BITS+7:2]] <= bulk_in_data;
                if (bi_mem_re_w) begin
                    lo_q <= bank0[bi_mem_raddr_w[SLOT_BITS+7:2]];
                    hi_q <= bank1[bi_mem_raddr_w[SLOT_BITS+7:2]];
                end
            end
            assign bi_pair = bi_send_word_q[1] ? hi_q : lo_q;
            assign tx_dpp_quad_data_w = hi_q;
        end else begin : g_pair
            logic [63:0] mem [0:MEM_WORDS/2-1];
            logic [63:0] pair_q;
            always_ff @(posedge clk) begin
                if (bi_mem_we_w) mem[bi_mem_waddr_w[SLOT_BITS+7:1]] <= bulk_in_data;
                if (bi_mem_re_w) pair_q <= mem[bi_mem_raddr_w[SLOT_BITS+7:1]];
            end
            assign bi_pair = pair_q;
            assign tx_dpp_quad_data_w = '0;
        end
        assign bi_wr_bytes_w = {1'b0, popcount4(bulk_in_keep[3:0])} +
                               {1'b0, popcount4(bulk_in_keep[7:4])};
        assign bi_dpp_data = bi_send_word_q[0] ? bi_pair[63:32] : bi_pair[31:0];
        assign tx_dpp_hi_data_w = bi_pair[63:32];
    end else begin : g_narrow_bulk_ram
        logic [31:0] bo_mem [0:MEM_WORDS-1];
        logic [31:0] bi_mem [0:MEM_WORDS-1];
        logic [31:0] bo_rd_data_q, bi_rd_data_q;

        always_ff @(posedge clk) begin
            if (bo_mem_we_w)
                bo_mem[bo_mem_waddr_w] <= dpp_fifo_data[31:0];
            bo_rd_data_q <= bo_mem[bo_mem_raddr_w];
        end
        assign bulk_out_data = bo_rd_data_q;

        always_ff @(posedge clk) begin
            if (bi_mem_we_w)
                bi_mem[bi_mem_waddr_w] <= bulk_in_data;
            if (bi_mem_re_w)
                bi_rd_data_q <= bi_mem[bi_mem_raddr_w];
        end
        assign bi_wr_bytes_w = {1'b0, popcount4(bulk_in_keep)};
        assign bi_dpp_data = bi_rd_data_q;
        assign tx_dpp_hi_data_w = 32'd0;
        assign tx_dpp_quad_data_w = '0;
    end

    always_ff @(posedge clk) begin
        if (ep0_req_in_valid && ep0_req_in_ready) begin
            ep0_handler_mem[ep0_handler_words_q[8:0]] <= ep0_req_in_data;
        end
    end

endmodule

`default_nettype wire
