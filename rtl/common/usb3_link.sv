//==============================================================================
// Module Name  : usb3_link
// Description  : USB 3.2 Gen1x1 Link Layer for a USB3 device.
//                - Receives Header Packets (SHP) and Data Packet Payloads (SDP),
//                  validates CRC-16/CRC-5/CRC-32 and DPP END framing.
//                - Consumes Link Management Packets internally and forwards
//                  Transaction Packets / Data Packet Headers to the protocol
//                  layer.
//                - Sends Header Packets, Data Packet Payloads and Link Commands
//                  through the PHY link interface.
//                - Implements the U0 Header Sequence Number advertisement,
//                  LGOOD/LCRD flow control, four-entry RX and TX header buffer
//                  FIFOs; multi-header LBAD/LRTY retry with credit rollback,
//                  LGOOD/LCRD sequence/index checks and Pending-Header/Credit
//                  timeout recovery requests.
//                - Supports Port Capability and Port Configuration Response LMPs.
//                - Sends LUP after 10 us of U0 link inactivity.
//                - Decodes/generates LGO_U1/U2/U3, LAU and LXU for link power
//                  management; accepted LGO_Ux pulses are forwarded to the PHY
//                  after LAU has been transmitted.
//                - Outputs recovery_req for sequence/credit errors and
//                  Pending-Header/Credit timer expirations.
//                - Registers the endpoint DPP payload at the link-layer input
//                  before CRC/tail generation to keep the endpoint RAM read out
//                  of the CRC-to-output path.
//                - Optional second 32-bit payload lane in Gen 2. Both lanes
//                  share a handshake; the high word never contains K symbols.
// Clock Domain : sys_clk (125 MHz).
// Reset Type   : rst or link_reset, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_link #(
    parameter bit WITH_LPM        = 1'b1,
    parameter bit WITH_FAST_TX_LC = 1'b0
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        link_reset,
    input  wire        u0,
    // Runtime SuperSpeedPlus (Gen 2) mode select (0=Gen 1 SS, 1=Gen 2 SSP).
    input  wire        gen2_active,

    // PHY link interface.
    input  wire        phy_rx_valid,
    input  wire [31:0] phy_rx_data,
    input  wire [3:0]  phy_rx_ctrl,
    // Optional fast Link Command bypass from Gen 2 RX framer (tie 0 in Gen 1).
    input  wire        phy_lc_valid,
    output wire        phy_lc_ready,
    input  wire [31:0] phy_lc_data,
    output wire        phy_tx_valid,
    input  wire        phy_tx_ready,
    output wire [31:0] phy_tx_data,
    output wire [3:0]  phy_tx_ctrl,
    output wire        phy_tx_first,
    output wire        phy_tx_last,
    // Fast TX Link Command bypass (Gen 2): concurrently pushes LGOOD/LCRD/LBAD
    // directly into usb3_gen2_link_tx's priority LC FIFO while a 1024B Bulk IN
    // DPP is being streamed, preventing host 3.0 us PENDING_HP_TIMER timeouts!
    output wire        phy_tx_lc_valid,
    input  wire        phy_tx_lc_ready,
    output wire [31:0] phy_tx_lc_data,

    // Protocol RX interface.
    output wire        rx_hp_valid,
    output wire [31:0] rx_hp_dw0,
    output wire [31:0] rx_hp_dw1,
    output wire [31:0] rx_hp_dw2,
    output wire        rx_dpp_valid,
    output wire [31:0] rx_dpp_data,
    output wire [2:0]  rx_dpp_bytes,
    output wire        rx_dpp_last,
    output wire        rx_dpp_done,
    output wire        rx_dpp_ok,
    input  wire        rx_hp_release,

    // Protocol TX interface.
    input  wire        tx_hp_valid,
    output wire        tx_hp_ready,
    output wire        tx_hp_busy,
    input  wire [31:0] tx_hp_dw0,
    input  wire [31:0] tx_hp_dw1,
    input  wire [31:0] tx_hp_dw2,
    input  wire        tx_hp_dpp,
    input  wire        tx_dpp_valid,
    output wire        tx_dpp_ready,
    input  wire [31:0] tx_dpp_data,
    input  wire [2:0]  tx_dpp_bytes,
    input  wire        tx_dpp_last,
    output wire        tx_dpp_done,

    output wire        link_activity,
    output wire        recovery_req,

    // Accepted partner LGO_Ux link commands, forwarded to the PHY LTSSM.
    output wire        lgo_u1,
    output wire        lgo_u2,
    output wire        lgo_u3,
    output wire        lpma,
    output wire        tx_pending,
    output wire [7:0]  u2_timeout,

    // High lane means exactly four additional bytes after a full low word.
    // The existing byte counts describe the low word; last covers both.
    input  wire        phy_rx_hi_valid = 1'b0,
    input  wire [31:0] phy_rx_hi_data = 32'd0,
    output wire        phy_tx_hi_valid,
    output wire [31:0] phy_tx_hi_data,
    output wire        rx_dpp_hi_valid,
    output wire [31:0] rx_dpp_hi_data,
    input  wire        tx_dpp_hi_valid = 1'b0,
    input  wire [31:0] tx_dpp_hi_data = 32'd0,
    // Number of free Type 2 credits kept pending during a sustained OUT burst.
    input  wire [1:0]  t2_hold = 2'd0,
    input  wire        tx_dpp_quad_valid = 1'b0,
    input  wire [63:0] tx_dpp_quad_data = 64'd0,
    output wire        phy_tx_quad_valid,
    output wire [63:0] phy_tx_quad_data
);
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    // -------------------------------------------------------------------------
    // Reset and U0 edge detection.
    // -------------------------------------------------------------------------
    wire rst_l = rst | link_reset;
    logic u0_d_q;
    wire u0_rise = u0 & ~u0_d_q;

    // One-cycle input register for the RX word stream. The word aligner and
    // link-command decoder sit in the same 125 MHz domain; registering here
    // keeps the path from the aligner rotation mux to the link state machines
    // short.
    logic        rx_word_valid_q;
    logic [31:0] rx_word_data_q;
    logic        rx_word_hi_valid_q;
    logic [31:0] rx_word_hi_data_q;
    logic [3:0]  rx_word_ctrl_q;

    always_ff @(posedge clk) begin
        if (rst_l) begin
            u0_d_q <= 1'b0;
        end else begin
            u0_d_q <= u0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst_l) begin
            rx_word_valid_q <= 1'b0;
            rx_word_data_q  <= 32'h0000_0000;
            rx_word_hi_valid_q <= 1'b0;
            rx_word_hi_data_q  <= '0;
            rx_word_ctrl_q  <= 4'b0000;
        end else begin
            // Do not feed pre-U0/Recovery words into the U0 RX parser.
            rx_word_valid_q <= phy_rx_valid & u0;
            rx_word_data_q  <= phy_rx_data;
            rx_word_hi_valid_q <= gen2_active && phy_rx_hi_valid;
            rx_word_hi_data_q <= phy_rx_hi_data;
            rx_word_ctrl_q  <= phy_rx_ctrl;
        end
    end

    // -------------------------------------------------------------------------
    // SuperSpeedPlus (Gen 2) helpers & four-entry TX header buffer FIFO.
    // -------------------------------------------------------------------------
    wire [3:0] seq_mask_w = gen2_active ? 4'hF : 4'h7;

    function automatic logic is_ssp_type2(
        input logic        ssp,
        input logic [31:0] dw0,
        input logic [31:0] dw1
    );
        is_ssp_type2 = ssp && (dw0[4:0] == TYPE_DP) &&
                       ((dw1[14:12] == TT_CONTROL) || (dw1[14:12] == TT_BULK));
    endfunction

    // Stamp SSP Transfer Type into DW1[14:12] for DP and ACK TP when gen2_active=1.
    function automatic logic [31:0] stamp_ssp_tt(
        input logic        ssp,
        input logic [31:0] dw0,
        input logic [31:0] dw1
    );
        logic [2:0] tt;
        begin
            tt = (dw1[11:8] == 4'd0) ? TT_CONTROL : TT_BULK;
            if (ssp && ((dw0[4:0] == TYPE_DP) ||
                        ((dw0[4:0] == TYPE_TP) && (dw1[3:0] == TP_SUB_ACK)))) begin
                stamp_ssp_tt = {dw1[31:15], tt, dw1[11:0]};
            end else begin
                stamp_ssp_tt = dw1;
            end
        end
    endfunction

    // Four-entry TX header buffer FIFO.
    logic [31:0] tx_hp_dw0_mem [0:3];
    logic [31:0] tx_hp_dw1_mem [0:3];
    logic [31:0] tx_hp_dw2_mem [0:3];
    logic        tx_hp_dpp_mem [0:3];
    logic        tx_hp_t2_mem  [0:3];
    logic [3:0]  tx_hp_seq_mem [0:3];
    logic        tx_hp_sent_mem [0:3];
    logic [1:0]  tx_hp_wr_ptr_q, tx_hp_rd_ptr_q, tx_hp_send_ptr_q;
    logic [2:0]  tx_hp_count_q;
    logic [2:0]  tx_hp_unsent_q;
    logic [3:0]  tx_seq_q;
    logic [3:0]  ack_seq_q;
    logic [2:0]  remote_credits_q;
    logic [2:0]  remote_credits_max_q;
    logic        remote_adv_seen_q;
    logic [2:0]  lbad_t1_q;
    logic [1:0]  remote_lcrd_idx_q;
    // SSP Type 2 credit tracking (LCRD2_A..D, lc_info[2]==1).
    logic [2:0]  remote_credits2_q;
    logic [2:0]  remote_credits2_max_q;
    logic        remote_adv2_seen_q;
    logic [2:0]  lbad_t2_q;
    logic [1:0]  remote_lcrd2_idx_q;
    logic        lbad_wait_q;
    logic        recovery_req_q;
    logic        hp_pending_done_q, credit_done_q;
    logic [11:0] hp_pending_timer_q;
    logic [19:0] credit_timer_q;

    logic portcap_pending_q, portcfg_pending_q;
    logic portcap_sent_q;
    logic lgood_pending_q;
    logic [3:0] lgood_fifo_mem [0:7];
    logic [2:0] lgood_wr_ptr_q, lgood_rd_ptr_q;
    logic [3:0] lgood_count_q;
    logic [2:0] lcrd_pending_q;
    logic [1:0] lcrd_idx_q;
    logic [2:0] lcrd2_pending_q;
    logic [1:0] lcrd2_idx_q;
    logic lbad_pending_q, lrty_pending_q, retransmit_pending_q;
    logic lup_pending_q;
    logic lau_pending_q, lxu_pending_q, pm_block_q;
    logic [1:0] lgo_kind_q;
    logic lgo_u1_q, lgo_u2_q, lgo_u3_q;
    logic [10:0] lup_timer_q;
    logic [3:0] lgood_val_q;
    logic [7:0] u2_timeout_q;

    logic adv_received_q;
    logic link_activity_q;

    // RX header state.
    logic [3:0]  rx_seq_q;
    logic [31:0] hdr_dw0_q, hdr_dw1_q, hdr_dw2_q;
    logic [15:0] hdr_crc16_state_q;
    logic        rx_hp_pulse_q;
    // Eight-entry Rx Header Buffer FIFO (4 Type 1 + 4 Type 2 in SSP Gen 2,
    // 4 total in SS Gen 1) so Type 1 and Type 2 credits never collide!
    logic [31:0] rx_hp_dw0_mem [0:7];
    logic [31:0] rx_hp_dw1_mem [0:7];
    logic [31:0] rx_hp_dw2_mem [0:7];
    logic        rx_hp_t2_mem  [0:7];
    logic [2:0]  rx_hp_wr_ptr_q, rx_hp_rd_ptr_q;
    logic [3:0]  rx_hp_count_q;
    logic [2:0]  rx_hp_t1_cnt_q;
    logic [2:0]  rx_hp_t2_cnt_q;
    logic        rx_hp_presented_q;

    logic [15:0] dpp_len_q;
    logic        dpp_expected_q;

    // -------------------------------------------------------------------------
    // RX header parser.
    // -------------------------------------------------------------------------
    localparam logic [3:0] RX_IDLE      = 4'd0;
    localparam logic [3:0] RX_HDR_DW0   = 4'd1;
    localparam logic [3:0] RX_HDR_DW1   = 4'd2;
    localparam logic [3:0] RX_HDR_DW2   = 4'd3;
    localparam logic [3:0] RX_HDR_TAIL  = 4'd4;
    localparam logic [3:0] RX_LC_WORD   = 4'd5;
    localparam logic [3:0] RX_WAIT_DPP  = 4'd6;
    localparam logic [3:0] RX_DPP_WORD  = 4'd7;
    logic [3:0] rx_state_q;
    logic       rx_lc_return_q;

    wire [31:0] rx_hdr_tail_lcw = rx_word_data_q[31:16];
    wire [10:0] rx_hdr_tail_lcw_info = rx_hdr_tail_lcw[10:0];
    wire [4:0]  rx_hdr_tail_lcw_crc = rx_hdr_tail_lcw[15:11];
    wire [15:0] rx_hdr_crc16_expected = crc16_value(hdr_crc16_state_q);
    wire        rx_hdr_crc16_ok = (rx_word_data_q[15:0] == rx_hdr_crc16_expected);
    wire        rx_hdr_lcw_ok = (crc5_11(rx_hdr_tail_lcw_info) == rx_hdr_tail_lcw_crc);
    wire [3:0]  rx_hdr_seq = rx_hdr_tail_lcw_info[3:0] & seq_mask_w;
    wire        rx_hdr_good = rx_hdr_crc16_ok & rx_hdr_lcw_ok;

    wire [4:0]  rx_hdr_type = hdr_dw0_q[4:0];
    wire [3:0]  rx_hdr_lmp_sub = hdr_dw0_q[8:5];
    wire [3:0]  rx_hdr_expected_prev = (rx_seq_q - 4'd1) & seq_mask_w;
    wire        rx_hdr_is_t2 = is_ssp_type2(gen2_active, hdr_dw0_q, hdr_dw1_q);

    // Eight-entry Rx Header Buffer FIFO (4 Type 1 + 4 Type 2 in SSP).
    wire        rx_hp_head_valid = (rx_hp_count_q != 4'd0);
    wire [31:0] rx_hp_head_dw0 = rx_hp_dw0_mem[rx_hp_rd_ptr_q];
    wire [31:0] rx_hp_head_dw1 = rx_hp_dw1_mem[rx_hp_rd_ptr_q];
    wire [31:0] rx_hp_head_dw2 = rx_hp_dw2_mem[rx_hp_rd_ptr_q];
    wire        rx_hp_head_t2  = rx_hp_t2_mem[rx_hp_rd_ptr_q];
    wire        rx_hp_head_lmp = rx_hp_head_valid &&
                                 (rx_hp_head_dw0[4:0] == TYPE_LMP);
    wire        rx_hp_head_link = rx_hp_head_valid &&
                                  ((rx_hp_head_dw0[4:0] == TYPE_LMP) ||
                                   (rx_hp_head_dw0[4:0] == TYPE_ITP));
    wire        lmp_pop = rx_hp_head_valid && rx_hp_head_lmp;
    wire        proto_pop = rx_hp_head_valid && !rx_hp_head_link &&
                            rx_hp_presented_q && rx_hp_release;
    wire        rx_hp_pop_any = rx_hp_head_link | proto_pop;
    wire        rx_hp_full = gen2_active ?
                             (rx_hdr_is_t2 ? (rx_hp_t2_cnt_q == 3'd4) : (rx_hp_t1_cnt_q == 3'd4)) :
                             (rx_hp_count_q == 4'd4);
    // After LBAD, headers already in flight belong to the discarded suffix.
    // Keep parsing in-band Link Commands (especially LRTY), but do not
    // deliver/acknowledge these headers or turn them into sequence errors.
    wire        rx_hdr_tail = (rx_state_q == RX_HDR_TAIL) && rx_word_valid_q && !lbad_wait_q;
    // USB 3.2 7.2.4.1: ALL Header Packets (including ITPs) carry a valid
    // Header Sequence Number, consume an Rx Header Buffer credit, and MUST be
    // acknowledged with LGOOD_n and LCRD_x!
    wire        rx_hdr_accept = rx_hdr_tail && rx_hdr_good &&
                                (rx_hdr_seq == rx_seq_q) && !rx_hp_full;
    wire        rx_hdr_dup = rx_hdr_tail && rx_hdr_good &&
                             (rx_hdr_seq == rx_hdr_expected_prev);
    wire        rx_hdr_seq_err = rx_hdr_tail && rx_hdr_good &&
                                 (rx_hdr_seq != rx_seq_q) &&
                                 (rx_hdr_seq != rx_hdr_expected_prev);
    wire        rx_hdr_bad = rx_hdr_tail && !rx_hdr_good;
    wire        rx_hdr_full_err = rx_hdr_tail && rx_hdr_good && rx_hp_full;
    // USB 3.2 7.2.4.1.13: A retransmitted duplicate header (rx_hdr_dup,
    // seq == rx_seq_q - 1) still consumed an Rx Header Buffer credit at the
    // sender, so we MUST return BOTH LGOOD_n AND LCRD_x (Type 1 or Type 2)!
    // Without returning LCRD for a duplicate header, the host loses 1 credit
    // and its LCRD A/B/C/D index desynchronizes on the next packet!
    wire        lcrd_pop_add  = rx_hp_pop_any && !(gen2_active && rx_hp_head_t2);
    wire        lcrd2_pop_add = rx_hp_pop_any &&  (gen2_active && rx_hp_head_t2);
    wire        lcrd_dup_add  = rx_hdr_dup && !(gen2_active && rx_hdr_is_t2);
    wire        lcrd2_dup_add = rx_hdr_dup &&  (gen2_active && rx_hdr_is_t2);
    wire [1:0]  lcrd_inc_w    = {1'b0, lcrd_pop_add}  + {1'b0, lcrd_dup_add};
    wire [1:0]  lcrd2_inc_w   = {1'b0, lcrd2_pop_add} + {1'b0, lcrd2_dup_add};

    // Link command decode: main RX stream OR fast source_lc bypass (Gen 2).
    // Main RX stream has priority on a same-cycle collision.
    wire        rx_lc_main_valid = (rx_state_q == RX_LC_WORD) && rx_word_valid_q;
    // Keep early post-SDS commands queued through the U0 entry cycle:
    // adv_received_q and the credit counters are reinitialized on that edge.
    wire        rx_lc_fast_valid = u0 && u0_d_q && phy_lc_valid && !rx_lc_main_valid;
    assign      phy_lc_ready     = rx_lc_fast_valid;
    wire        rx_lc_word_valid = rx_lc_main_valid || rx_lc_fast_valid;
    wire [31:0] rx_lc_word_eff   = rx_lc_main_valid ? rx_word_data_q : phy_lc_data;

    wire [15:0] rx_lc_copy   = rx_lc_word_eff[15:0];
    wire [15:0] rx_lc_copy_b = rx_lc_word_eff[31:16];
    wire        rx_lc_ok0    = (crc5_11(rx_lc_copy[10:0])   == rx_lc_copy[15:11]);
    wire        rx_lc_ok1    = (crc5_11(rx_lc_copy_b[10:0]) == rx_lc_copy_b[15:11]);
    wire        rx_lc_ok     = gen2_active ? (rx_lc_ok0 || rx_lc_ok1) :
                                             ((rx_lc_copy == rx_lc_copy_b) && rx_lc_ok0);
    wire [10:0] rx_lc_info   = rx_lc_ok0 ? rx_lc_copy[10:0] : rx_lc_copy_b[10:0];

    wire        rx_lc_lgood = rx_lc_ok &
                              (gen2_active ? ((rx_lc_info & 11'h7F0) == 11'h000) :
                                             ((rx_lc_info & 11'h7F8) == 11'h000));
    wire        rx_lc_lcrd  = rx_lc_ok &
                              (gen2_active ? ((rx_lc_info & 11'h7F8) == 11'h080) :
                                             ((rx_lc_info & 11'h7FC) == 11'h080));
    wire        rx_lc_lcrd_t2 = gen2_active & rx_lc_info[2];
    wire        rx_lc_lcrd1   = rx_lc_lcrd & ~rx_lc_lcrd_t2;
    wire        rx_lc_lcrd2   = rx_lc_lcrd &  rx_lc_lcrd_t2;
    wire        rx_lc_lrty  = rx_lc_ok & (rx_lc_info == LCMD_LRTY);
    wire        rx_lc_lbad  = rx_lc_ok & (rx_lc_info == LCMD_LBAD);
    wire        rx_lc_lgo   = rx_lc_ok & ((rx_lc_info & 11'h7FC) == LCMD_LGO_U) &
                              (rx_lc_info[2:0] != 3'd0);
    wire        rx_lc_lau   = rx_lc_ok & (rx_lc_info == LCMD_LAU);
    wire        rx_lc_lxu   = rx_lc_ok & (rx_lc_info == LCMD_LXU);
    wire        rx_lc_lpma  = rx_lc_ok & (rx_lc_info == LCMD_LPMA);
    wire        rx_lc_ldn   = rx_lc_ok & (rx_lc_info == 11'h580);
    wire        rx_lc_lup   = rx_lc_ok & (rx_lc_info == LCMD_LUP);
    wire [1:0]  rx_lc_lgo_kind = rx_lc_info[1:0];
    wire [3:0]  rx_lc_seq   = rx_lc_info[3:0] & seq_mask_w;

    wire        rx_lc_lgood_ack = rx_lc_word_valid && rx_lc_lgood &&
                                  adv_received_q &&
                                  (rx_lc_seq == ack_seq_q) &&
                                  (tx_hp_count_q != 3'd0) &&
                                  tx_hp_sent_mem[tx_hp_rd_ptr_q];
    wire        rx_lc_lgood_ack_t2 = rx_lc_lgood_ack && tx_hp_t2_mem[tx_hp_rd_ptr_q];
    wire        rx_lc_lgood_ack_t1 = rx_lc_lgood_ack && !tx_hp_t2_mem[tx_hp_rd_ptr_q];

    wire        rx_lc_lcrd_valid = rx_lc_word_valid && rx_lc_lcrd1 &&
                                   (rx_lc_info[1:0] == remote_lcrd_idx_q);
    wire        rx_lc_lcrd_wrap_ok = rx_lc_word_valid && rx_lc_lcrd1 &&
                                     remote_adv_seen_q &&
                                     (rx_lc_info[1:0] == 2'd0) &&
                                     ({1'b0, remote_lcrd_idx_q} == remote_credits_max_q);

    wire        rx_lc_lcrd2_valid = rx_lc_word_valid && rx_lc_lcrd2 &&
                                    (rx_lc_info[1:0] == remote_lcrd2_idx_q);
    wire        rx_lc_lcrd2_wrap_ok = rx_lc_word_valid && rx_lc_lcrd2 &&
                                      remote_adv2_seen_q &&
                                      (rx_lc_info[1:0] == 2'd0) &&
                                      ({1'b0, remote_lcrd2_idx_q} == remote_credits2_max_q);

    wire        rx_lc_lbad_valid = rx_lc_word_valid && rx_lc_lbad;
    wire        rx_lc_lgo_valid = rx_lc_word_valid && rx_lc_lgo;
    wire        rx_lc_lgood_adv = rx_lc_word_valid && rx_lc_lgood &&
                                  !adv_received_q;

    // -------------------------------------------------------------------------
    // DPP parser state and combinational next-state logic.
    // -------------------------------------------------------------------------
    localparam logic [1:0] DPP_PAYLOAD = 2'd0;
    localparam logic [1:0] DPP_TAIL    = 2'd1;
    localparam logic [1:0] DPP_DONE    = 2'd2;

    logic [1:0]  dpp_phase_q;
    logic [10:0] dpp_rem_q;
    logic [31:0] dpp_crc_state_q;
    logic [31:0] dpp_crc_rx_q;
    logic [2:0]  dpp_crc_count_q;
    logic [1:0]  dpp_tail_words_q;
    logic        dpp_ok_q;
    logic        dpp_end_ok_q;

    logic [1:0]  dpp_phase_d;
    logic [10:0] dpp_rem_d;
    logic [31:0] dpp_crc_state_d;
    logic [31:0] dpp_crc_rx_d;
    logic [2:0]  dpp_crc_count_d;
    logic [1:0]  dpp_tail_words_d;
    logic        dpp_ok_d;
    logic        dpp_end_ok_d;
    logic        dpp_done_d;
    logic        dpp_out_valid_d;
    logic [31:0] dpp_out_data_d;
    logic [2:0]  dpp_out_bytes_d;
    logic        dpp_out_last_d;

    // Registered protocol-facing DPP outputs.
    logic        rx_dpp_valid_q;
    logic [31:0] rx_dpp_data_q;
    logic        rx_dpp_hi_valid_q;
    logic [31:0] rx_dpp_hi_data_q;
    wire         rx_pair_w = rx_word_hi_valid_q && (dpp_rem_q >= 11'd8);
    logic [2:0]  rx_dpp_bytes_q;
    logic        rx_dpp_last_q;
    logic        rx_dpp_done_q;
    logic        rx_dpp_ok_q;

    always_comb begin
        dpp_phase_d      = dpp_phase_q;
        dpp_rem_d        = dpp_rem_q;
        dpp_crc_state_d  = dpp_crc_state_q;
        dpp_crc_rx_d     = dpp_crc_rx_q;
        dpp_crc_count_d  = dpp_crc_count_q;
        dpp_tail_words_d = dpp_tail_words_q;
        dpp_ok_d         = dpp_ok_q;
        dpp_end_ok_d     = dpp_end_ok_q;
        dpp_done_d       = 1'b0;
        dpp_out_valid_d  = 1'b0;
        dpp_out_data_d   = 32'h0000_0000;
        dpp_out_bytes_d  = 3'd0;
        dpp_out_last_d   = 1'b0;

        if (rx_state_q == RX_DPP_WORD && rx_word_valid_q) begin
            case (dpp_phase_q)
                DPP_PAYLOAD: begin
                    if (dpp_rem_q >= 11'd4) begin
                        dpp_out_valid_d = 1'b1;
                        dpp_out_data_d  = rx_word_data_q;
                        dpp_out_bytes_d = 3'd4;
                        dpp_out_last_d  = dpp_rem_q == (rx_pair_w ? 11'd8 : 11'd4);
                        dpp_crc_state_d = rx_pair_w ?
                            crc32_8byte(dpp_crc_state_q, {rx_word_hi_data_q,rx_word_data_q}) :
                            crc32_4byte(dpp_crc_state_q, rx_word_data_q);
                        dpp_rem_d       = dpp_rem_q - (rx_pair_w ? 11'd8 : 11'd4);
                        if (dpp_out_last_d) begin
                            dpp_phase_d      = DPP_TAIL;
                            dpp_tail_words_d = 2'd0;
                            dpp_crc_count_d  = 3'd0;
                        end
                    end else begin
                        dpp_out_valid_d = 1'b1;
                        dpp_out_data_d  = rx_word_data_q;
                        dpp_out_bytes_d = dpp_rem_q[2:0];
                        dpp_out_last_d  = 1'b1;
                        case (dpp_rem_q[2:0])
                            3'd1: begin
                                dpp_crc_state_d = crc32_1byte(dpp_crc_state_q,
                                                              rx_word_data_q);
                                dpp_crc_rx_d = {8'h00, rx_word_data_q[31:24],
                                                rx_word_data_q[23:16],
                                                rx_word_data_q[15:8]};
                                dpp_crc_count_d = 3'd3;
                            end
                            3'd2: begin
                                dpp_crc_state_d = crc32_2byte(dpp_crc_state_q,
                                                              rx_word_data_q);
                                dpp_crc_rx_d = {16'h0000, rx_word_data_q[31:24],
                                                rx_word_data_q[23:16]};
                                dpp_crc_count_d = 3'd2;
                            end
                            3'd3: begin
                                dpp_crc_state_d = crc32_3byte(dpp_crc_state_q,
                                                              rx_word_data_q);
                                dpp_crc_rx_d = {24'h000000, rx_word_data_q[31:24]};
                                dpp_crc_count_d = 3'd1;
                            end
                            default: ;
                        endcase
                        dpp_rem_d        = 11'd0;
                        dpp_phase_d      = DPP_TAIL;
                        dpp_tail_words_d = 2'd0;
                    end
                end

                DPP_TAIL: begin
                    if (dpp_tail_words_q == 2'd0) begin
                        // First word after the payload contains the remaining
                        // CRC bytes (or the complete CRC word for aligned data).
                        case (dpp_crc_count_q)
                            3'd0: dpp_crc_rx_d = rx_word_data_q;
                            3'd1: dpp_crc_rx_d = {rx_word_data_q[23:16],
                                                  rx_word_data_q[15:8],
                                                  rx_word_data_q[7:0],
                                                  dpp_crc_rx_q[7:0]};
                            3'd2: dpp_crc_rx_d = {rx_word_data_q[15:8],
                                                  rx_word_data_q[7:0],
                                                  dpp_crc_rx_q[15:0]};
                            3'd3: dpp_crc_rx_d = {rx_word_data_q[7:0],
                                                  dpp_crc_rx_q[23:0]};
                            default: ;
                        endcase
                        // The bytes above the CRC are the first END symbols
                        // for unaligned payloads.
                        case (dpp_crc_count_q)
                            3'd1: if (!(rx_word_data_q[31:24] == SYM_END &&
                                        rx_word_ctrl_q == 4'b1000))
                                dpp_end_ok_d = 1'b0;
                            3'd2: if (!(rx_word_data_q[31:16] == {SYM_END, SYM_END} &&
                                        rx_word_ctrl_q == 4'b1100))
                                dpp_end_ok_d = 1'b0;
                            3'd3: if (!(rx_word_data_q[31:8] ==
                                        {SYM_END, SYM_END, SYM_END} &&
                                        rx_word_ctrl_q == 4'b1110))
                                dpp_end_ok_d = 1'b0;
                            default: ;
                        endcase
                        dpp_tail_words_d = 2'd1;
                    end else if (dpp_tail_words_q == 2'd1) begin
                        // Second tail word completes the DPP. The CRC was
                        // computed over the payload bytes; compare it now.
                        case (dpp_crc_count_q)
                            3'd0: if (!(rx_word_data_q == FRAMING_END &&
                                        rx_word_ctrl_q == 4'b1111))
                                dpp_end_ok_d = 1'b0;
                            3'd1: if (!(rx_word_data_q[23:0] ==
                                        {SYM_EPF, SYM_END, SYM_END} &&
                                        rx_word_ctrl_q == 4'b0111))
                                dpp_end_ok_d = 1'b0;
                            3'd2: if (!(rx_word_data_q[15:0] ==
                                        {SYM_EPF, SYM_END} &&
                                        rx_word_ctrl_q == 4'b0011))
                                dpp_end_ok_d = 1'b0;
                            3'd3: if (!(rx_word_data_q[7:0] == SYM_EPF &&
                                        rx_word_ctrl_q == 4'b0001))
                                dpp_end_ok_d = 1'b0;
                            default: ;
                        endcase
                        dpp_ok_d         = (dpp_crc_rx_q ==
                                            crc32_value(dpp_crc_state_q)) &
                                           dpp_end_ok_d;
                        dpp_done_d       = 1'b1;
                        dpp_phase_d      = DPP_DONE;
                        dpp_tail_words_d = 2'd2;
                    end
                end

                default: ;
            endcase
        end
    end

    // -------------------------------------------------------------------------
    // TX FSM.
    // -------------------------------------------------------------------------
    localparam logic [3:0] TX_IDLE        = 4'd0;
    localparam logic [3:0] TX_LC0         = 4'd1;
    localparam logic [3:0] TX_LC1         = 4'd2;
    localparam logic [3:0] TX_HP0         = 4'd3;
    localparam logic [3:0] TX_HP1         = 4'd4;
    localparam logic [3:0] TX_HP2         = 4'd5;
    localparam logic [3:0] TX_HP3         = 4'd6;
    localparam logic [3:0] TX_HP4         = 4'd7;
    localparam logic [3:0] TX_DPP_SOF     = 4'd8;
    localparam logic [3:0] TX_DPP_DATA    = 4'd9;
    localparam logic [3:0] TX_DPP_TAIL1   = 4'd10;
    localparam logic [3:0] TX_DPP_TAIL2   = 4'd11;
    localparam logic [3:0] TX_DPP_ABORT   = 4'd12;

    logic [3:0]  tx_state_q;
    logic [10:0] lc_info_q;
    logic [15:0] tx_crc16_state_q;
    logic [31:0] tx_crc32_state_q;
    logic [31:0] dpp_tail1_q, dpp_tail2_q;
    logic [3:0]  dpp_ctrl1_q, dpp_ctrl2_q;
    logic [2:0]  dpp_b_q;
    logic        packet_active_q;
    logic        tx_dpp_done_q;

    wire [31:0] tx_hp_cur_dw0 = tx_hp_dw0_mem[tx_hp_send_ptr_q];
    wire [31:0] tx_hp_cur_dw1 = tx_hp_dw1_mem[tx_hp_send_ptr_q];
    wire [31:0] tx_hp_cur_dw2 = tx_hp_dw2_mem[tx_hp_send_ptr_q];
    wire        tx_hp_cur_dpp = tx_hp_dpp_mem[tx_hp_send_ptr_q] &
                                ~tx_hp_sent_mem[tx_hp_send_ptr_q];
    // USB 3.2 7.2.4.1.13: in Gen 2 (SSP), a retransmitted DPH (DL=1) must be
    // followed by a 4-byte DPPABORT (EDB) so the receiver's framing parser stays aligned.
    wire        tx_hp_cur_null = gen2_active & tx_hp_dpp_mem[tx_hp_send_ptr_q] &
                                 tx_hp_sent_mem[tx_hp_send_ptr_q];
    wire        tx_hp_cur_t2  = tx_hp_t2_mem[tx_hp_send_ptr_q];
    wire [3:0]  tx_hp_cur_seq = tx_hp_seq_mem[tx_hp_send_ptr_q] & seq_mask_w;
    wire        tx_hp_cur_dl  = tx_hp_sent_mem[tx_hp_send_ptr_q];

    // Registered PHY TX output stage. This breaks the long combinational
    // protocol -> link -> PHY path while preserving the valid/ready contract.
    logic        tx_out_valid_q;
    logic [31:0] tx_out_data_q;
    logic        tx_out_hi_valid_q;
    logic [31:0] tx_out_hi_data_q;
    logic        tx_out_quad_valid_q;
    logic [63:0] tx_out_quad_data_q;
    logic [3:0]  tx_out_ctrl_q;
    logic        tx_out_first_q;
    logic        tx_out_last_q;
    wire         tx_pipe_ready = ~tx_out_valid_q | phy_tx_ready;
    wire         lup_due = u0 & ~lup_pending_q & (tx_state_q == TX_IDLE) &
                           ~tx_out_valid_q & (lup_timer_q == 11'd1249);
    wire         tx_hp_sent_unacked = (tx_hp_count_q > tx_hp_unsent_q);
    wire         hp_pending_wait = u0 & ~(rx_lc_word_valid & (rx_lc_lgood | rx_lc_lbad)) &
                                   (~adv_received_q | tx_hp_sent_unacked);
    // USB 3.2 7.2.4.1.6: CREDIT_HP_TIMER runs when remote Rx Header Buffer
    // credits are below the partner's advertised capacity (not hardcoded 4:
    // hubs/hosts frequently advertise 2..4 credits). Start the timer only
    // when we have sent a header (or are blocked waiting for a credit) and
    // stop once credits recover to the initial post-U0 advertised level or
    // when no credit is missing.
    wire         credit_missing = (remote_credits_q < remote_credits_max_q) ||
                                  (gen2_active && (remote_credits2_q < remote_credits2_max_q));
    wire         credit_wait = u0 & adv_received_q & ~(rx_lc_word_valid & rx_lc_lcrd) &
                               ((remote_credits_q == 3'd0) ||
                                (gen2_active && (remote_credits2_q == 3'd0)) ||
                                credit_missing);
    wire         tx_lau_exit_w = (tx_state_q == TX_LC1) &&
                                 (lc_info_q == LCMD_LAU) && (lgo_kind_q != 2'd0);
    wire         tx_chain_any_w = u0 & ~retransmit_pending_q & tx_pipe_ready &
                                  (((tx_state_q == TX_LC1) & ~tx_lau_exit_w) |
                                   ((tx_state_q == TX_DPP_TAIL1) & (dpp_b_q == 3'd0)) |
                                   (tx_state_q == TX_DPP_TAIL2) |
                                   (tx_state_q == TX_DPP_ABORT));
    wire         tx_chain_lc_w  = tx_chain_any_w |
                                  (u0 & ~retransmit_pending_q & tx_pipe_ready &
                                   (tx_state_q == TX_HP4) & ~tx_hp_cur_dpp & ~tx_hp_cur_null);
    wire         tx_slot_lc_w   = ((tx_state_q == TX_IDLE) & u0) | tx_chain_lc_w;
    // Fast TX LC bypass (active in Gen 2 whenever phy_tx_lc_ready is high AND
    // !u0_rise so the initial u0_rise LGOOD/LCRD load settles cleanly before
    // fast-path pops begin!).
    // Note: keep LGOOD/LBAD strictly ordered by emitting LGOODs first, then
    // LBAD, then LCRD1/LCRD2 — all concurrently with any active TX DPP!
    wire [3:0]   lgood_head_val = lgood_fifo_mem[lgood_rd_ptr_q] & seq_mask_w;
    wire         tx_use_fast_lc_w = WITH_FAST_TX_LC & gen2_active;
    wire         tx_fast_lc_en_w  = tx_use_fast_lc_w & u0 & ~u0_rise & phy_tx_lc_ready;
    wire         tx_fast_lgood_w = tx_fast_lc_en_w & (lgood_count_q != 4'd0);
    wire         tx_fast_lbad_w  = tx_fast_lc_en_w & (lgood_count_q == 4'd0) & lbad_pending_q;
    wire         tx_fast_lcrd1_w = tx_fast_lc_en_w & (lgood_count_q == 4'd0) & ~lbad_pending_q &
                                   (lcrd_pending_q != 3'd0);
    // Limit the backlog in front of host ACK TPs, not the endpoint NumP.
    // Initial advertisements, LGOOD/LBAD and Type 1 remain unthrottled.
    // The ordinary counter and rotating LCRD2 index are the only accounting:
    // held credits remain pending; the fourth one is always eligible. Release
    // all of them after 4.096 us without a full Bulk OUT header, on any other
    // Type 2 traffic, and on U0 exit. No timer is in the payload data path.
    logic [9:0] burst_timer_q;
    always_ff @(posedge clk) begin
        if (rst || link_reset || !u0 || u0_rise || !gen2_active || t2_hold == 0)
            burst_timer_q <= '0;
        else if (rx_hdr_accept && rx_hdr_is_t2)
            burst_timer_q <= (hdr_dw1_q[31:16] == 16'd1024 &&
                              hdr_dw1_q[11:7] == {4'd2,1'b0}) ? 10'd512 : 10'd0;
        else if (burst_timer_q != 0) burst_timer_q <= burst_timer_q - 1'b1;
    end
    wire [2:0] t2_reserve = (burst_timer_q != 0) ? {1'b0,t2_hold} : 3'd0;
    wire         tx_fast_lcrd2_w = tx_fast_lc_en_w & (lgood_count_q == 4'd0) & ~lbad_pending_q &
                                   (lcrd_pending_q == 3'd0) & (lcrd2_pending_q > t2_reserve);
    wire         tx_fast_lc_fire_w = tx_fast_lgood_w | tx_fast_lbad_w |
                                     tx_fast_lcrd1_w | tx_fast_lcrd2_w;
    wire [10:0]  tx_fast_lc_info_w =
        tx_fast_lgood_w ? (LCMD_LGOOD | {7'd0, lgood_head_val}) :
        tx_fast_lbad_w  ? LCMD_LBAD :
        tx_fast_lcrd1_w ? (LCMD_LCRD | {9'd0, lcrd_idx_q}) :
                          (LCMD_LCRD | {8'd0, 1'b1, lcrd2_idx_q});
    wire [4:0]   tx_fast_lc_crc5_w = crc5_11(tx_fast_lc_info_w);
    assign       phy_tx_lc_valid   = tx_fast_lc_fire_w;
    assign       phy_tx_lc_data    = {tx_fast_lc_crc5_w, tx_fast_lc_info_w,
                                      tx_fast_lc_crc5_w, tx_fast_lc_info_w};

    wire         lcrd_sub = tx_fast_lcrd1_w |
                            (tx_slot_lc_w & ~tx_use_fast_lc_w &
                             ~lrty_pending_q & ~lbad_pending_q &
                             ~lau_pending_q & ~lxu_pending_q &
                             (lgood_count_q == 4'd0) &
                             (lcrd_pending_q != 3'd0));
    wire         lcrd2_sub = tx_fast_lcrd2_w |
                             (tx_slot_lc_w & ~tx_use_fast_lc_w &
                              ~lrty_pending_q & ~lbad_pending_q &
                              ~lau_pending_q & ~lxu_pending_q &
                              (lgood_count_q == 4'd0) &
                              (lcrd_pending_q == 3'd0) &
                              (lcrd2_pending_q != 3'd0));
    wire         lgood_pop = tx_fast_lgood_w |
                             (tx_slot_lc_w & ~tx_use_fast_lc_w &
                              ~lrty_pending_q & ~lbad_pending_q &
                              ~lau_pending_q & ~lxu_pending_q &
                              (lgood_count_q != 4'd0));
    wire         lgood_push = (rx_hdr_accept | rx_hdr_dup) & u0;

    // One-word DPP input register. The endpoint payload memory is registered
    // here before the CRC/tail logic, which keeps the endpoint RAM read out of
    // the link-layer CRC-to-output path.
    logic [31:0] dpp_in_data_q;
    logic [31:0] dpp_in_hi_data_q;
    logic        dpp_in_hi_valid_q;
    logic        dpp_in_quad_valid_q;
    logic [63:0] dpp_in_quad_data_q;
    logic [2:0]  dpp_in_bytes_q;
    logic        dpp_in_last_q;
    logic        dpp_in_valid_q;
    wire         dpp_in_consume = (tx_state_q == TX_DPP_DATA) & tx_pipe_ready &
                                  dpp_in_valid_q;
    wire         dpp_in_load = tx_dpp_valid & (~dpp_in_valid_q | dpp_in_consume);
    assign tx_dpp_ready = ~dpp_in_valid_q | dpp_in_consume;

    logic        tx_mux_valid;
    logic [31:0] tx_mux_data;
    logic [3:0]  tx_mux_ctrl;
    logic        tx_mux_first;
    logic        tx_mux_last;

    wire [10:0] hp_lcw_info = {1'b0, tx_hp_cur_dl, 5'b00000, tx_hp_cur_seq};
    wire [15:0] hp_lcw = {crc5_11(hp_lcw_info), hp_lcw_info};
    wire [31:0] hp_tail_word = {hp_lcw, crc16_value(tx_crc16_state_q)};
    wire [10:0] lc_info_sel =
        lrty_pending_q ? LCMD_LRTY :
        (~tx_use_fast_lc_w & lbad_pending_q) ? LCMD_LBAD :
        lau_pending_q ? LCMD_LAU :
        lxu_pending_q ? LCMD_LXU :
        (lgood_count_q != 4'd0) ? (LCMD_LGOOD | {7'd0, lgood_head_val}) :
        (lcrd_pending_q != 3'd0) ? (LCMD_LCRD | {9'd0, lcrd_idx_q}) :
        (lcrd2_pending_q != 3'd0) ? (LCMD_LCRD | {8'd0, 1'b1, lcrd2_idx_q}) : 11'h000;
    wire        lc_pending_any = lrty_pending_q |
                                 lau_pending_q | lxu_pending_q |
                                 (~tx_use_fast_lc_w & (lbad_pending_q |
                                                       (lgood_count_q != 4'd0) |
                                                       (lcrd_pending_q != 3'd0) |
                                                       (lcrd2_pending_q != 3'd0)));
    wire        lpm_idle = u0 & adv_received_q & ~pm_block_q &
                           (tx_hp_count_q == 3'd0) & ~tx_hp_valid &
                           (rx_hp_count_q == 4'd0) & ~dpp_expected_q &
                           (tx_state_q == TX_IDLE) & ~lc_pending_any &
                           ~lbad_wait_q;
    // In USB 3.2 7.2.4.1.1, a received LGOOD/LCRD/LUP/LDN or header resets
    // the 10 us LUP timer only for TX; LUP is sent whenever TX has been idle
    // for 10 us (already handled by lup_timer_q). Also ensure rx_lc_lcrd is
    // accepted even before adv_received_q if host sends LCRD right after LGOOD.
    wire [4:0]  lc_crc5 = crc5_11(lc_info_q);
    wire [31:0] lc_word = {lc_crc5, lc_info_q, lc_crc5, lc_info_q};

    // DPP TX CRC/tail combinational logic.
    logic [31:0] dpp_crc_state_next;
    logic [31:0] dpp_crc_value_next;
    logic [31:0] dpp_word;
    logic [31:0] dpp_tail1;
    logic [31:0] dpp_tail2;
    logic [3:0]  dpp_ctrl1;
    logic [3:0]  dpp_ctrl2;

    always_comb begin
        case (dpp_in_bytes_q)
            3'd1: dpp_crc_state_next = crc32_1byte(tx_crc32_state_q, dpp_in_data_q);
            3'd2: dpp_crc_state_next = crc32_2byte(tx_crc32_state_q, dpp_in_data_q);
            3'd3: dpp_crc_state_next = crc32_3byte(tx_crc32_state_q, dpp_in_data_q);
            3'd4: dpp_crc_state_next = dpp_in_quad_valid_q ?
                crc32_16byte(tx_crc32_state_q, {dpp_in_quad_data_q,dpp_in_hi_data_q,dpp_in_data_q}) :
                dpp_in_hi_valid_q ?
                crc32_8byte(tx_crc32_state_q, {dpp_in_hi_data_q,dpp_in_data_q}) :
                crc32_4byte(tx_crc32_state_q, dpp_in_data_q);
            default: dpp_crc_state_next = tx_crc32_state_q;
        endcase
        dpp_crc_value_next = crc32_value(dpp_crc_state_next);
        dpp_word  = dpp_in_data_q;
        dpp_tail1 = 32'h0000_0000;
        dpp_tail2 = FRAMING_END;
        dpp_ctrl1 = 4'b0000;
        dpp_ctrl2 = 4'b1111;

        if (dpp_in_last_q) begin
            case (dpp_in_bytes_q)
                3'd0: begin
                    dpp_word  = dpp_crc_value_next;
                    dpp_tail1 = FRAMING_END;
                    dpp_ctrl1 = 4'b1111;
                    dpp_tail2 = FRAMING_END;
                    dpp_ctrl2 = 4'b1111;
                end
                3'd4: begin
                    dpp_word  = dpp_in_data_q;
                    dpp_tail1 = dpp_crc_value_next;
                    dpp_ctrl1 = 4'b0000;
                    dpp_tail2 = FRAMING_END;
                    dpp_ctrl2 = 4'b1111;
                end
                3'd1: begin
                    dpp_word  = {dpp_crc_value_next[23:0], dpp_in_data_q[7:0]};
                    dpp_tail1 = {SYM_END, SYM_END, SYM_END, dpp_crc_value_next[31:24]};
                    dpp_ctrl1 = 4'b1110;
                    dpp_tail2 = {24'h000000, SYM_EPF};
                    dpp_ctrl2 = 4'b0001;
                end
                3'd2: begin
                    dpp_word  = {dpp_crc_value_next[15:0], dpp_in_data_q[15:0]};
                    dpp_tail1 = {SYM_END, SYM_END, dpp_crc_value_next[31:16]};
                    dpp_ctrl1 = 4'b1100;
                    dpp_tail2 = {16'h0000, SYM_EPF, SYM_END};
                    dpp_ctrl2 = 4'b0011;
                end
                3'd3: begin
                    dpp_word  = {dpp_crc_value_next[7:0], dpp_in_data_q[23:0]};
                    dpp_tail1 = {SYM_END, dpp_crc_value_next[31:8]};
                    dpp_ctrl1 = 4'b1000;
                    dpp_tail2 = {8'h00, SYM_EPF, SYM_END, SYM_END};
                    dpp_ctrl2 = 4'b0111;
                end
                default: begin
                    dpp_word  = dpp_in_data_q;
                    dpp_tail1 = dpp_crc_value_next;
                    dpp_ctrl1 = 4'b0000;
                    dpp_tail2 = FRAMING_END;
                    dpp_ctrl2 = 4'b1111;
                end
            endcase
        end
    end

    // Protocol-facing TX ready and header FIFO load.
    wire tx_hp_full = (tx_hp_count_q == 3'd4);
    wire load_portcap = u0 & adv_received_q & ~tx_hp_full &
                        ~lbad_pending_q & ~lrty_pending_q & ~retransmit_pending_q &
                        ~pm_block_q &
                        portcap_pending_q;
    wire load_portcfg = u0 & adv_received_q & ~tx_hp_full &
                        ~lbad_pending_q & ~lrty_pending_q & ~retransmit_pending_q &
                        ~pm_block_q &
                        ~portcap_pending_q & portcfg_pending_q;
    assign tx_hp_ready = u0 & adv_received_q & ~tx_hp_full &
                         ~portcap_pending_q & ~portcfg_pending_q &
                         ~pm_block_q &
                         ~lbad_pending_q & ~lrty_pending_q & ~retransmit_pending_q;
    assign tx_hp_busy = tx_hp_full;
    wire load_proto = tx_hp_valid & tx_hp_ready;
    wire tx_hp_load = load_portcap | load_portcfg | load_proto;
    wire [31:0] tx_hp_load_dw0 = load_portcap ? (gen2_active ? 32'h0000_0080 : 32'h0000_0280) :
                                 load_portcfg ? (gen2_active ? 32'h0000_00C0 : 32'h0000_02C0) : tx_hp_dw0;
    wire [31:0] tx_hp_load_dw1 = load_portcap ? (gen2_active ? 32'h0002_0000 : 32'h0002_0004) :
                                 load_portcfg ? 32'h0000_0000 :
                                 stamp_ssp_tt(gen2_active, tx_hp_dw0, tx_hp_dw1);
    wire [31:0] tx_hp_load_dw2 = load_portcap ? 32'h0000_0000 :
                                 load_portcfg ? 32'h0000_0000 : tx_hp_dw2;
    wire tx_hp_load_dpp = load_portcap ? 1'b0 :
                          load_portcfg ? 1'b0 : tx_hp_dpp;
    wire tx_hp_load_t2  = load_portcap ? 1'b0 :
                          load_portcfg ? 1'b0 :
                          is_ssp_type2(gen2_active, tx_hp_load_dw0, tx_hp_load_dw1);
    wire tx_hp_cur_has_credit = tx_hp_cur_t2 ? (remote_credits2_q != 3'd0) :
                                               (remote_credits_q  != 3'd0);
    wire tx_hp_start = adv_received_q & ~retransmit_pending_q &
                       (tx_hp_unsent_q != 3'd0) &
                       tx_hp_cur_has_credit;
    wire tx_hp_send_done    = (tx_state_q == TX_HP4) & tx_pipe_ready;
    // A header finishing on/after LBAD and before LRTY belongs to the
    // discarded suffix. Finish the wire packet, but charge the peer only
    // when we replay it. The LBAD rollback already covers earlier headers.
    wire tx_hp_charge = tx_hp_send_done && !rx_lc_lbad_valid && !retransmit_pending_q;
    wire tx_hp_send_done_t1 = tx_hp_charge & ~tx_hp_cur_t2;
    wire tx_hp_send_done_t2 = tx_hp_charge &  tx_hp_cur_t2;
    wire tx_hp_retransmit = retransmit_pending_q & (adv_received_q | rx_lc_lgood_adv) &
                            (tx_hp_count_q != 3'd0) & (tx_state_q == TX_IDLE);

    // The protocol layer has one payload source. Its DPH may be queued
    // behind a TP, so the current FIFO head cannot tell us whether a
    // payload is outstanding at U0 exit.
    logic tx_payload_owned_q;
    always_ff @(posedge clk) begin
        if (rst_l || !u0)
            tx_payload_owned_q <= 1'b0;
        else if (tx_hp_load && tx_hp_load_dpp)
            tx_payload_owned_q <= 1'b1;
        else if (tx_state_q == TX_DPP_DATA && dpp_in_valid_q &&
                 tx_pipe_ready && dpp_in_last_q)
            tx_payload_owned_q <= 1'b0;
    end

    // Detect how many unacknowledged headers in our TX buffer were already
    // received by the partner before Recovery (USB 3.2 7.2.4.1.13).
    logic [2:0] adv_drop_cnt_w;
    always_comb begin
        adv_drop_cnt_w = 3'd0;
        if (rx_lc_lgood_adv && (tx_hp_count_q != 3'd0)) begin
            if ((tx_hp_count_q >= 3'd4) &&
                (tx_hp_seq_mem[tx_hp_rd_ptr_q + 2'd3] == rx_lc_seq)) begin
                adv_drop_cnt_w = 3'd4;
            end else if ((tx_hp_count_q >= 3'd3) &&
                         (tx_hp_seq_mem[tx_hp_rd_ptr_q + 2'd2] == rx_lc_seq)) begin
                adv_drop_cnt_w = 3'd3;
            end else if ((tx_hp_count_q >= 3'd2) &&
                         (tx_hp_seq_mem[tx_hp_rd_ptr_q + 2'd1] == rx_lc_seq)) begin
                adv_drop_cnt_w = 3'd2;
            end else if (tx_hp_seq_mem[tx_hp_rd_ptr_q] == rx_lc_seq) begin
                adv_drop_cnt_w = 3'd1;
            end
        end
    end
    wire       rx_lc_lgood_adv_drop   = (adv_drop_cnt_w != 3'd0);
    wire [2:0] tx_hp_count_after_drop = tx_hp_count_q - adv_drop_cnt_w;
    wire [1:0] tx_hp_rd_after_drop    = tx_hp_rd_ptr_q + adv_drop_cnt_w[1:0];

    assign link_activity = link_activity_q;

    // -------------------------------------------------------------------------
    // Link control, header, DPP parser and TX scheduler registers.
    // -------------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst_l) begin
            rx_state_q          <= RX_IDLE;
            rx_lc_return_q      <= 1'b0;
            rx_seq_q            <= 4'd0;
            hdr_dw0_q           <= 32'h0000_0000;
            hdr_dw1_q           <= 32'h0000_0000;
            hdr_dw2_q           <= 32'h0000_0000;
            hdr_crc16_state_q   <= 16'hFFFF;
            rx_hp_pulse_q       <= 1'b0;
            rx_hp_presented_q   <= 1'b0;
            dpp_len_q           <= 16'd0;
            dpp_expected_q      <= 1'b0;
            dpp_phase_q         <= DPP_DONE;
            dpp_rem_q           <= 11'd0;
            dpp_crc_state_q     <= 32'hFFFF_FFFF;
            dpp_crc_rx_q        <= 32'h0000_0000;
            dpp_crc_count_q     <= 3'd0;
            dpp_tail_words_q    <= 2'd0;
            dpp_ok_q            <= 1'b0;
            dpp_end_ok_q        <= 1'b0;
            rx_dpp_valid_q      <= 1'b0;
            rx_dpp_data_q       <= 32'h0000_0000;
            rx_dpp_hi_data_q    <= '0;
            rx_dpp_hi_valid_q   <= 1'b0;
            rx_dpp_bytes_q      <= 3'd0;
            rx_dpp_last_q       <= 1'b0;
            rx_dpp_done_q       <= 1'b0;
            rx_dpp_ok_q         <= 1'b0;
            tx_seq_q            <= 4'd0;
            ack_seq_q           <= 4'd0;
            remote_lcrd_idx_q   <= 2'd0;
            remote_lcrd2_idx_q  <= 2'd0;
            lbad_wait_q         <= 1'b0;
            recovery_req_q      <= 1'b0;
            portcap_pending_q   <= 1'b0;
            portcap_sent_q      <= 1'b0;
            portcfg_pending_q   <= 1'b0;
            lgood_pending_q     <= 1'b0;
            lgood_wr_ptr_q      <= 3'd0;
            lgood_rd_ptr_q      <= 3'd0;
            lgood_count_q       <= 4'd0;
            lcrd_pending_q      <= 3'd0;
            lcrd_idx_q          <= 2'd0;
            lcrd2_pending_q     <= 3'd0;
            lcrd2_idx_q         <= 2'd0;
            lbad_pending_q      <= 1'b0;
            lrty_pending_q      <= 1'b0;
            retransmit_pending_q <= 1'b0;
            lup_pending_q       <= 1'b0;
            lau_pending_q       <= 1'b0;
            lxu_pending_q       <= 1'b0;
            pm_block_q          <= 1'b0;
            lgo_kind_q          <= 2'd0;
            lgo_u1_q            <= 1'b0;
            lgo_u2_q            <= 1'b0;
            lgo_u3_q            <= 1'b0;
            lgood_val_q         <= 4'd0;
            u2_timeout_q        <= 8'd0;
            adv_received_q      <= 1'b0;
            link_activity_q     <= 1'b0;
            tx_state_q          <= TX_IDLE;
            lc_info_q           <= 11'h000;
            tx_crc16_state_q    <= 16'hFFFF;
            tx_crc32_state_q    <= 32'hFFFF_FFFF;
            dpp_tail1_q         <= 32'h0000_0000;
            dpp_tail2_q         <= 32'h0000_0000;
            dpp_ctrl1_q         <= 4'b0000;
            dpp_ctrl2_q         <= 4'b0000;
            dpp_b_q             <= 3'd0;
            packet_active_q     <= 1'b0;
            tx_dpp_done_q       <= 1'b0;
        end else begin
            // Defaults: one-cycle pulses.
            rx_hp_pulse_q  <= 1'b0;
            rx_dpp_valid_q <= 1'b0;
            rx_dpp_hi_valid_q <= 1'b0;
            rx_dpp_done_q  <= 1'b0;
            link_activity_q <= 1'b0;
            recovery_req_q <= 1'b0;
            tx_dpp_done_q  <= 1'b0;
            lgo_u1_q       <= 1'b0;
            lgo_u2_q       <= 1'b0;
            lgo_u3_q       <= 1'b0;

            // ----------------------------------------------------------------
            // U0 entry: advertise Rx header sequence and credits.
            // ----------------------------------------------------------------
            if (u0_rise) begin
                lgood_pending_q   <= 1'b1;
                lgood_val_q       <= (rx_seq_q - 4'd1) & seq_mask_w;
                lgood_fifo_mem[3'd0] <= (rx_seq_q - 4'd1) & seq_mask_w;
                lgood_wr_ptr_q    <= 3'd1;
                lgood_rd_ptr_q    <= 3'd0;
                lgood_count_q     <= 4'd1;
                adv_received_q    <= 1'b0;
                remote_lcrd_idx_q <= 2'd0;
                remote_lcrd2_idx_q <= 2'd0;
                if (!portcap_sent_q) begin
                    portcap_pending_q <= 1'b1;
                    portcap_sent_q    <= 1'b1;
                end
                portcfg_pending_q <= 1'b0;
                lbad_pending_q    <= 1'b0;
                lbad_wait_q       <= 1'b0;
                lrty_pending_q    <= 1'b0;
                // On Recovery->U0 re-entry, any unacknowledged TX headers still
                // in the TX buffer must be retransmitted once the partner
                // re-advertises its LGOOD/LCRD credits.
                retransmit_pending_q <= (tx_hp_count_q != 3'd0);
                lup_pending_q     <= 1'b0;
                lau_pending_q     <= 1'b0;
                lxu_pending_q     <= 1'b0;
                pm_block_q        <= 1'b0;
                lgo_kind_q        <= 2'd0;
            end

            if (u0_rise) begin
                // Advertise free Rx Header Buffer credits.
                // Note: if rx_hp_pop_any fires on the exact cycle of u0_rise,
                // account for that pop so we do not under-advertise by 1 credit!
                if (gen2_active) begin
                    lcrd_pending_q  <= 3'd4 - rx_hp_t1_cnt_q + (lcrd_pop_add  ? 3'd1 : 3'd0);
                    lcrd2_pending_q <= 3'd4 - rx_hp_t2_cnt_q + (lcrd2_pop_add ? 3'd1 : 3'd0);
                end else begin
                    lcrd_pending_q  <= 3'd4 - rx_hp_count_q[2:0] + (rx_hp_pop_any ? 3'd1 : 3'd0);
                    lcrd2_pending_q <= 3'd0;
                end
                lcrd_idx_q  <= 2'd0;
                lcrd2_idx_q <= 2'd0;
            end else begin
                begin
                    logic [3:0] nxt_c1, nxt_c2;
                    nxt_c1 = {1'b0, lcrd_pending_q}  + {2'd0, lcrd_inc_w}  - {3'd0, lcrd_sub};
                    nxt_c2 = {1'b0, lcrd2_pending_q} + {2'd0, lcrd2_inc_w} - {3'd0, lcrd2_sub};
                    lcrd_pending_q  <= (nxt_c1 > 4'd4) ? 3'd4 : nxt_c1[2:0];
                    lcrd2_pending_q <= (nxt_c2 > 4'd4) ? 3'd4 : nxt_c2[2:0];
                end
                if (lcrd_sub) lcrd_idx_q <= lcrd_idx_q + 2'd1;
                if (lcrd2_sub) lcrd2_idx_q <= lcrd2_idx_q + 2'd1;

                if (lgood_push && (lgood_count_q < 4'd8)) begin
                    lgood_fifo_mem[lgood_wr_ptr_q] <= rx_hdr_seq;
                    lgood_wr_ptr_q <= lgood_wr_ptr_q + 3'd1;
                end
                if (lgood_pop) begin
                    lgood_rd_ptr_q <= lgood_rd_ptr_q + 3'd1;
                end
                case ({(lgood_push && (lgood_count_q < 4'd8)), lgood_pop})
                    2'b10: lgood_count_q <= lgood_count_q + 4'd1;
                    2'b01: lgood_count_q <= lgood_count_q - 4'd1;
                    default: ;
                endcase
            end

            if (lup_due) begin
                lup_pending_q <= 1'b1;
            end

            // Rx Header Buffer FIFO head handling: LMPs are consumed by the
            // Link Layer; other headers are presented to the Protocol Layer.
            if (lmp_pop && (rx_hp_head_dw0[8:5] == LMP_SUB_PORT_CFG)) begin
                portcfg_pending_q <= 1'b1;
            end
            if (lmp_pop && (rx_hp_head_dw0[8:5] == 4'd2)) begin
                u2_timeout_q <= rx_hp_head_dw0[16:9];
            end
            if (rx_hdr_accept && (rx_hp_count_q == 4'd0) &&
                (rx_hdr_type != TYPE_LMP) && (rx_hdr_type != TYPE_ITP) &&
                !rx_hp_presented_q) begin
                rx_hp_pulse_q     <= 1'b1;
                rx_hp_presented_q <= 1'b1;
            end else if (rx_hp_head_valid && !rx_hp_head_link &&
                         !rx_hp_presented_q) begin
                rx_hp_pulse_q     <= 1'b1;
                rx_hp_presented_q <= 1'b1;
            end
            if (proto_pop) begin
                rx_hp_presented_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // RX parser.
            // ----------------------------------------------------------------
            case (rx_state_q)
                RX_IDLE: begin
                    if (rx_word_valid_q) begin
                        if (rx_word_ctrl_q == 4'hF && rx_word_data_q == FRAMING_SHP) begin
                            hdr_crc16_state_q <= 16'hFFFF;
                            rx_state_q <= RX_HDR_DW0;
                        end else if (rx_word_ctrl_q == 4'hF &&
                                     rx_word_data_q == FRAMING_SLC) begin
                            rx_lc_return_q <= 1'b0;
                            rx_state_q <= RX_LC_WORD;
                        end else if (rx_word_ctrl_q == 4'hF &&
                                     rx_word_data_q == FRAMING_SDP &&
                                     dpp_expected_q) begin
                            dpp_phase_q     <= (dpp_len_q == 16'd0) ?
                                               DPP_TAIL : DPP_PAYLOAD;
                            dpp_rem_q       <= dpp_len_q[10:0];
                            dpp_crc_state_q <= 32'hFFFF_FFFF;
                            dpp_crc_rx_q    <= 32'h0000_0000;
                            dpp_crc_count_q <= 3'd0;
                            dpp_tail_words_q <= 2'd0;
                            dpp_ok_q        <= 1'b1;
                            dpp_end_ok_q    <= 1'b1;
                            rx_state_q      <= RX_DPP_WORD;
                        end
                    end
                end

                RX_HDR_DW0: begin
                    if (rx_word_valid_q) begin
                        hdr_dw0_q         <= rx_word_data_q;
                        hdr_crc16_state_q <= crc16_word(hdr_crc16_state_q,
                                                        rx_word_data_q);
                        rx_state_q <= RX_HDR_DW1;
                    end
                end

                RX_HDR_DW1: begin
                    if (rx_word_valid_q) begin
                        hdr_dw1_q         <= rx_word_data_q;
                        hdr_crc16_state_q <= crc16_word(hdr_crc16_state_q,
                                                        rx_word_data_q);
                        rx_state_q <= RX_HDR_DW2;
                    end
                end

                RX_HDR_DW2: begin
                    if (rx_word_valid_q) begin
                        hdr_dw2_q         <= rx_word_data_q;
                        hdr_crc16_state_q <= crc16_word(hdr_crc16_state_q,
                                                        rx_word_data_q);
                        rx_state_q <= RX_HDR_TAIL;
                    end
                end

                RX_HDR_TAIL: begin
                    if (rx_word_valid_q) begin
                        rx_state_q <= RX_IDLE;
                        if (rx_hdr_bad) begin
                            if (!lbad_wait_q) begin
                                lbad_pending_q <= 1'b1;
                                lbad_wait_q    <= 1'b1;
                            end
                        end else if (rx_hdr_accept) begin
                            rx_seq_q          <= (rx_seq_q + 4'd1) & seq_mask_w;
                            lgood_pending_q   <= 1'b1;
                            lgood_val_q       <= rx_hdr_seq;
                            link_activity_q   <= 1'b1;
                            if (rx_hdr_type == TYPE_DP) begin
                                dpp_len_q      <= hdr_dw1_q[31:16];
                                dpp_expected_q <= 1'b1;
                                rx_state_q     <= RX_WAIT_DPP;
                            end else begin
                                dpp_expected_q <= 1'b0;
                            end
                        end else if (rx_hdr_dup) begin
                            // Duplicate header: re-acknowledge it.
                            lgood_pending_q <= 1'b1;
                            lgood_val_q     <= rx_hdr_seq;
                        end else if (rx_hdr_seq_err || rx_hdr_full_err) begin
                            // Good CRC/framing but unexpected sequence, or
                            // all four Rx Header Buffers occupied.
                            recovery_req_q <= 1'b1;
                        end
                    end
                end

                RX_LC_WORD: begin
                    if (rx_word_valid_q) begin
                        rx_state_q <= rx_lc_return_q ? RX_WAIT_DPP : RX_IDLE;
                        rx_lc_return_q <= 1'b0;
                    end
                end

                RX_WAIT_DPP: begin
                    if (rx_word_valid_q) begin
                        if (rx_word_ctrl_q == 4'hF &&
                            rx_word_data_q == FRAMING_SLC) begin
                            rx_lc_return_q <= 1'b1;
                            rx_state_q <= RX_LC_WORD;
                        end else if (rx_word_ctrl_q == 4'hF &&
                            rx_word_data_q == FRAMING_SDP) begin
                            dpp_phase_q     <= (dpp_len_q == 16'd0) ?
                                               DPP_TAIL : DPP_PAYLOAD;
                            dpp_rem_q       <= dpp_len_q[10:0];
                            dpp_crc_state_q <= 32'hFFFF_FFFF;
                            dpp_crc_rx_q    <= 32'h0000_0000;
                            dpp_crc_count_q <= 3'd0;
                            dpp_tail_words_q <= 2'd0;
                            dpp_ok_q        <= 1'b1;
                            dpp_end_ok_q    <= 1'b1;
                            rx_state_q      <= RX_DPP_WORD;
                        end else if (rx_word_ctrl_q == 4'hF &&
                            rx_word_data_q == FRAMING_EDB) begin
                            // Nullified DPP (DPPABORT): report bad DPP and return to IDLE.
                            rx_dpp_done_q  <= 1'b1;
                            rx_dpp_ok_q    <= 1'b0;
                            dpp_expected_q <= 1'b0;
                            rx_state_q     <= RX_IDLE;
                        end
                    end
                end

                RX_DPP_WORD: begin
                    if (rx_word_valid_q) begin
                        rx_dpp_valid_q <= dpp_out_valid_d;
                        rx_dpp_data_q  <= dpp_out_data_d;
                        rx_dpp_hi_data_q  <= rx_word_hi_data_q;
                        rx_dpp_hi_valid_q <= dpp_out_valid_d && rx_pair_w;
                        rx_dpp_bytes_q <= dpp_out_bytes_d;
                        rx_dpp_last_q  <= dpp_out_last_d;
                        dpp_phase_q     <= dpp_phase_d;
                        dpp_rem_q       <= dpp_rem_d;
                        dpp_crc_state_q <= dpp_crc_state_d;
                        dpp_crc_rx_q    <= dpp_crc_rx_d;
                        dpp_crc_count_q <= dpp_crc_count_d;
                        dpp_tail_words_q <= dpp_tail_words_d;
                        dpp_ok_q        <= dpp_ok_d;
                        dpp_end_ok_q    <= dpp_end_ok_d;
                        if (dpp_done_d) begin
                            rx_dpp_done_q  <= 1'b1;
                            rx_dpp_ok_q    <= dpp_ok_d;
                            dpp_expected_q <= 1'b0;
                            rx_state_q     <= RX_IDLE;
                        end
                    end
                end

                default: rx_state_q <= RX_IDLE;
            endcase

            // ----------------------------------------------------------------
            // Unified Link Command handler (main RX stream OR fast source_lc).
            // ----------------------------------------------------------------
            if (rx_lc_word_valid && rx_lc_ok) begin
                link_activity_q <= 1'b1;
                if (rx_lc_lgood) begin
                    if (!adv_received_q) begin
                        adv_received_q <= 1'b1;
                        ack_seq_q <= (rx_lc_seq + 4'd1) & seq_mask_w;
                        // Advance tx_seq_q whenever the TX buffer is empty
                        // (including if this LGOOD_adv just retired all remaining
                        // buffered headers!).
                        if (tx_hp_count_after_drop == 3'd0) begin
                            tx_seq_q <= (rx_lc_seq + 4'd1) & seq_mask_w;
                        end
                    end else if (rx_lc_lgood_ack) begin
                        ack_seq_q <= (ack_seq_q + 4'd1) & seq_mask_w;
                    end else begin
                        recovery_req_q <= 1'b1;
                    end
                end else if (rx_lc_lcrd1) begin
                    if (rx_lc_info[1:0] == remote_lcrd_idx_q) begin
                        remote_lcrd_idx_q <= remote_lcrd_idx_q + 2'd1;
                    end else if (rx_lc_lcrd_wrap_ok) begin
                        remote_lcrd_idx_q <= 2'd1;
                    end else begin
                        recovery_req_q <= 1'b1;
                    end
                end else if (rx_lc_lcrd2) begin
                    if (rx_lc_info[1:0] == remote_lcrd2_idx_q) begin
                        remote_lcrd2_idx_q <= remote_lcrd2_idx_q + 2'd1;
                    end else if (rx_lc_lcrd2_wrap_ok) begin
                        remote_lcrd2_idx_q <= 2'd1;
                    end else begin
                        recovery_req_q <= 1'b1;
                    end
                end else if (rx_lc_lbad) begin
                    if ((tx_hp_count_q != 3'd0) &&
                        (tx_hp_count_q > tx_hp_unsent_q)) begin
                        lrty_pending_q <= 1'b1;
                        retransmit_pending_q <= 1'b1;
                    end else if (tx_hp_count_q != 3'd0) begin
                        recovery_req_q <= 1'b1;
                    end
                end else if (rx_lc_lrty) begin
                    lbad_wait_q <= 1'b0;
                end else if (rx_lc_lgo && u0 && !pm_block_q) begin
                    if ((rx_lc_lgo_kind == 2'd3) ||
                        (WITH_LPM && lpm_idle)) begin
                        lau_pending_q <= 1'b1;
                        pm_block_q    <= 1'b1;
                        lgo_kind_q    <= rx_lc_lgo_kind;
                    end else begin
                        lxu_pending_q <= 1'b1;
                    end
                end
            end

            // ----------------------------------------------------------------
            // TX header FIFO load flags and sequence number.
            // ----------------------------------------------------------------
            if (load_portcap) portcap_pending_q <= 1'b0;
            if (load_portcfg) portcfg_pending_q <= 1'b0;
            if (tx_hp_load) tx_seq_q <= (tx_seq_q + 4'd1) & seq_mask_w;

            // Retransmission request (the FIFO block resets its send pointer).
            // Wait until adv_received_q (or rx_lc_lgood_adv) AND TX_IDLE; if
            // tx_hp_count_after_drop == 0 (all headers retired), clear anyway.
            // Note: also clear immediately if rx_lc_lgood_adv retires ALL
            // buffered headers even while TX_LC0/LC1 is sending LGOOD/LCRD!
            if (retransmit_pending_q &&
                ((rx_lc_lgood_adv && (tx_hp_count_after_drop == 3'd0)) ||
                 ((adv_received_q || rx_lc_lgood_adv) && (tx_state_q == TX_IDLE)))) begin
                retransmit_pending_q <= 1'b0;
            end
            if (tx_fast_lbad_w) begin
                lbad_pending_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // TX FSM.
            // ----------------------------------------------------------------
            case (tx_state_q)
                TX_IDLE: begin
                    packet_active_q <= 1'b0;
                    if (u0) begin
                        if (lc_pending_any) begin
                            lc_info_q <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_hp_start) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q <= 1'b1;
                            tx_state_q <= TX_HP0;
                        end else if (lup_pending_q) begin
                            lup_pending_q <= 1'b0;
                            lc_info_q     <= LCMD_LUP;
                            tx_state_q    <= TX_LC0;
                        end
                    end
                end

                TX_LC0: begin
                    if (tx_pipe_ready) tx_state_q <= TX_LC1;
                end

                TX_LC1: begin
                    if (tx_pipe_ready) begin
                        if ((lc_info_q == LCMD_LAU) && (lgo_kind_q != 2'd0)) begin
                            case (lgo_kind_q)
                                2'd1: lgo_u1_q <= 1'b1;
                                2'd2: lgo_u2_q <= 1'b1;
                                2'd3: lgo_u3_q <= 1'b1;
                                default: ;
                            endcase
                            lgo_kind_q <= 2'd0;
                            tx_state_q <= TX_IDLE;
                        end else if (tx_chain_any_w && lc_pending_any) begin
                            lc_info_q <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_chain_any_w && tx_hp_start) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q  <= 1'b1;
                            tx_state_q       <= TX_HP0;
                        end else begin
                            tx_state_q <= TX_IDLE;
                        end
                    end
                end

                TX_HP0: begin
                    if (tx_pipe_ready) tx_state_q <= TX_HP1;
                end

                TX_HP1: begin
                    if (tx_pipe_ready) begin
                        tx_crc16_state_q <= crc16_word(tx_crc16_state_q, tx_hp_cur_dw0);
                        tx_state_q <= TX_HP2;
                    end
                end

                TX_HP2: begin
                    if (tx_pipe_ready) begin
                        tx_crc16_state_q <= crc16_word(tx_crc16_state_q, tx_hp_cur_dw1);
                        tx_state_q <= TX_HP3;
                    end
                end

                TX_HP3: begin
                    if (tx_pipe_ready) begin
                        tx_crc16_state_q <= crc16_word(tx_crc16_state_q, tx_hp_cur_dw2);
                        tx_state_q <= TX_HP4;
                    end
                end

                TX_HP4: begin
                    if (tx_pipe_ready) begin
                        if (tx_hp_cur_dpp) begin
                            tx_crc32_state_q <= 32'hFFFF_FFFF;
                            tx_state_q <= TX_DPP_SOF;
                        end else if (tx_hp_cur_null) begin
                            // SSP retransmitted DPH: emit 4-byte DPPABORT (EDB).
                            tx_state_q <= TX_DPP_ABORT;
                        end else if (tx_chain_lc_w && lc_pending_any) begin
                            packet_active_q <= 1'b0;
                            lc_info_q       <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_chain_lc_w && adv_received_q &&
                                     (tx_hp_unsent_q > 3'd1) &&
                                     !gen2_active &&
                                     (remote_credits_q > 3'd1)) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q  <= 1'b1;
                            tx_state_q       <= TX_HP0;
                        end else begin
                            packet_active_q <= 1'b0;
                            tx_state_q <= TX_IDLE;
                        end
                    end
                end

                TX_DPP_SOF: begin
                    if (tx_pipe_ready) tx_state_q <= TX_DPP_DATA;
                end

                TX_DPP_DATA: begin
                    if (dpp_in_valid_q && tx_pipe_ready) begin
                        tx_crc32_state_q <= dpp_crc_state_next;
                        if (dpp_in_last_q) begin
                            dpp_tail1_q <= dpp_tail1;
                            dpp_tail2_q <= dpp_tail2;
                            dpp_ctrl1_q <= dpp_ctrl1;
                            dpp_ctrl2_q <= dpp_ctrl2;
                            dpp_b_q     <= dpp_in_bytes_q;
                            // All payload words are now consumed; release the
                            // protocol DPP source early so the next DPH can be
                            // queued while CRC32/END finish transmitting.
                            tx_dpp_done_q <= 1'b1;
                            tx_state_q  <= TX_DPP_TAIL1;
                        end
                    end
                end

                TX_DPP_TAIL1: begin
                    if (tx_pipe_ready) begin
                        if (dpp_b_q == 3'd0) begin
                            if (tx_chain_any_w && lc_pending_any) begin
                                packet_active_q <= 1'b0;
                                lc_info_q       <= lc_info_sel;
                                if (lrty_pending_q) lrty_pending_q <= 1'b0;
                                else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                                else if (lau_pending_q) lau_pending_q <= 1'b0;
                                else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                                else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                                tx_state_q <= TX_LC0;
                            end else if (tx_chain_any_w && tx_hp_start) begin
                                tx_crc16_state_q <= 16'hFFFF;
                                packet_active_q  <= 1'b1;
                                tx_state_q       <= TX_HP0;
                            end else begin
                                packet_active_q <= 1'b0;
                                tx_state_q <= TX_IDLE;
                            end
                        end else begin
                            tx_state_q <= TX_DPP_TAIL2;
                        end
                    end
                end

                TX_DPP_TAIL2: begin
                    if (tx_pipe_ready) begin
                        if (tx_chain_any_w && lc_pending_any) begin
                            packet_active_q <= 1'b0;
                            lc_info_q       <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_chain_any_w && tx_hp_start) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q  <= 1'b1;
                            tx_state_q       <= TX_HP0;
                        end else begin
                            packet_active_q <= 1'b0;
                            tx_state_q <= TX_IDLE;
                        end
                    end
                end

                TX_DPP_ABORT: begin
                    if (tx_pipe_ready) begin
                        if (tx_chain_any_w && lc_pending_any) begin
                            packet_active_q <= 1'b0;
                            lc_info_q       <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_chain_any_w && tx_hp_start) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q  <= 1'b1;
                            tx_state_q       <= TX_HP0;
                        end else begin
                            packet_active_q <= 1'b0;
                            tx_state_q <= TX_IDLE;
                        end
                    end
                end

                default: tx_state_q <= TX_IDLE;
            endcase

            if (!u0) begin
                // Keep RX/TX FSMs idle while outside U0 (e.g., during Recovery).
                // Release the payload exactly once, even behind an unsent TP.
                if (tx_payload_owned_q) begin
                    tx_dpp_done_q <= 1'b1;
                end
                // Also abort any in-flight RX DPP so usb3_dpp_fifo receives a
                // bad-DPP completion marker instead of stalling usb3_device_core.
                if (dpp_expected_q) begin
                    rx_dpp_done_q <= 1'b1;
                    rx_dpp_ok_q   <= 1'b0;
                end
                rx_state_q        <= RX_IDLE;
                rx_lc_return_q    <= 1'b0;
                dpp_expected_q    <= 1'b0;
                tx_state_q        <= TX_IDLE;
                packet_active_q   <= 1'b0;
            end

            // ----------------------------------------------------------------
            // PHY TX mux.
            // ----------------------------------------------------------------
        end
    end

    // Four-entry TX header buffer FIFO storage and pointers.
    always_ff @(posedge clk) begin
        if (rst_l) begin
            tx_hp_wr_ptr_q   <= 2'd0;
            tx_hp_rd_ptr_q   <= 2'd0;
            tx_hp_send_ptr_q <= 2'd0;
            tx_hp_count_q    <= 3'd0;
            tx_hp_unsent_q   <= 3'd0;
        end else if (tx_hp_retransmit) begin
            tx_hp_rd_ptr_q   <= tx_hp_rd_after_drop;
            tx_hp_send_ptr_q <= tx_hp_rd_after_drop;
            tx_hp_count_q    <= tx_hp_count_after_drop;
            tx_hp_unsent_q   <= tx_hp_count_after_drop;
        end else begin
            if (tx_hp_load) begin
                tx_hp_dw0_mem[tx_hp_wr_ptr_q] <= tx_hp_load_dw0;
                tx_hp_dw1_mem[tx_hp_wr_ptr_q] <= tx_hp_load_dw1;
                tx_hp_dw2_mem[tx_hp_wr_ptr_q] <= tx_hp_load_dw2;
                tx_hp_dpp_mem[tx_hp_wr_ptr_q] <= tx_hp_load_dpp;
                tx_hp_t2_mem[tx_hp_wr_ptr_q]  <= tx_hp_load_t2;
                tx_hp_seq_mem[tx_hp_wr_ptr_q] <= tx_seq_q;
                tx_hp_sent_mem[tx_hp_wr_ptr_q] <= 1'b0;
                tx_hp_wr_ptr_q <= tx_hp_wr_ptr_q + 2'd1;
            end
            if (tx_hp_send_done) begin
                tx_hp_sent_mem[tx_hp_send_ptr_q] <= 1'b1;
                tx_hp_send_ptr_q <= tx_hp_send_ptr_q + 2'd1;
            end
            // If U0 drops while an unsent DPH+DPP sits in the TX header buffer,
            // its DPP is aborted. Replay as DL=1 + DPPABORT after Recovery.
            if (!u0) begin
                for (int k = 0; k < 4; k++) begin
                    if (tx_hp_dpp_mem[k]) tx_hp_sent_mem[k] <= 1'b1;
                end
            end
            if (rx_lc_lgood_adv_drop) begin
                tx_hp_rd_ptr_q <= tx_hp_rd_after_drop;
                tx_hp_count_q  <= tx_hp_count_after_drop + (tx_hp_load ? 3'd1 : 3'd0);
                // Keep send_ptr/unsent consistent when retiring headers without
                // simultaneous tx_hp_retransmit (e.g. TX_LC0/LC1 still active).
                if (tx_hp_count_after_drop == 3'd0) begin
                    tx_hp_send_ptr_q <= tx_hp_rd_after_drop;
                    tx_hp_unsent_q   <= tx_hp_load ? 3'd1 : 3'd0;
                end else if (tx_hp_unsent_q > tx_hp_count_after_drop) begin
                    tx_hp_send_ptr_q <= tx_hp_rd_after_drop;
                    tx_hp_unsent_q   <= tx_hp_count_after_drop + (tx_hp_load ? 3'd1 : 3'd0);
                end else begin
                    case ({tx_hp_load, tx_hp_send_done})
                        2'b10: tx_hp_unsent_q <= tx_hp_unsent_q + 3'd1;
                        2'b01: tx_hp_unsent_q <= tx_hp_unsent_q - 3'd1;
                        default: ;
                    endcase
                end
            end else begin
                if (rx_lc_lgood_ack) begin
                    tx_hp_rd_ptr_q <= tx_hp_rd_ptr_q + 2'd1;
                end
                case ({tx_hp_load, rx_lc_lgood_ack})
                    2'b10: tx_hp_count_q <= tx_hp_count_q + 3'd1;
                    2'b01: tx_hp_count_q <= tx_hp_count_q - 3'd1;
                    default: ;
                endcase
                case ({tx_hp_load, tx_hp_send_done})
                    2'b10: tx_hp_unsent_q <= tx_hp_unsent_q + 3'd1;
                    2'b01: tx_hp_unsent_q <= tx_hp_unsent_q - 3'd1;
                    default: ;
                endcase
            end
        end
    end

    // Remote Rx Header Buffer credits (Type 1 + SSP Type 2) and LBAD credit rollback.
    wire [3:0] remote_credit_calc =
        {1'b0, remote_credits_q} +
        ((rx_lc_lcrd_valid || rx_lc_lcrd_wrap_ok) ? 4'd1 : 4'd0) +
        (rx_lc_lbad_valid ? {1'b0, lbad_t1_q} : 4'd0) -
        (tx_hp_send_done_t1 ? 4'd1 : 4'd0);

    wire [3:0] remote_credit2_calc =
        {1'b0, remote_credits2_q} +
        ((rx_lc_lcrd2_valid || rx_lc_lcrd2_wrap_ok) ? 4'd1 : 4'd0) +
        (rx_lc_lbad_valid ? {1'b0, lbad_t2_q} : 4'd0) -
        (tx_hp_send_done_t2 ? 4'd1 : 4'd0);

    always_ff @(posedge clk) begin
        if (rst_l) begin
            remote_credits_q      <= 3'd0;
            remote_credits_max_q  <= 3'd0;
            remote_adv_seen_q     <= 1'b0;
            lbad_t1_q             <= 3'd0;
            remote_credits2_q     <= 3'd0;
            remote_credits2_max_q <= 3'd0;
            remote_adv2_seen_q    <= 1'b0;
            lbad_t2_q             <= 3'd0;
        end else if (u0_rise) begin
            remote_credits_q      <= 3'd0;
            remote_credits_max_q  <= 3'd0;
            remote_adv_seen_q     <= 1'b0;
            lbad_t1_q             <= 3'd0;
            remote_credits2_q     <= 3'd0;
            remote_credits2_max_q <= 3'd0;
            remote_adv2_seen_q    <= 1'b0;
            lbad_t2_q             <= 3'd0;
        end else begin
            // Type 1 credits.
            if (remote_credit_calc[3])
                remote_credits_q <= 3'd0;
            else if (remote_credit_calc > 4'd4)
                remote_credits_q <= 3'd4;
            else
                remote_credits_q <= remote_credit_calc[2:0];

            if (!remote_adv_seen_q) begin
                if (rx_lc_lcrd_valid) begin
                    if (remote_credits_max_q < 3'd4)
                        remote_credits_max_q <= remote_credits_max_q + 3'd1;
                    // Do NOT miss tx_hp_send_done_t1 if it coincides with LCRD,
                    // and once all 4 credits (A..D) arrive, advertisement is complete.
                    if (tx_hp_send_done_t1 || (remote_credits_max_q == 3'd3))
                        remote_adv_seen_q <= 1'b1;
                end else if (tx_hp_send_done_t1) begin
                    remote_adv_seen_q <= 1'b1;
                end
            end else if (!remote_credit_calc[3] &&
                         (remote_credit_calc[2:0] > remote_credits_max_q) &&
                         (remote_credit_calc <= 4'd4)) begin
                remote_credits_max_q <= remote_credit_calc[2:0];
            end

            if (rx_lc_lbad_valid || rx_lc_lgood_adv) begin
                lbad_t1_q <= 3'd0;
            end else begin
                case ({tx_hp_send_done_t1, rx_lc_lgood_ack_t1})
                    2'b10: if (lbad_t1_q < 3'd4) lbad_t1_q <= lbad_t1_q + 3'd1;
                    2'b01: if (lbad_t1_q != 3'd0) lbad_t1_q <= lbad_t1_q - 3'd1;
                    default: ;
                endcase
            end

            // Type 2 credits (SSP).
            if (remote_credit2_calc[3])
                remote_credits2_q <= 3'd0;
            else if (remote_credit2_calc > 4'd4)
                remote_credits2_q <= 3'd4;
            else
                remote_credits2_q <= remote_credit2_calc[2:0];

            if (!remote_adv2_seen_q) begin
                if (rx_lc_lcrd2_valid) begin
                    if (remote_credits2_max_q < 3'd4)
                        remote_credits2_max_q <= remote_credits2_max_q + 3'd1;
                    if (tx_hp_send_done_t2 || (remote_credits2_max_q == 3'd3))
                        remote_adv2_seen_q <= 1'b1;
                end else if (tx_hp_send_done_t2) begin
                    remote_adv2_seen_q <= 1'b1;
                end
            end else if (!remote_credit2_calc[3] &&
                         (remote_credit2_calc[2:0] > remote_credits2_max_q) &&
                         (remote_credit2_calc <= 4'd4)) begin
                remote_credits2_max_q <= remote_credit2_calc[2:0];
            end

            if (rx_lc_lbad_valid || rx_lc_lgood_adv) begin
                lbad_t2_q <= 3'd0;
            end else begin
                case ({tx_hp_send_done_t2, rx_lc_lgood_ack_t2})
                    2'b10: if (lbad_t2_q < 3'd4) lbad_t2_q <= lbad_t2_q + 3'd1;
                    2'b01: if (lbad_t2_q != 3'd0) lbad_t2_q <= lbad_t2_q - 3'd1;
                    default: ;
                endcase
            end
        end
    end

    // Eight-entry Rx Header Buffer FIFO storage and pointers.
    always_ff @(posedge clk) begin
        if (rst_l) begin
            rx_hp_wr_ptr_q <= 3'd0;
            rx_hp_rd_ptr_q <= 3'd0;
            rx_hp_count_q  <= 4'd0;
            rx_hp_t1_cnt_q <= 3'd0;
            rx_hp_t2_cnt_q <= 3'd0;
        end else begin
            if (rx_hdr_accept) begin
                rx_hp_dw0_mem[rx_hp_wr_ptr_q] <= hdr_dw0_q;
                rx_hp_dw1_mem[rx_hp_wr_ptr_q] <= hdr_dw1_q;
                rx_hp_dw2_mem[rx_hp_wr_ptr_q] <= hdr_dw2_q;
                rx_hp_t2_mem[rx_hp_wr_ptr_q]  <= rx_hdr_is_t2;
                rx_hp_wr_ptr_q <= rx_hp_wr_ptr_q + 3'd1;
            end
            if (rx_hp_pop_any) begin
                rx_hp_rd_ptr_q <= rx_hp_rd_ptr_q + 3'd1;
            end
            case ({rx_hdr_accept, rx_hp_pop_any})
                2'b10: rx_hp_count_q <= rx_hp_count_q + 4'd1;
                2'b01: rx_hp_count_q <= rx_hp_count_q - 4'd1;
                default: ;
            endcase
            case ({(rx_hdr_accept && !rx_hdr_is_t2), (rx_hp_pop_any && !rx_hp_head_t2)})
                2'b10: rx_hp_t1_cnt_q <= rx_hp_t1_cnt_q + 3'd1;
                2'b01: rx_hp_t1_cnt_q <= rx_hp_t1_cnt_q - 3'd1;
                default: ;
            endcase
            case ({(rx_hdr_accept && rx_hdr_is_t2), (rx_hp_pop_any && rx_hp_head_t2)})
                2'b10: rx_hp_t2_cnt_q <= rx_hp_t2_cnt_q + 3'd1;
                2'b01: rx_hp_t2_cnt_q <= rx_hp_t2_cnt_q - 3'd1;
                default: ;
            endcase
        end
    end

    // -------------------------------------------------------------------------
    // PHY TX output mux (combinational).
    // -------------------------------------------------------------------------
    always_comb begin
        tx_mux_valid = 1'b0;
        tx_mux_data  = 32'h0000_0000;
        tx_mux_ctrl  = 4'b0000;
        tx_mux_first = 1'b0;
        tx_mux_last  = 1'b0;

        case (tx_state_q)
            TX_LC0: begin
                tx_mux_valid = 1'b1;
                tx_mux_first = 1'b1;
                tx_mux_data  = FRAMING_SLC;
                tx_mux_ctrl  = 4'hF;
            end
            TX_LC1: begin
                tx_mux_valid = 1'b1;
                tx_mux_last  = 1'b1;
                tx_mux_data  = lc_word;
                tx_mux_ctrl  = 4'h0;
            end
            TX_HP0: begin
                tx_mux_valid = 1'b1;
                tx_mux_first = 1'b1;
                tx_mux_data  = FRAMING_SHP;
                tx_mux_ctrl  = 4'hF;
            end
            TX_HP1: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = tx_hp_cur_dw0;
                tx_mux_ctrl  = 4'h0;
            end
            TX_HP2: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = tx_hp_cur_dw1;
                tx_mux_ctrl  = 4'h0;
            end
            TX_HP3: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = tx_hp_cur_dw2;
                tx_mux_ctrl  = 4'h0;
            end
            TX_HP4: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = hp_tail_word;
                tx_mux_ctrl  = 4'h0;
                tx_mux_last  = ~tx_hp_cur_dpp & ~tx_hp_cur_null;
            end
            TX_DPP_SOF: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = FRAMING_SDP;
                tx_mux_ctrl  = 4'hF;
            end
            TX_DPP_DATA: begin
                tx_mux_valid = dpp_in_valid_q;
                tx_mux_data  = dpp_word;
                tx_mux_ctrl  = 4'h0;
            end
            TX_DPP_TAIL1: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = dpp_tail1_q;
                tx_mux_ctrl  = dpp_ctrl1_q;
                tx_mux_last  = (dpp_b_q == 3'd0);
            end
            TX_DPP_TAIL2: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = dpp_tail2_q;
                tx_mux_ctrl  = dpp_ctrl2_q;
                tx_mux_last  = 1'b1;
            end
            TX_DPP_ABORT: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = FRAMING_EDB;
                tx_mux_ctrl  = 4'hF;
                tx_mux_last  = 1'b1;
            end
            default: ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst_l || !u0) begin
            tx_out_valid_q <= 1'b0;
            tx_out_data_q  <= 32'h0000_0000;
            tx_out_hi_valid_q <= 1'b0;
            tx_out_hi_data_q <= '0;
            tx_out_quad_valid_q <= 1'b0;
            tx_out_quad_data_q <= '0;
            tx_out_ctrl_q  <= 4'b0000;
            tx_out_first_q <= 1'b0;
            tx_out_last_q  <= 1'b0;
        end else if (tx_pipe_ready) begin
            tx_out_valid_q <= tx_mux_valid;
            tx_out_data_q  <= tx_mux_data;
            tx_out_hi_valid_q <= (tx_state_q == TX_DPP_DATA) && dpp_in_valid_q && dpp_in_hi_valid_q;
            tx_out_hi_data_q <= dpp_in_hi_data_q;
            tx_out_quad_valid_q <= (tx_state_q == TX_DPP_DATA) && dpp_in_valid_q && dpp_in_quad_valid_q;
            tx_out_quad_data_q <= dpp_in_quad_data_q;
            tx_out_ctrl_q  <= tx_mux_ctrl;
            tx_out_first_q <= tx_mux_first;
            tx_out_last_q  <= tx_mux_last;
        end
    end

    always_ff @(posedge clk) begin
        if (rst_l || !u0) begin
            dpp_in_valid_q <= 1'b0;
            dpp_in_data_q  <= 32'h0000_0000;
            dpp_in_hi_valid_q <= 1'b0;
            dpp_in_quad_valid_q <= 1'b0;
            dpp_in_quad_data_q <= '0;
            dpp_in_hi_data_q <= '0;
            dpp_in_bytes_q <= 3'd0;
            dpp_in_last_q  <= 1'b0;
        end else if (dpp_in_load) begin
            dpp_in_valid_q <= 1'b1;
            dpp_in_data_q  <= tx_dpp_data;
            dpp_in_hi_valid_q <= gen2_active && tx_dpp_hi_valid && (tx_dpp_bytes == 3'd4);
            dpp_in_quad_valid_q <= gen2_active && tx_dpp_hi_valid && tx_dpp_quad_valid && (tx_dpp_bytes == 3'd4);
            dpp_in_quad_data_q <= tx_dpp_quad_data;
            dpp_in_hi_data_q <= tx_dpp_hi_data;
            dpp_in_bytes_q <= tx_dpp_bytes;
            dpp_in_last_q  <= tx_dpp_last;
        end else if (dpp_in_consume) begin
            dpp_in_valid_q <= 1'b0;
        end
    end

    // U0 keep-alive: LUP after 10 us with no Link Command/Header Packet
    // activity (7.5.6.1). At 125 MHz this is 1250 cycles.
    always_ff @(posedge clk) begin
        if (rst_l) begin
            lup_timer_q <= 11'd0;
        end else if (!u0 || (tx_state_q != TX_IDLE) || tx_out_valid_q ||
                     lup_pending_q) begin
            lup_timer_q <= 11'd0;
        end else if (lup_timer_q == 11'd1249) begin
            lup_timer_q <= 11'd0;
        end else begin
            lup_timer_q <= lup_timer_q + 11'd1;
        end
    end

    // PENDING_HP_TIMER: 10 us in SS (1250 cycles); extended by +272 cycles in
    // SSP (1522 cycles) to cover Gen 2 store-and-forward 1024B DPP buffering.
    // In SSP with back-to-back 1024B Bulk IN bursts (store-and-forward 272 cyc
    // each + host RX/LGOOD turnaround), allow 2500 cycles (20 us) before forcing
    // local Recovery so queued Bulk IN bursts never trigger a false timeout!
    wire [11:0] hp_pending_limit_w = gen2_active ? 12'd2499 : 12'd1249;
    always_ff @(posedge clk) begin
        if (rst_l) begin
            hp_pending_timer_q <= 12'd0;
            hp_pending_done_q  <= 1'b0;
        end else if (!hp_pending_wait || u0_rise) begin
            hp_pending_timer_q <= 12'd0;
            hp_pending_done_q  <= 1'b0;
        end else if (hp_pending_timer_q >= hp_pending_limit_w) begin
            hp_pending_timer_q <= 12'd0;
            hp_pending_done_q  <= 1'b1;
        end else begin
            hp_pending_timer_q <= hp_pending_timer_q + 12'd1;
        end
    end

    // CREDIT_HP_TIMER (5 ms): Remote Rx Header Buffer credits missing.
    always_ff @(posedge clk) begin
        if (rst_l) begin
            credit_timer_q <= 20'd0;
            credit_done_q  <= 1'b0;
        end else if (!credit_wait || u0_rise) begin
            credit_timer_q <= 20'd0;
            credit_done_q  <= 1'b0;
        end else if (credit_timer_q == 20'd624999) begin
            credit_timer_q <= 20'd0;
            credit_done_q  <= 1'b1;
        end else begin
            credit_timer_q <= credit_timer_q + 20'd1;
        end
    end

    assign recovery_req = recovery_req_q | hp_pending_done_q | credit_done_q;
    assign tx_dpp_done  = tx_dpp_done_q;
    assign lgo_u1       = lgo_u1_q;
    assign lgo_u2       = lgo_u2_q;
    assign lgo_u3       = lgo_u3_q;
    assign lpma         = rx_lc_word_valid & rx_lc_lpma & pm_block_q;
    // Register tx_pending to break the protocol -> link -> LTSSM critical path.
    logic tx_pending_q;
    always_ff @(posedge clk) begin
        if (rst_l)
            tx_pending_q <= 1'b0;
        else
            tx_pending_q <= tx_hp_valid | (tx_hp_count_q != 3'd0) |
                            portcap_pending_q | portcfg_pending_q |
                            lbad_pending_q | lrty_pending_q;
    end
    assign tx_pending   = tx_pending_q;
    assign u2_timeout   = u2_timeout_q;

    assign phy_tx_valid = tx_out_valid_q;
    assign phy_tx_data  = tx_out_data_q;
    assign phy_tx_hi_valid = tx_out_hi_valid_q;
    assign phy_tx_hi_data  = tx_out_hi_data_q;
    assign phy_tx_quad_valid = tx_out_quad_valid_q;
    assign phy_tx_quad_data = tx_out_quad_data_q;
    assign phy_tx_ctrl  = tx_out_ctrl_q;
    assign phy_tx_first = tx_out_first_q;
    assign phy_tx_last  = tx_out_last_q;

    // Protocol-facing outputs.
    assign rx_hp_valid = rx_hp_pulse_q;
    assign rx_hp_dw0   = rx_hp_head_dw0;
    assign rx_hp_dw1   = rx_hp_head_dw1;
    assign rx_hp_dw2   = rx_hp_head_dw2;
    assign rx_dpp_valid = rx_dpp_valid_q;
    assign rx_dpp_data  = rx_dpp_data_q;
    assign rx_dpp_hi_valid = rx_dpp_hi_valid_q;
    assign rx_dpp_hi_data  = rx_dpp_hi_data_q;
    assign rx_dpp_bytes = rx_dpp_bytes_q;
    assign rx_dpp_last  = rx_dpp_last_q;
    assign rx_dpp_done  = rx_dpp_done_q;
    assign rx_dpp_ok    = rx_dpp_ok_q;

endmodule

`default_nettype wire
