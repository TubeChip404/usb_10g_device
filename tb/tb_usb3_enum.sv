//==============================================================================
// Testbench  : tb_usb3_enum
// Description: Link-level device-core test. A small host model sends U0
//              advertisements, LMPs, GET_DESCRIPTOR(Device/Configuration/
//              String), SET_CONFIGURATION, 64/1024-byte Bulk OUT/IN transfers
//              with ERDY/NRDY, a corrupted END-framing retry/retransmit,
//              LBAD/LRTY retransmission, bad LGOOD/LCRD and Pending-Header
//              timeout recovery requests, four queued host TPs exercising the
//              four RX header buffers, four outstanding device TPs exercising
//              the four TX header buffers plus multi-header LBAD/LRTY retry,
//              two back-to-back Bulk OUT DPH/DPPs exercising the RX DPP FIFO
//              and Bulk OUT MaxBurst=8 slot flow, Bulk IN 8-slot bursts/EOB,
//              vendor IN/OUT multi-packet control transfers, EP1/EP2 endpoint
//              halt STALL/resume, LGO_U1(LXU)/LGO_U3(LAU) link power
//              management, Recovery re-advertisement with preserved endpoint
//              state, and the U0 LUP keepalive.
//==============================================================================
`timescale 1ns / 1ps

module tb_usb3_enum #(parameter bit WIDE_BULK = 1'b0);
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    logic clk = 1'b0;
    always #4 clk = ~clk;

    logic rst = 1'b1;
    logic link_reset = 1'b1;
    logic u0 = 1'b0;

    logic        phy_rx_valid;
    logic [31:0] phy_rx_data;
    logic [3:0]  phy_rx_ctrl;
    wire         phy_tx_valid;
    wire  [31:0] phy_tx_data;
    wire  [3:0]  phy_tx_ctrl;
    wire         phy_tx_first, phy_tx_last;

    localparam int B = WIDE_BULK ? 8 : 4;
    wire         bulk_out_valid;
    wire [8*B-1:0] bulk_out_data;
    wire [B-1:0] bulk_out_keep;
    wire         bulk_out_last;
    wire         bulk_out_ready;
    wire         bulk_out_ready_fifo;
    logic        bo_stall = 1'b0;
    wire         bulk_in_valid;
    wire [8*B-1:0] bulk_in_data;
    wire [B-1:0] bulk_in_keep;
    wire         bulk_in_last;
    wire         bulk_in_ready;
    logic        bulk_in_flush = 1'b0;
    wire         usb_configured_w;
    wire         recovery_req_w;
    wire         remote_wakeup_req_w;
    wire         ep0_req_setup_w, ep0_req_valid_w;
    wire [7:0]   ep0_req_type_w, ep0_req_request_w;
    wire [15:0]  ep0_req_value_w, ep0_req_index_w, ep0_req_length_w;
    wire         ep0_req_stall_w;
    wire         ep0_req_in_valid_w, ep0_req_in_ready_w, ep0_req_in_last_w;
    wire [31:0]  ep0_req_in_data_w;
    wire [3:0]   ep0_req_in_be_w;
    wire         ep0_req_out_valid_w, ep0_req_out_last_w;
    wire [31:0]  ep0_req_out_data_w;
    wire [3:0]   ep0_req_out_be_w;
    wire         ep0_req_done_w;
    wire         lpma_w;
    wire         tx_pending_w;
    wire [7:0]   u2_timeout_w;

    integer errors = 0;
    integer pi;
    integer recovery_count;
    integer bo_erdy0;
    integer req_out_count;
    logic [31:0] req_out_last_data;
    logic [3:0]  req_out_last_be;
    integer req_setup_count;
    logic [7:0]  req_setup_type;
    logic [7:0]  req_setup_request;
    logic [15:0] req_setup_length;
    logic [2:0] host_ls;
    logic [31:0] payload64_words [0:15];
    logic [31:0] payload1024_words [0:255];
    integer k;

    wire high_word;
    always @(posedge clk) if (phy_tx_valid && high_word)
        $fatal(1,"Gen 1 emitted a Gen 2 payload pair");
    usb3_device_core #(.WIDE_BULK(WIDE_BULK)) u_dut (
        .clk            (clk),
        .rst            (rst),
        .link_reset     (link_reset),
        .u0             (u0),
        .gen2_active    (1'b0),
        .phy_rx_valid   (phy_rx_valid),
        .phy_rx_data    (phy_rx_data),
        .phy_rx_ctrl    (phy_rx_ctrl),
        .phy_lc_valid   (1'b0),
        .phy_lc_ready   (),
        .phy_lc_data    (32'd0),
        .phy_tx_valid   (phy_tx_valid),
        .phy_tx_ready   (1'b1),
        .phy_tx_data    (phy_tx_data),
        .phy_tx_ctrl    (phy_tx_ctrl),
        .phy_tx_first   (phy_tx_first),
        .phy_tx_last    (phy_tx_last),
        .phy_tx_hi_valid(high_word), .phy_tx_hi_data(),
        .phy_rx_hi_valid(1'b0), .phy_rx_hi_data(32'd0),
        .bulk_out_valid (bulk_out_valid),
        .bulk_out_ready (bulk_out_ready),
        .bulk_out_data  (bulk_out_data),
        .bulk_out_keep  (bulk_out_keep),
        .bulk_out_last  (bulk_out_last),
        .bulk_in_valid  (bulk_in_valid),
        .bulk_in_ready  (bulk_in_ready),
        .bulk_in_data   (bulk_in_data),
        .bulk_in_keep   (bulk_in_keep),
        .bulk_in_last   (bulk_in_last),
        .bulk_in_flush  (bulk_in_flush),
        .ep0_req_setup  (ep0_req_setup_w),
        .ep0_req_valid  (ep0_req_valid_w),
        .ep0_req_type   (ep0_req_type_w),
        .ep0_req_request(ep0_req_request_w),
        .ep0_req_value  (ep0_req_value_w),
        .ep0_req_index  (ep0_req_index_w),
        .ep0_req_length (ep0_req_length_w),
        .ep0_req_stall  (ep0_req_stall_w),
        .ep0_req_in_valid(ep0_req_in_valid_w),
        .ep0_req_in_ready(ep0_req_in_ready_w),
        .ep0_req_in_data(ep0_req_in_data_w),
        .ep0_req_in_be  (ep0_req_in_be_w),
        .ep0_req_in_last(ep0_req_in_last_w),
        .ep0_req_out_valid(ep0_req_out_valid_w),
        .ep0_req_out_data(ep0_req_out_data_w),
        .ep0_req_out_be (ep0_req_out_be_w),
        .ep0_req_out_last(ep0_req_out_last_w),
        .ep0_req_done   (ep0_req_done_w),
        .lpma           (lpma_w),
        .tx_pending     (tx_pending_w),
        .u2_timeout     (u2_timeout_w),
        .link_activity  (),
        .recovery_req   (recovery_req_w),
        .usb_configured (usb_configured_w),
        .remote_wakeup_req(remote_wakeup_req_w)
    );

    usb3_ep0_handler u_ep0_handler (
        .clk          (clk),
        .rst          (rst),
        .req_setup    (ep0_req_setup_w),
        .req_valid    (ep0_req_valid_w),
        .req_type     (ep0_req_type_w),
        .req_request  (ep0_req_request_w),
        .req_value    (ep0_req_value_w),
        .req_index    (ep0_req_index_w),
        .req_length   (ep0_req_length_w),
        .req_stall    (ep0_req_stall_w),
        .req_done     (ep0_req_done_w),
        .req_in_ready (ep0_req_in_ready_w),
        .req_in_valid (ep0_req_in_valid_w),
        .req_in_data  (ep0_req_in_data_w),
        .req_in_be    (ep0_req_in_be_w),
        .req_in_last  (ep0_req_in_last_w),
        .req_out_valid(ep0_req_out_valid_w),
        .req_out_data (ep0_req_out_data_w),
        .req_out_be   (ep0_req_out_be_w),
        .req_out_last (ep0_req_out_last_w),
        .cdc_dtr      (),
        .cdc_rts      ()
    );

    always_ff @(posedge clk) begin
        if (rst) begin
            req_out_count <= 0;
            req_out_last_data <= 32'd0;
            req_out_last_be <= 4'd0;
            req_setup_count <= 0;
            req_setup_type <= 8'd0;
            req_setup_request <= 8'd0;
            req_setup_length <= 16'd0;
        end else if (ep0_req_out_valid_w) begin
            req_out_count <= req_out_count + 1;
            req_out_last_data <= ep0_req_out_data_w;
            req_out_last_be <= ep0_req_out_be_w;
        end
        if (!rst && ep0_req_setup_w) begin
            req_setup_count <= req_setup_count + 1;
            req_setup_type <= ep0_req_type_w;
            req_setup_request <= ep0_req_request_w;
            req_setup_length <= ep0_req_length_w;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            recovery_count <= 0;
        end else if (recovery_req_w) begin
            recovery_count <= recovery_count + 1;
        end
    end

    usb3_bulk_loopback #(
        .DATA_WIDTH (8*B),
        .KEEP_WIDTH (B),
        .FIFO_DEPTH (16384/B)
    ) u_loopback (
        .clk           (clk),
        .rst           (rst),
        .s_axis_tvalid (bulk_out_valid & ~bo_stall),
        .s_axis_tready (bulk_out_ready_fifo),
        .s_axis_tdata  (bulk_out_data),
        .s_axis_tkeep  (bulk_out_keep),
        .s_axis_tlast  (bulk_out_last),
        .m_axis_tvalid (bulk_in_valid),
        .m_axis_tready (bulk_in_ready),
        .m_axis_tdata  (bulk_in_data),
        .m_axis_tkeep  (bulk_in_keep),
        .m_axis_tlast  (bulk_in_last)
    );

    assign bulk_out_ready = bulk_out_ready_fifo & ~bo_stall;

    task automatic host_word(input logic [31:0] d, input logic [3:0] c);
        begin
            phy_rx_valid = 1'b1;
            phy_rx_data  = d;
            phy_rx_ctrl  = c;
            @(posedge clk);
            @(negedge clk);
            phy_rx_valid = 1'b0;
        end
    endtask

    task automatic send_lc(input logic [10:0] info);
        logic [4:0] c;
        begin
            c = crc5_11(info);
            host_word(FRAMING_SLC, 4'hF);
            host_word({c, info, c, info}, 4'h0);
        end
    endtask

    task automatic send_header(
        input logic [31:0] dw0,
        input logic [31:0] dw1,
        input logic [31:0] dw2,
        input logic [2:0]  seq
    );
        logic [15:0] s;
        logic [15:0] crc16;
        logic [10:0] lcw_info;
        logic [15:0] lcw;
        logic [31:0] tail;
        begin
            s = crc16_word(16'hFFFF, dw0);
            s = crc16_word(s, dw1);
            s = crc16_word(s, dw2);
            crc16 = crc16_value(s);
            lcw_info = {2'b00, 6'b000000, seq};
            lcw = {crc5_11(lcw_info), lcw_info};
            tail = {lcw, crc16};
            host_word(FRAMING_SHP, 4'hF);
            host_word(dw0, 4'h0);
            host_word(dw1, 4'h0);
            host_word(dw2, 4'h0);
            host_word(tail, 4'h0);
        end
    endtask

    task automatic send_tp(
        input logic [3:0] subtype,
        input logic [3:0] ept,
        input logic       direction,
        input logic [4:0] nump,
        input logic [4:0] tp_seq,
        input logic       retry,
        input logic [2:0] link_seq
    );
        begin
            send_header({7'd0, 20'd0, TYPE_TP},
                        usb3_tp_dw1(subtype, ept, direction, nump, tp_seq, retry),
                        32'h0000_0000, link_seq);
        end
    endtask

    task automatic send_dph(
        input logic [3:0]  ept,
        input logic        direction,
        input logic [15:0] length,
        input logic        setup,
        input logic [4:0]  dp_seq,
        input logic [2:0]  link_seq
    );
        begin
            send_header({7'd0, 20'd0, TYPE_DP},
                        usb3_dph_dw1(dp_seq, ept, direction, length, 1'b0, setup),
                        32'h0000_0000, link_seq);
        end
    endtask

    task automatic send_dpp8(input logic [31:0] w0, input logic [31:0] w1);
        logic [31:0] s;
        logic [31:0] crc;
        begin
            s = crc32_4byte(32'hFFFF_FFFF, w0);
            s = crc32_4byte(s, w1);
            crc = crc32_value(s);
            host_word(FRAMING_SDP, 4'hF);
            host_word(w0, 4'h0);
            host_word(w1, 4'h0);
            host_word(crc, 4'h0);
            host_word(FRAMING_END, 4'hF);
        end
    endtask

    task automatic send_dpp4(input logic [31:0] w0);
        logic [31:0] s;
        logic [31:0] crc;
        begin
            s = crc32_4byte(32'hFFFF_FFFF, w0);
            crc = crc32_value(s);
            host_word(FRAMING_SDP, 4'hF);
            host_word(w0, 4'h0);
            host_word(crc, 4'h0);
            host_word(FRAMING_END, 4'hF);
        end
    endtask

    // Same 4-byte payload as send_dpp4, but the END framing word is corrupted
    // while its control bits remain K. The Link Layer must reject the DPP.
    task automatic send_dpp4_bad_end(input logic [31:0] w0);
        logic [31:0] s;
        logic [31:0] crc;
        begin
            s = crc32_4byte(32'hFFFF_FFFF, w0);
            crc = crc32_value(s);
            host_word(FRAMING_SDP, 4'hF);
            host_word(w0, 4'h0);
            host_word(crc, 4'h0);
            host_word(FRAMING_END ^ 32'h0000_0100, 4'hF);
        end
    endtask

    task automatic send_dpp_wordlist(
        input integer nwords,
        input integer which
    );
        logic [31:0] s;
        logic [31:0] crc;
        logic [31:0] w;
        integer j;
        begin
            s = 32'hFFFF_FFFF;
            host_word(FRAMING_SDP, 4'hF);
            for (j = 0; j < nwords; j = j + 1) begin
                w = (which == 0) ? payload64_words[j] : payload1024_words[j];
                host_word(w, 4'h0);
                s = crc32_4byte(s, w);
            end
            crc = crc32_value(s);
            host_word(crc, 4'h0);
            host_word(FRAMING_END, 4'hF);
        end
    endtask

    task automatic send_dph_auto(
        input logic [3:0]  ept,
        input logic        direction,
        input logic [15:0] length,
        input logic        setup,
        input logic [4:0]  dp_seq
    );
        begin
            send_dph(ept, direction, length, setup, dp_seq, host_ls);
            host_ls = host_ls + 3'd1;
        end
    endtask

    task automatic send_tp_auto(
        input logic [3:0] subtype,
        input logic [3:0] ept,
        input logic       direction,
        input logic [4:0] nump,
        input logic [4:0] tp_seq,
        input logic       retry
    );
        begin
            send_tp(subtype, ept, direction, nump, tp_seq, retry, host_ls);
            host_ls = host_ls + 3'd1;
        end
    endtask

    task automatic send_lmp_auto(
        input logic [31:0] dw0,
        input logic [31:0] dw1
    );
        begin
            send_header(dw0, dw1, 32'h0000_0000, host_ls);
            host_ls = host_ls + 3'd1;
        end
    endtask

    // Device TX monitor.
    localparam logic [3:0] MON_IDLE     = 4'd0;
    localparam logic [3:0] MON_HDR0     = 4'd1;
    localparam logic [3:0] MON_HDR1     = 4'd2;
    localparam logic [3:0] MON_HDR2     = 4'd3;
    localparam logic [3:0] MON_HDR_TAIL = 4'd4;
    localparam logic [3:0] MON_LC       = 4'd5;
    localparam logic [3:0] MON_DPP_FIRST= 4'd6;
    localparam logic [3:0] MON_DPP_CAPTURE = 4'd7;

    logic [3:0]  mon_state_q;
    logic [31:0] mon_dw0_q, mon_dw1_q, mon_dw2_q;

    logic [31:0] dev_hdr_dw0_q, dev_hdr_dw1_q, dev_hdr_dw2_q;
    logic [2:0]  dev_hdr_seq_q;
    // The host may be busy driving a DPP when several device headers arrive.
    // A toggle loses pairs of notifications, especially with 64-bit loopback.
    logic [2:0] pending_acks[$];
    logic        dev_hdr_dl_q;
    logic [10:0] dev_lc_info;
    logic [10:0] dev_lc_log [0:15];
    integer      dev_lc_wr, dev_lc_count;
    logic [31:0] dev_portcap_dw1, dev_portcfg_resp_dw0;
    integer      dev_portcap_count, dev_portcfg_resp_count;
    integer      dev_ack_count, dev_dph_count, dev_dpp_count;
    integer      dev_erdy_count, dev_nrdy_count, dev_lup_count;
    integer      dev_bo_erdy_count;
    logic [4:0]  dev_bo_erdy_nump;
    integer      dev_lrty_count, dev_retransmit_count;
    integer      dev_lgood_count, dev_lcrd_count;
    logic [31:0] dev_dpp_words [0:255];
    logic [8:0]  mon_dpp_remaining_q, mon_dpp_index_q;
    logic [31:0] dev_dpp_first_word;
    logic [15:0] dev_dph_len;
    logic [4:0]  dev_dph_seq;
    logic [3:0]  dev_dph_ept;
    logic        dev_dph_dir, dev_dph_setup;
    logic        dev_dph_eob;
    logic [3:0]  dev_ack_subtype;
    logic        dev_ack_retry, dev_ack_dir;
    logic [3:0]  dev_ack_ept;
    logic [4:0]  dev_ack_nump, dev_ack_tp_seq;
    logic [3:0]  dev_tp_subtype;
    logic        dev_tp_retry, dev_tp_dir;
    logic [3:0]  dev_tp_ept;
    logic [4:0]  dev_tp_nump, dev_tp_seq;

    always_ff @(posedge clk) begin
        if (rst) begin
            mon_state_q <= MON_IDLE;
            mon_dw0_q <= 32'h0000_0000;
            mon_dw1_q <= 32'h0000_0000;
            mon_dw2_q <= 32'h0000_0000;
            pending_acks.delete();
            dev_hdr_seq_q <= 3'd0;
            dev_hdr_dl_q <= 1'b0;
            dev_lc_info <= 11'd0;
            dev_lc_wr <= 0;
            dev_lc_count <= 0;
            dev_portcap_dw1 <= 32'h0000_0000;
            dev_portcfg_resp_dw0 <= 32'h0000_0000;
            dev_portcap_count <= 0;
            dev_portcfg_resp_count <= 0;
            dev_ack_count <= 0;
            dev_dph_count <= 0;
            dev_dpp_count <= 0;
            dev_erdy_count <= 0;
            dev_nrdy_count <= 0;
            dev_bo_erdy_count <= 0;
            dev_bo_erdy_nump <= 5'd0;
            dev_lup_count <= 0;
            dev_lrty_count <= 0;
            dev_retransmit_count <= 0;
            dev_lgood_count <= 0;
            dev_lcrd_count <= 0;
            mon_dpp_remaining_q <= 9'd0;
            mon_dpp_index_q <= 9'd0;
            dev_dpp_first_word <= 32'h0000_0000;
            dev_dph_len <= 16'd0;
            dev_dph_seq <= 5'd0;
            dev_dph_ept <= 4'd0;
            dev_dph_dir <= 1'b0;
            dev_dph_setup <= 1'b0;
            dev_dph_eob <= 1'b0;
            dev_ack_subtype <= 4'd0;
            dev_ack_retry <= 1'b0;
            dev_ack_dir <= 1'b0;
            dev_ack_ept <= 4'd0;
            dev_ack_nump <= 5'd0;
            dev_ack_tp_seq <= 5'd0;
            dev_tp_subtype <= 4'd0;
            dev_tp_retry <= 1'b0;
            dev_tp_dir <= 1'b0;
            dev_tp_ept <= 4'd0;
            dev_tp_nump <= 5'd0;
            dev_tp_seq <= 5'd0;
        end else if (phy_tx_valid) begin
            case (mon_state_q)
                MON_IDLE: begin
                    if (phy_tx_ctrl == 4'hF && phy_tx_data == FRAMING_SHP) begin
                        mon_state_q <= MON_HDR0;
                    end else if (phy_tx_ctrl == 4'hF &&
                                 phy_tx_data == FRAMING_SLC) begin
                        mon_state_q <= MON_LC;
                    end else if (phy_tx_ctrl == 4'hF &&
                                 phy_tx_data == FRAMING_SDP) begin
                        dev_dpp_count <= dev_dpp_count + 1;
                        if (dev_dph_len != 16'd0) begin
                            mon_dpp_remaining_q <= (dev_dph_len + 16'd3) >> 2;
                            mon_dpp_index_q <= 9'd0;
                            mon_state_q <= MON_DPP_CAPTURE;
                        end
                    end
                end
                MON_HDR0: begin
                    mon_dw0_q <= phy_tx_data;
                    mon_state_q <= MON_HDR1;
                end
                MON_HDR1: begin
                    mon_dw1_q <= phy_tx_data;
                    mon_state_q <= MON_HDR2;
                end
                MON_HDR2: begin
                    mon_dw2_q <= phy_tx_data;
                    mon_state_q <= MON_HDR_TAIL;
                end
                MON_HDR_TAIL: begin
                    dev_hdr_dw0_q <= mon_dw0_q;
                    dev_hdr_dw1_q <= mon_dw1_q;
                    dev_hdr_dw2_q <= mon_dw2_q;
                    dev_hdr_seq_q <= phy_tx_data[18:16];
                    dev_hdr_dl_q <= phy_tx_data[25];
                    if (phy_tx_data[25]) begin
                        dev_retransmit_count <= dev_retransmit_count + 1;
                    end
                    pending_acks.push_back(phy_tx_data[18:16]);
                    if (mon_dw0_q[4:0] == TYPE_LMP) begin
                        if (mon_dw0_q[8:5] == LMP_SUB_PORT_CAP) begin
                            dev_portcap_count <= dev_portcap_count + 1;
                            dev_portcap_dw1 <= mon_dw1_q;
                        end
                        if (mon_dw0_q[8:5] == LMP_SUB_PORT_CFG_RESP) begin
                            dev_portcfg_resp_count <= dev_portcfg_resp_count + 1;
                            dev_portcfg_resp_dw0 <= mon_dw0_q;
                        end
                    end
                    if (mon_dw0_q[4:0] == TYPE_TP) begin
                        dev_tp_subtype <= mon_dw1_q[3:0];
                        dev_tp_retry <= mon_dw1_q[6];
                        dev_tp_dir <= mon_dw1_q[7];
                        dev_tp_ept <= mon_dw1_q[11:8];
                        dev_tp_nump <= mon_dw1_q[20:16];
                        dev_tp_seq <= mon_dw1_q[25:21];
                        if (mon_dw1_q[3:0] == TP_SUB_ACK) begin
                            dev_ack_subtype <= mon_dw1_q[3:0];
                            dev_ack_retry <= mon_dw1_q[6];
                            dev_ack_dir <= mon_dw1_q[7];
                            dev_ack_ept <= mon_dw1_q[11:8];
                            dev_ack_nump <= mon_dw1_q[20:16];
                            dev_ack_tp_seq <= mon_dw1_q[25:21];
                            dev_ack_count <= dev_ack_count + 1;
                        end else if (mon_dw1_q[3:0] == TP_SUB_ERDY) begin
                            dev_erdy_count <= dev_erdy_count + 1;
                            if (mon_dw1_q[11:8] == 4'd2 &&
                                mon_dw1_q[7] == 1'b0) begin
                                dev_bo_erdy_count <= dev_bo_erdy_count + 1;
                                dev_bo_erdy_nump <= mon_dw1_q[20:16];
                            end
                        end else if (mon_dw1_q[3:0] == TP_SUB_NRDY) begin
                            dev_nrdy_count <= dev_nrdy_count + 1;
                        end
                    end
                    if (mon_dw0_q[4:0] == TYPE_DP) begin
                        dev_dph_count <= dev_dph_count + 1;
                        dev_dph_len <= mon_dw1_q[31:16];
                        dev_dph_seq <= mon_dw1_q[4:0];
                        dev_dph_ept <= mon_dw1_q[11:8];
                        dev_dph_dir <= mon_dw1_q[7];
                        dev_dph_setup <= mon_dw1_q[15];
                        dev_dph_eob <= mon_dw1_q[6];
                    end
                    mon_state_q <= MON_IDLE;
                end
                MON_LC: begin
                    if (phy_tx_data[31:16] !== phy_tx_data[15:0] ||
                        crc5_11(phy_tx_data[10:0]) !== phy_tx_data[15:11]) begin
                        $display("FAIL: malformed TX link command word %08x", phy_tx_data);
                        errors <= errors + 1;
                    end
                    dev_lc_info <= phy_tx_data[10:0];
                    dev_lc_count <= dev_lc_count + 1;
                    if (phy_tx_data[10:0] == LCMD_LUP) begin
                        dev_lup_count <= dev_lup_count + 1;
                    end
                    if (phy_tx_data[10:0] == LCMD_LRTY) begin
                        dev_lrty_count <= dev_lrty_count + 1;
                    end
                    if ((phy_tx_data[10:0] & 11'h7F8) == 11'h000) begin
                        dev_lgood_count <= dev_lgood_count + 1;
                    end
                    if ((phy_tx_data[10:0] & 11'h7FC) == 11'h080) begin
                        dev_lcrd_count <= dev_lcrd_count + 1;
                    end
                    if (dev_lc_wr < 16) begin
                        dev_lc_log[dev_lc_wr] <= phy_tx_data[10:0];
                        dev_lc_wr <= dev_lc_wr + 1;
                    end
                    mon_state_q <= MON_IDLE;
                end
                MON_DPP_CAPTURE: begin
                    dev_dpp_words[mon_dpp_index_q] <= phy_tx_data;
                    if (mon_dpp_index_q == 9'd0) begin
                        dev_dpp_first_word <= phy_tx_data;
                    end
                    if (mon_dpp_remaining_q == 9'd1) begin
                        mon_dpp_remaining_q <= 9'd0;
                        mon_state_q <= MON_IDLE;
                    end else begin
                        mon_dpp_remaining_q <= mon_dpp_remaining_q - 9'd1;
                        mon_dpp_index_q <= mon_dpp_index_q + 9'd1;
                    end
                end
                default: mon_state_q <= MON_IDLE;
            endcase
        end
    end

    logic [1:0] host_lcrd_idx;
    logic host_reject_next_q, host_withhold_next_q;
    logic host_inject_bad_lgood_q, host_inject_bad_lcrd_q;
    logic host_withhold_all_q;

    task automatic service_dev;
        logic [2:0] ack_seq;
        begin
            if (pending_acks.size() != 0) begin
                ack_seq = pending_acks.pop_front();
                if (host_withhold_all_q) begin
                    // Deliberately suppress all responses for the LBAD test.
                end else if (host_withhold_next_q) begin
                    host_withhold_next_q = 1'b0;
                end else if (host_reject_next_q) begin
                    host_reject_next_q = 1'b0;
                    send_lc(LCMD_LBAD);
                end else begin
                    if (host_inject_bad_lgood_q) begin
                        host_inject_bad_lgood_q = 1'b0;
                        send_lc(LCMD_LGOOD | {8'd0, ack_seq ^ 3'd1});
                    end
                    send_lc(LCMD_LGOOD | {8'd0, ack_seq});
                    if (host_inject_bad_lcrd_q) begin
                        host_inject_bad_lcrd_q = 1'b0;
                        send_lc(LCMD_LCRD | {9'd0, host_lcrd_idx ^ 2'd1});
                    end
                    send_lc(LCMD_LCRD | {9'd0, host_lcrd_idx});
                    host_lcrd_idx = host_lcrd_idx + 2'd1;
                end
            end
        end
    endtask

    task automatic pump(input integer n);
        integer j;
        begin
            for (j = 0; j < n; j = j + 1) begin
                service_dev();
                @(negedge clk);
            end
        end
    endtask

    task automatic check(input logic condition, input string name);
        begin
            if (!condition) begin
                errors = errors + 1;
                $display("FAIL: %s", name);
            end
        end
    endtask

    integer pcap0, pcfg0, ack0, dph0, dpp0, erdy0, nrdy0, lup0, rec0, lcrd0, lgood0;
    integer lrty0, retx0;

    initial begin
        phy_rx_valid = 1'b0;
        phy_rx_data  = 32'h0000_0000;
        phy_rx_ctrl  = 4'h0;
        host_lcrd_idx = 2'd0;
        host_ls = 3'd0;
        host_reject_next_q = 1'b0;
        host_withhold_next_q = 1'b0;
        host_inject_bad_lgood_q = 1'b0;
        host_inject_bad_lcrd_q = 1'b0;
        host_withhold_all_q = 1'b0;

        // Same payloads as usb3_core.host_model.bulk_payloads():
        //   [0] 64 bytes:  (7*i + 3) & 0xff
        //   [1] 1024 bytes: (i ^ (i >> 8)) & 0xff
        for (pi = 0; pi < 16; pi = pi + 1) begin
            payload64_words[pi][7:0]   = (7*(4*pi+0)+3) & 8'hFF;
            payload64_words[pi][15:8]  = (7*(4*pi+1)+3) & 8'hFF;
            payload64_words[pi][23:16] = (7*(4*pi+2)+3) & 8'hFF;
            payload64_words[pi][31:24] = (7*(4*pi+3)+3) & 8'hFF;
        end
        for (pi = 0; pi < 256; pi = pi + 1) begin
            payload1024_words[pi][7:0]   = ((4*pi+0) ^ ((4*pi+0) >> 8)) & 8'hFF;
            payload1024_words[pi][15:8]  = ((4*pi+1) ^ ((4*pi+1) >> 8)) & 8'hFF;
            payload1024_words[pi][23:16] = ((4*pi+2) ^ ((4*pi+2) >> 8)) & 8'hFF;
            payload1024_words[pi][31:24] = ((4*pi+3) ^ ((4*pi+3) >> 8)) & 8'hFF;
        end

        repeat (10) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        link_reset = 1'b0;
        u0 = 1'b1;

        pump(20);

        // Host U0 advertisements and Tx header credits.
        host_reject_next_q = 1'b1;
        send_lc(LCMD_LGOOD | 11'h007);
        send_lc(LCMD_LCRD | 11'h000);
        send_lc(LCMD_LCRD | 11'h001);
        send_lc(LCMD_LCRD | 11'h002);
        send_lc(LCMD_LCRD | 11'h003);
        host_lcrd_idx = 2'd0;

        pump(150);

        check(dev_lrty_count > 0, "device LRTY response to LBAD");
        check(dev_retransmit_count > 0, "device header retransmission after LBAD");
        check(recovery_count == 0, "no recovery on LBAD/LRTY retry");

        // Four Rx header buffers: LGOOD_7 plus LCRD_0..3.
        check(dev_lc_count >= 5, "device U0 link-command advertisements");
        check(dev_lc_log[0] == (LCMD_LGOOD | 11'h007),
              "device LGOOD_7 advertisement");
        check(dev_lc_log[1] == (LCMD_LCRD | 11'h000),
              "device LCRD_0 advertisement");
        check(dev_lc_log[2] == (LCMD_LCRD | 11'h001),
              "device LCRD_1 advertisement");
        check(dev_lc_log[3] == (LCMD_LCRD | 11'h002),
              "device LCRD_2 advertisement");
        check(dev_lc_log[4] == (LCMD_LCRD | 11'h003),
              "device LCRD_3 advertisement");

        // Host Port Capability and Port Configuration LMPs.
        send_lmp_auto(32'h0000_0280, 32'h0001_0004);
        pump(50);
        send_lmp_auto(32'h0000_02A0, 32'h0000_0000);
        pump(120);
        check(u2_timeout_w == 8'd0, "U2 timeout initial value");
        send_lmp_auto(32'h0000_0440, 32'h0000_0000);
        pump(120);
        check(u2_timeout_w == 8'd2, "U2 inactivity timeout LMP");

        pcap0 = dev_portcap_count;
        pcfg0 = dev_portcfg_resp_count;
        check(pcap0 > 0, "device Port Capability LMP");
        check(pcfg0 > 0, "device Port Configuration Response LMP");
        check(dev_portcap_dw1 == 32'h0002_0004,
              "device Port Capability header-buffer count");
        check(dev_portcfg_resp_dw0 == 32'h0000_02C0,
              "device Port Configuration Response DW0");

        // GET_DESCRIPTOR(Device, 18 bytes).
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0100_0680, 32'h0012_0000);
        pump(120);

        ack0 = dev_ack_count;
        check(ack0 == 1, "device descriptor setup ACK TP");
        check(dev_ack_subtype == TP_SUB_ACK, "setup ACK TP subtype");
        check(dev_ack_ept == 4'd0, "setup ACK TP endpoint");
        check(dev_ack_nump == 5'd1, "setup ACK TP NumP");
        check(dev_ack_tp_seq == 5'd1, "setup ACK TP Seq");
        check(dev_ack_retry == 1'b0, "setup ACK TP retry");

        // Host ACK TP requests the IN data packet.
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);

        dph0 = dev_dph_count;
        dpp0 = dev_dpp_count;
        check(dph0 > 0, "device descriptor DPH");
        check(dpp0 > 0, "device descriptor DPP");
        check(dev_dph_len == 16'd18, "device descriptor length");
        check(dev_dph_seq == 5'd0, "device descriptor DPH sequence");
        check(dev_dpp_first_word == 32'h0320_0112,
              "device descriptor first four bytes");
        check(dev_dpp_words[1] == 32'h0900_0000,
              "device descriptor word 1");
        check(dev_dpp_words[2] == 32'h605A_1D50,
              "device descriptor VID/PID");
        check(dev_dpp_words[3] == 32'h0201_0100,
              "device descriptor word 3");
        check((dev_dpp_words[4] & 32'h0000_FFFF) == 32'h0000_0103,
              "device descriptor last two bytes");

        // Control status stage.
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        ack0 = dev_ack_count;
        check(ack0 == 2, "device descriptor status ACK TP");
        check(dev_ack_subtype == TP_SUB_ACK, "status ACK TP subtype");
        check(dev_ack_nump == 5'd0, "status ACK TP NumP");
        check(dev_ack_tp_seq == 5'd1, "status ACK TP Seq");

        // GET_DESCRIPTOR(Configuration, 44 bytes), including companion
        // descriptors with the Bulk MaxBurst fields.
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0200_0680, 32'h002c_0000);
        pump(120);
        check(dev_ack_count == 3, "configuration descriptor setup ACK TP");
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);
        check(dev_dph_len == 16'd44, "configuration descriptor length");
        check(dev_dpp_words[0] == 32'h002C_0209,
              "configuration descriptor word 0");
        check(dev_dpp_words[1] == 32'hC000_0101,
              "configuration descriptor word 1");
        check((dev_dpp_words[2] & 32'h0000_00FF) == 32'h0000_0000,
              "configuration descriptor byte 8");
        check(dev_dpp_words[6][31:24] == 8'h07,
              "Bulk IN MaxBurst companion field");
        check(dev_dpp_words[10][7:0] == 8'h07,
              "Bulk OUT MaxBurst companion field");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == 4, "configuration descriptor status ACK TP");

        // GET_DESCRIPTOR(String 1, 255 bytes).
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0301_0680, 32'h00FF_0000);
        pump(120);
        check(dev_ack_count == 5, "string descriptor setup ACK TP");
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);
        check(dev_dph_len == 16'd18, "string 1 descriptor length");
        check(dev_dpp_words[0] == 32'h0054_0312,
              "string 1 descriptor header");
        check(dev_dpp_words[1] == 32'h0062_0075,
              "string 1 descriptor word 1");
        check(dev_dpp_words[2] == 32'h0043_0065,
              "string 1 descriptor word 2");
        check(dev_dpp_words[3] == 32'h0069_0068,
              "string 1 descriptor word 3");
        check((dev_dpp_words[4] & 32'h0000_FFFF) == 32'h0000_0070,
              "string 1 descriptor last word");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == 6, "string descriptor status ACK TP");

        // SET_CONFIGURATION(1).
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0001_0900, 32'h0000_0000);
        pump(120);
        ack0 = dev_ack_count;
        check(ack0 == 7, "SET_CONFIGURATION setup ACK TP");
        check(dev_ack_ept == 4'd0, "SET_CONFIGURATION ACK endpoint");
        check(dev_ack_nump == 5'd1, "SET_CONFIGURATION ACK NumP");

        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == 8, "SET_CONFIGURATION status ACK TP");
        check(usb_configured_w == 1'b1, "device configured after SET_CONFIGURATION");

        // Bulk OUT on EP2: 64-byte payload.
        rec0 = recovery_count;
        host_inject_bad_lgood_q = 1'b1;
        send_dph_auto(4'd2, 1'b0, 16'd64, 1'b0, 5'd0);
        send_dpp_wordlist(16, 0);
        pump(600);
        ack0 = dev_ack_count;
        check(ack0 == 9, "Bulk OUT 64-byte ACK TP");
        check(dev_ack_ept == 4'd2, "Bulk OUT ACK endpoint");
        check(dev_ack_dir == 1'b0, "Bulk OUT ACK direction");
        check(dev_ack_nump == 5'd7, "Bulk OUT ACK NumP");
        check(dev_ack_tp_seq == 5'd1, "Bulk OUT ACK Seq");
        check(dev_ack_retry == 1'b0, "Bulk OUT ACK retry");
        check(recovery_count > rec0, "LGOOD sequence recovery request");

        // Bulk OUT on EP2: 1024-byte payload.
        rec0 = recovery_count;
        host_inject_bad_lcrd_q = 1'b1;
        send_dph_auto(4'd2, 1'b0, 16'd1024, 1'b0, 5'd1);
        send_dpp_wordlist(256, 1);
        pump(1200);
        ack0 = dev_ack_count;
        check(ack0 == 10, "Bulk OUT 1024-byte ACK TP");
        check(dev_ack_ept == 4'd2, "Bulk OUT ACK endpoint");
        check(dev_ack_dir == 1'b0, "Bulk OUT ACK direction");
        check(dev_ack_nump == 5'd7, "Bulk OUT ACK NumP");
        check(dev_ack_tp_seq == 5'd2, "Bulk OUT ACK Seq");
        check(dev_ack_retry == 1'b0, "Bulk OUT ACK retry");
        check(recovery_count > rec0, "LCRD index recovery request");

        // Bulk IN on EP1: data is already queued and the first host request
        // opens the window directly; no ERDY is needed.
        erdy0 = dev_erdy_count;
        nrdy0 = dev_nrdy_count;
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(600);
        check(dev_erdy_count == erdy0, "Bulk IN no ERDY for first request");
        check(dev_nrdy_count == nrdy0, "Bulk IN unexpected NRDY TP");
        dph0 = dev_dph_count;
        dpp0 = dev_dpp_count;
        check(dph0 > 0, "Bulk IN DPH");
        check(dpp0 > 0, "Bulk IN DPP");
        check(dev_dph_ept == 4'd1, "Bulk IN DPH endpoint");
        check(dev_dph_dir == 1'b1, "Bulk IN DPH direction");
        check(dev_dph_len == 16'd64, "Bulk IN 64-byte DPH length");
        check(dev_dph_seq == 5'd0, "Bulk IN 64-byte DPH sequence");
        check(dev_dph_eob == 1'b0, "Bulk IN 64-byte DPH not EOB");
        for (pi = 0; pi < 16; pi = pi + 1) begin
            check(dev_dpp_words[pi] == payload64_words[pi],
                  "Bulk IN 64-byte loopback payload");
        end

        // Host ACK TP acknowledges the 64-byte DPH and keeps the window open.
        // The next packet follows without another ERDY/NRDY.
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd2, 5'd1, 1'b0);
        pump(1500);
        check(dev_erdy_count == erdy0, "Bulk IN second ERDY TP");
        check(dev_nrdy_count == nrdy0, "Bulk IN unexpected NRDY TP 2");
        check(dev_dph_count > dph0, "Bulk IN 1024-byte DPH");
        check(dev_dph_ept == 4'd1, "Bulk IN 1024-byte DPH endpoint");
        check(dev_dph_dir == 1'b1, "Bulk IN 1024-byte DPH direction");
        check(dev_dph_len == 16'd1024, "Bulk IN 1024-byte DPH length");
        check(dev_dph_seq == 5'd1, "Bulk IN 1024-byte DPH sequence");
        check(dev_dph_eob == 1'b1, "Bulk IN 1024-byte DPH EOB");
        for (pi = 0; pi < 256; pi = pi + 1) begin
            check(dev_dpp_words[pi] == payload1024_words[pi],
                  "Bulk IN 1024-byte loopback payload");
        end

        // Final ACK TP closes the window.
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd0, 5'd2, 1'b0);
        pump(200);
        check(u_dut.bi_win_seq_q == 5'd1, "window Seq after final ACK");
        // Stale retry ACK outside the inflight window must be ignored: it
        // must not move the Bulk IN window/ack sequence.
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd8, 5'd7, 1'b1);
        pump(200);
        check(u_dut.bi_ack_seq_q == 5'd2, "stale retry ACK keeps ack Seq");
        check(u_dut.bi_win_seq_q == 5'd1, "stale retry ACK keeps window Seq");
        check(u_dut.bi_win_nump_q == 5'd0, "stale retry ACK keeps NumP");
        erdy0 = dev_erdy_count;

        // Bulk OUT with a valid CRC but a corrupted END framing word. The
        // Link Layer must reject it and the device must return a retry ACK.
        send_dph_auto(4'd2, 1'b0, 16'd4, 1'b0, 5'd2);
        send_dpp4_bad_end(32'hDEAD_BEEF);
        pump(400);
        ack0 = dev_ack_count;
        check(ack0 == 11, "Bulk OUT bad-END retry ACK TP");
        check(dev_ack_retry == 1'b1, "Bulk OUT bad-END retry flag");
        check(dev_ack_ept == 4'd2, "Bulk OUT bad-END ACK endpoint");
        check(dev_ack_dir == 1'b0, "Bulk OUT bad-END ACK direction");
        check(dev_ack_nump == 5'd8, "Bulk OUT bad-END ACK NumP");
        check(dev_ack_tp_seq == 5'd2, "Bulk OUT bad-END ACK Seq");

        // Retransmit the same DPH sequence with a good END framing.
        send_dph_auto(4'd2, 1'b0, 16'd4, 1'b0, 5'd2);
        send_dpp4(32'hDEAD_BEEF);
        pump(400);
        ack0 = dev_ack_count;
        check(ack0 == 12, "Bulk OUT retransmitted ACK TP");
        check(dev_ack_retry == 1'b0, "Bulk OUT retransmitted ACK retry");
        check(dev_ack_ept == 4'd2, "Bulk OUT retransmitted ACK endpoint");
        check(dev_ack_dir == 1'b0, "Bulk OUT retransmitted ACK direction");
        check(dev_ack_nump == 5'd7, "Bulk OUT retransmitted ACK NumP");
        check(dev_ack_tp_seq == 5'd3, "Bulk OUT retransmitted ACK Seq");
        check(dev_erdy_count == erdy0 + 1,
              "Bulk IN proactive ERDY after NumP=0 and data");

        // The retransmitted packet must be visible through the Bulk IN loopback.
        nrdy0 = dev_nrdy_count;
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd1, 5'd2, 1'b0);
        pump(600);
        check(dev_erdy_count == erdy0 + 1,
              "Bulk IN no extra ERDY after host request");
        check(dev_nrdy_count == nrdy0, "Bulk IN retransmitted unexpected NRDY");
        check(dev_dph_ept == 4'd1, "Bulk IN retransmitted DPH endpoint");
        check(dev_dph_dir == 1'b1, "Bulk IN retransmitted DPH direction");
        check(dev_dph_len == 16'd4, "Bulk IN retransmitted DPH length");
        check(dev_dph_seq == 5'd2, "Bulk IN retransmitted DPH sequence");
        check(dev_dpp_words[0] == 32'hDEAD_BEEF,
              "Bulk IN retransmitted payload");
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd0, 5'd3, 1'b0);
        pump(200);

        // Four host TPs back-to-back exercise the four Rx Header Buffers.
        rec0   = recovery_count;
        lgood0 = dev_lgood_count;
        lcrd0  = dev_lcrd_count;
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd0, 5'd0, 1'b0);
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd0, 5'd0, 1'b0);
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd0, 5'd0, 1'b0);
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd0, 5'd0, 1'b0);
        pump(400);
        check(dev_lgood_count >= lgood0 + 4, "four queued host headers acknowledged");
        check(dev_lcrd_count >= lcrd0 + 4, "four Rx Header Buffer credits returned");
        check(recovery_count == rec0, "four queued headers without recovery");

        // Four host ACK TPs with no Bulk IN data generate four NRDY TPs.
        // Withhold LGOOD/LCRD so the four TX Header Buffers fill, then send
        // LBAD for the oldest Header and check multi-header retransmission.
        rec0  = recovery_count;
        nrdy0 = dev_nrdy_count;
        retx0 = dev_retransmit_count;
        lrty0 = dev_lrty_count;
        host_withhold_all_q = 1'b1;
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd1, 5'd3, 1'b0);
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd1, 5'd3, 1'b0);
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd1, 5'd3, 1'b0);
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd1, 5'd3, 1'b0);
        pump(400);
        check(dev_nrdy_count == nrdy0 + 4, "four NRDY TPs from four host requests");
        check(recovery_count == rec0, "four outstanding TX headers without recovery");
        pending_acks.delete();
        send_lc(LCMD_LBAD);
        host_withhold_all_q = 1'b0;
        pump(600);
        check(dev_lrty_count >= lrty0 + 1, "LRTY after multi-header LBAD");
        check(dev_retransmit_count >= retx0 + 4,
              "four outstanding TX headers retransmitted");
        check(recovery_count == rec0, "no recovery on multi-header LBAD/LRTY");

        // Close the Bulk IN window left open by the four NRDY requests.
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd0, 5'd3, 1'b0);
        pump(200);

        // Two Bulk OUT DPH/DPP pairs back-to-back: the four Rx Header
        // Buffers, the DPP FIFO and the eight Bulk OUT slots must hold both
        // 1024-byte packets.
        ack0 = dev_ack_count;
        send_dph_auto(4'd2, 1'b0, 16'd1024, 1'b0, 5'd3);
        send_dpp_wordlist(256, 1);
        send_dph_auto(4'd2, 1'b0, 16'd1024, 1'b0, 5'd4);
        send_dpp_wordlist(256, 1);
        pump(1500);
        check(dev_ack_count == ack0 + 2, "two back-to-back Bulk OUT ACKs");
        check(dev_ack_ept == 4'd2, "burst Bulk OUT ACK endpoint");
        check(dev_ack_nump > 5'd1, "burst Bulk OUT ACK NumP");
        check(dev_ack_tp_seq == 5'd5, "second burst Bulk OUT ACK Seq");

        // Two 1024-byte Bulk IN DPHs for one host window, with EOB on the
        // second packet.
        dph0 = dev_dph_count;
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd8, 5'd3, 1'b0);
        pump(3000);
        check(dev_dph_count >= dph0 + 2, "two Bulk IN DPHs in one burst");
        check(dev_dph_seq == 5'd4, "Bulk IN burst second DPH Seq");
        check(dev_dph_eob == 1'b1, "Bulk IN burst last DPH EOB");
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd0, 5'd5, 1'b0);
        pump(300);

        // Vendor IN class request: 2048-byte pattern as four 512-byte
        // control data packets.
        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_A0C0, 32'h0800_0000);
        pump(200);
        check(dev_ack_count == ack0 + 1, "vendor IN setup ACK TP");
        check(req_setup_count == 1, "handler sees vendor IN setup");
        check(req_setup_type == 8'hC0, "handler vendor IN request type");
        check(req_setup_request == 8'hA0, "handler vendor IN request");
        check(req_setup_length == 16'd2048, "handler vendor IN length");
        for (k = 0; k < 4; k = k + 1) begin
            send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, k[4:0], 1'b0);
            pump(700);
            check(dev_dph_len == 16'd512, "vendor IN data DPH length");
            check(dev_dph_seq == k[4:0], "vendor IN data DPH sequence");
            check(dev_dph_ept == 4'd0, "vendor IN data DPH endpoint");
            check(dev_dph_dir == 1'b1, "vendor IN data DPH direction");
            check(dev_dph_setup == 1'b0, "vendor IN data DPH setup bit");
            check(dev_dpp_words[0] == (32'hA5A5_0000 + (k * 128)),
                  "vendor IN data pattern");
        end
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(300);
        check(dev_ack_count == ack0 + 2, "vendor IN status ACK TP");

        // Endpoint halt: SET_FEATURE(ENDPOINT_HALT) for EP1, verify a Bulk IN
        // ACK TP returns STALL, then CLEAR_FEATURE.
        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_0302, 32'h0000_0081);
        pump(120);
        check(dev_ack_count == ack0 + 1, "EP1 halt SET_FEATURE setup ACK");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == ack0 + 2, "EP1 halt SET_FEATURE status ACK");

        // GET_STATUS(Endpoint 0x81) reports the endpoint halt bit.
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_0082, 32'h0002_0081);
        pump(120);
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);
        check(dev_dph_len == 16'd2, "GET_STATUS endpoint length");
        check(dev_dpp_first_word[15:0] == 16'h0001,
              "GET_STATUS endpoint halt bit");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);

        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd1, 5'd5, 1'b0);
        pump(300);
        check(dev_tp_subtype == TP_SUB_STALL, "Bulk IN STALL when halted");
        check(dev_tp_ept == 4'd1, "Bulk IN halt STALL endpoint");
        check(dev_tp_dir == 1'b1, "Bulk IN halt STALL direction");

        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_0102, 32'h0000_0081);
        pump(120);
        check(dev_ack_count == ack0 + 1, "EP1 halt CLEAR_FEATURE setup ACK");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == ack0 + 2, "EP1 halt CLEAR_FEATURE status ACK");
        check(u_dut.bi_ack_seq_q == 5'd0,
              "EP1 clear resets Bulk IN sequence");

        // EP2 halt: a Bulk OUT DPH/DPP returns STALL; after CLEAR_FEATURE the
        // same sequence is accepted normally.
        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_0302, 32'h0000_0002);
        pump(120);
        check(dev_ack_count == ack0 + 1, "EP2 halt SET_FEATURE setup ACK");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == ack0 + 2, "EP2 halt SET_FEATURE status ACK");
        send_dph_auto(4'd2, 1'b0, 16'd4, 1'b0, 5'd5);
        send_dpp4(32'hAAAA_5555);
        pump(300);
        check(dev_tp_subtype == TP_SUB_STALL, "Bulk OUT STALL when halted");
        check(dev_tp_ept == 4'd2, "Bulk OUT halt STALL endpoint");
        check(dev_tp_dir == 1'b0, "Bulk OUT halt STALL direction");

        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_0102, 32'h0000_0002);
        pump(120);
        check(dev_ack_count == ack0 + 1, "EP2 halt CLEAR_FEATURE setup ACK");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == ack0 + 2, "EP2 halt CLEAR_FEATURE status ACK");
        check(u_dut.bo_seq_q == 5'd0,
              "EP2 clear resets Bulk OUT sequence");

        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0001_0300, 32'h0000_0000);
        pump(120);
        check(dev_ack_count == ack0 + 1, "remote wakeup SET_FEATURE setup ACK");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == ack0 + 2, "remote wakeup SET_FEATURE status ACK");

        ack0 = dev_ack_count;
        send_dph_auto(4'd2, 1'b0, 16'd4, 1'b0, 5'd0);
        send_dpp4(32'hBBBB_6666);
        pump(400);
        check(dev_ack_count == ack0 + 1, "Bulk OUT after CLEAR_FEATURE");
        check(dev_ack_subtype == TP_SUB_ACK, "Bulk OUT resumed ACK");
        check(dev_ack_ept == 4'd2, "Bulk OUT resumed endpoint");
        check(dev_ack_dir == 1'b0, "Bulk OUT resumed direction");
        check(dev_ack_nump == 5'd7, "Bulk OUT resumed NumP");
        check(dev_ack_tp_seq == 5'd1, "Bulk OUT resumed Seq");
        check(remote_wakeup_req_w == 1'b1,
              "remote wakeup request with pending Bulk IN data");

        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0001_0100, 32'h0000_0000);
        pump(120);
        check(dev_ack_count == ack0 + 1, "remote wakeup CLEAR_FEATURE setup ACK");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == ack0 + 2, "remote wakeup CLEAR_FEATURE status ACK");
        check(remote_wakeup_req_w == 1'b0,
              "remote wakeup request cleared by CLEAR_FEATURE");

        // Bulk IN flush drops the queued unsent packet; a following host
        // request must return NRDY rather than a DPH.
        bulk_in_flush = 1'b1;
        pump(2);
        bulk_in_flush = 1'b0;
        check(u_dut.bi_wr_ptr_q == u_dut.bi_snd_ptr_q,
              "Bulk IN flush drops unsent slots");
        nrdy0 = dev_nrdy_count;
        send_tp_auto(TP_SUB_ACK, 4'd1, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(300);
        check(dev_nrdy_count == nrdy0 + 1,
              "Bulk IN flush request returns NRDY");

        // Vendor OUT class request with two 8-byte control data packets; the
        // device acknowledges both packets and the status stage.
        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_A140, 32'h0010_0000);
        pump(120);
        check(dev_ack_count == ack0 + 1, "vendor OUT setup ACK TP");
        check(req_setup_count == 2, "handler sees vendor OUT setup");
        check(req_setup_type == 8'h40, "handler vendor OUT request type");
        check(req_setup_request == 8'hA1, "handler vendor OUT request");
        check(req_setup_length == 16'd16, "handler vendor OUT length");
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b0, 5'd0);
        send_dpp8(32'h1111_2222, 32'h3333_4444);
        pump(300);
        check(dev_ack_count == ack0 + 2, "vendor OUT data ACK TP 0");
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b0, 5'd1);
        send_dpp8(32'h5555_6666, 32'h7777_8888);
        pump(300);
        check(dev_ack_count == ack0 + 3, "vendor OUT data ACK TP 1");
        check(req_out_count == 4, "handler sees four vendor OUT data words");
        check(req_out_last_data == 32'h7777_8888,
              "handler vendor OUT last data word");
        check(req_out_last_be == 4'hF,
              "handler vendor OUT last word be");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(300);
        check(dev_ack_count == ack0 + 4, "vendor OUT status ACK TP");

        // Unsupported vendor request: the handler stalls it, so the setup
        // stage is ACKed but the IN request returns a STALL TP.
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_B0C0, 32'h0004_0000);
        pump(200);
        check(req_setup_count == 3, "handler sees unsupported vendor setup");
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);
        check(dev_tp_subtype == TP_SUB_STALL,
              "handler stalls unsupported vendor request");
        check(dev_tp_ept == 4'd0, "handler stall endpoint");

        // Recovery handshake: u0 low/high with link_reset low must preserve
        // device endpoint/protocol state. Re-advertise host LGOOD/LCRD based
        // on the preserved sequences, then run a control transfer.
        rec0 = recovery_count;
        u0 = 1'b0;
        pump(100);
        u0 = 1'b1;
        pump(50);
        send_lc(LCMD_LGOOD | {8'd0, dev_hdr_seq_q});
        send_lc(LCMD_LCRD | 11'h000);
        send_lc(LCMD_LCRD | 11'h001);
        send_lc(LCMD_LCRD | 11'h002);
        send_lc(LCMD_LCRD | 11'h003);
        host_lcrd_idx = 2'd0;
        pump(200);
        check(usb_configured_w == 1'b1,
              "configured state preserved across Recovery");
        check(recovery_count == rec0,
              "no recovery during Recovery re-advertisement");

        // GET_DESCRIPTOR(Device) after Recovery uses the preserved EP0 state.
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0100_0680, 32'h0012_0000);
        pump(200);
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);
        check(dev_dph_len == 16'd18, "post-Recovery device descriptor length");
        check(dev_dpp_first_word == 32'h0320_0112,
              "post-Recovery device descriptor first word");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(200);

        // Out-of-window Bulk OUT sequence: discard the DPP, keep the expected
        // sequence (6) and return an ACK TP for it without retry.
        ack0 = dev_ack_count;
        send_dph_auto(4'd2, 1'b0, 16'd4, 1'b0, 5'd3);
        send_dpp4(32'h0BAD_0008);
        pump(200);
        check(dev_ack_count == ack0 + 1, "out-of-window Bulk OUT ACK TP");
        check(dev_ack_tp_seq == 5'd1, "out-of-window Bulk OUT expected Seq");
        check(dev_ack_retry == 1'b0, "out-of-window Bulk OUT retry clear");
        check(dev_ack_nump == 5'd8, "out-of-window Bulk OUT NumP");

        // Bulk OUT ERDY after the host has seen NumP=0 and a slot is freed.
        // Stall the loopback FIFO so all eight Bulk OUT slots fill.
        bo_erdy0 = dev_bo_erdy_count;
        bo_stall = 1'b1;
        for (k = 0; k < 8; k = k + 1) begin
            send_dph_auto(4'd2, 1'b0, 16'd4, 1'b0, 5'd1 + k);
            send_dpp4(32'hB000_0000 + k);
            pump(120);
        end
        check(dev_ack_nump == 5'd0, "Bulk OUT NumP=0 when all slots full");
        check(dev_ack_tp_seq == 5'd9, "Bulk OUT ACK Seq after eight slots");
        bo_stall = 1'b0;
        pump(1200);
        check(dev_bo_erdy_count == bo_erdy0 + 1,
              "Bulk OUT ERDY after slot free");
        check(dev_bo_erdy_nump != 5'd0, "Bulk OUT ERDY NumP");

        // BOS descriptor: U1/U2 Device Exit Latencies advertised for LPM.
        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0F00_0680, 32'h0016_0000);
        pump(120);
        check(dev_ack_count == ack0 + 1, "BOS descriptor setup ACK TP");
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);
        check(dev_dph_len == 16'd22, "BOS descriptor length");
        check(dev_dpp_words[0] == 32'h0016_0F05,
              "BOS descriptor header");
        check(dev_dpp_words[4] == 32'h0A03_0008,
              "BOS U1 exit latency field");
        check((dev_dpp_words[5] & 32'h0000_FFFF) == 32'h0000_07FF,
              "BOS U2 exit latency field");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == ack0 + 2, "BOS descriptor status ACK TP");

        // SET/CLEAR_FEATURE(U1_ENABLE/U2_ENABLE) and GET_STATUS bits.
        ack0 = dev_ack_count;
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0030_0300, 32'h0000_0000);
        pump(120);
        check(dev_ack_count == ack0 + 1, "U1_ENABLE SET_FEATURE setup ACK");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(dev_ack_count == ack0 + 2, "U1_ENABLE SET_FEATURE status ACK");
        check(u_dut.u1_enable_q == 1'b1, "U1 enable set");
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_0080, 32'h0002_0000);
        pump(120);
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);
        check(dev_dph_len == 16'd2, "GET_STATUS device length with U1");
        check((dev_dpp_words[0] & 32'h0000_FFFF) == 32'h0000_0005,
              "GET_STATUS device U1 enable bit");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0031_0300, 32'h0000_0000);
        pump(120);
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(u_dut.u2_enable_q == 1'b1, "U2 enable set");
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0000_0080, 32'h0002_0000);
        pump(120);
        send_tp_auto(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0);
        pump(200);
        check((dev_dpp_words[0] & 32'h0000_FFFF) == 32'h0000_000D,
              "GET_STATUS device U1/U2 enable bits");
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0030_0100, 32'h0000_0000);
        pump(120);
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        send_dph_auto(4'd0, 1'b0, 16'd8, 1'b1, 5'd0);
        send_dpp8(32'h0031_0100, 32'h0000_0000);
        pump(120);
        send_tp_auto(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0);
        pump(120);
        check(u_dut.u1_enable_q == 1'b0 && u_dut.u2_enable_q == 1'b0,
              "U1/U2 enable cleared");

        // U0 LUP keep-alive: wait more than 10 us with no traffic.
        lup0 = dev_lup_count;
        pump(1500);
        check(dev_lup_count > lup0, "U0 LUP keepalive");

        // Withhold LGOOD for the next device header: PENDING_HP_TIMER must
        // request Recovery after 10 us.
        rec0 = recovery_count;
        host_withhold_next_q = 1'b1;
        send_dph_auto(4'd2, 1'b0, 16'd4, 1'b0, 5'd9);
        send_dpp4(32'h1234_5678);
        pump(1500);
        check(recovery_count > rec0, "pending-header recovery timeout");

        // Link power management: U1 is rejected with LXU while the link is
        // busy; U3 is always accepted by an upstream port with LAU.
        send_lc(LCMD_LGO_U | 11'h001);
        pump(300);
        check(dev_lc_info == LCMD_LXU, "LGO_U1 rejected with LXU while busy");
        send_lc(LCMD_LGO_U | 11'h003);
        pump(300);
        check(dev_lc_info == LCMD_LAU, "LGO_U3 accepted with LAU");

        $display("INFO: device LCs=%0d, PortCap DW1=%08x, ACKs=%0d, ERDY=%0d, NRDY=%0d, LUP=%0d, LRTY=%0d, RETX=%0d, RECOVERY=%0d",
                 dev_lc_count, dev_portcap_dw1, dev_ack_count,
                 dev_erdy_count, dev_nrdy_count, dev_lup_count,
                 dev_lrty_count, dev_retransmit_count, recovery_count);

        if (errors == 0)
            $display("ENUM PASS");
        else
            $display("ENUM FAIL errors=%0d", errors);
        $finish;
    end

endmodule

module tb_usb3_gen1_wide;
    tb_usb3_enum #(.WIDE_BULK(1'b1)) wide();
endmodule
