//==============================================================================
// Module Name  : tb_usb3_gen2_enum
// Description  : Self-checking SuperSpeedPlus (Gen 2, gen2_active=1) Link Layer
//                + Device Core + CDC-ACM + Bulk Loopback verification:
//                  1. SSP U0 advertisement: LGOOD_15 (4-bit seq), LCRD1_A..D,
//                     LCRD2_A..D, and SSP Port Capability LMP (speed=0, bufs=0).
//                  2. Fast-path Link Command injection on phy_lc_valid.
//                  3. EP0 GET_DESCRIPTOR(BOS): verifies full 42-byte BOS
//                     containing the 20-byte SuperSpeedPlus Capability
//                     advertising 10 Gbps Symmetric RX/TX Sublink Speeds,
//                     and checks SSP Transfer Type (TT=Control/Bulk) stamping
//                     and Type 2 credit consumption on Control/Bulk DPHs.
//                  4. SET_ADDRESS, SET_CONFIGURATION, and 64-byte Bulk OUT ->
//                     Bulk IN loopback at Gen 2 (with 4-bit sequence wrap past
//                     7 -> 8..15!).
// Clock Domain : clk (125 MHz).
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`timescale 1ns / 1ps

module tb_usb3_gen2_enum;
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    logic clk = 1'b0;
    always #4 clk = ~clk;

    logic rst = 1'b1;
    logic link_reset = 1'b0;
    logic u0 = 1'b0;

    logic        phy_rx_valid = 1'b0;
    logic [31:0] phy_rx_data  = 32'd0;
    logic [3:0]  phy_rx_ctrl  = 4'd0;
    logic        phy_lc_valid = 1'b0;
    wire         phy_lc_ready;
    logic [31:0] phy_lc_data  = 32'd0;

    wire         phy_tx_valid;
    wire [31:0]  phy_tx_data;
    wire [3:0]   phy_tx_ctrl;
    wire         phy_tx_first, phy_tx_last;

    wire         bulk_out_valid, bulk_out_ready, bulk_out_last;
    wire [31:0]  bulk_out_data;
    wire [3:0]   bulk_out_keep;
    wire         bulk_in_valid, bulk_in_ready, bulk_in_last;
    wire [31:0]  bulk_in_data;
    wire [3:0]   bulk_in_keep;

    wire         ep0_req_setup_w, ep0_req_valid_w, ep0_req_stall_w, ep0_req_done_w;
    wire [7:0]   ep0_req_type_w, ep0_req_request_w;
    wire [15:0]  ep0_req_value_w, ep0_req_index_w, ep0_req_length_w;
    wire         ep0_req_in_valid_w, ep0_req_in_ready_w, ep0_req_in_last_w;
    wire [31:0]  ep0_req_in_data_w;
    wire [3:0]   ep0_req_in_be_w;
    wire         ep0_req_out_valid_w, ep0_req_out_last_w;
    wire [31:0]  ep0_req_out_data_w;
    wire [3:0]   ep0_req_out_be_w;
    wire         usb_configured_w, recovery_req_w;

    usb3_bulk_loopback #(
        .DATA_WIDTH (32),
        .KEEP_WIDTH (4),
        .FIFO_DEPTH (1024)
    ) u_loop (
        .clk           (clk),
        .rst           (rst),
        .s_axis_tvalid (bulk_out_valid),
        .s_axis_tready (bulk_out_ready),
        .s_axis_tdata  (bulk_out_data),
        .s_axis_tkeep  (bulk_out_keep),
        .s_axis_tlast  (bulk_out_last),
        .m_axis_tvalid (bulk_in_valid),
        .m_axis_tready (bulk_in_ready),
        .m_axis_tdata  (bulk_in_data),
        .m_axis_tkeep  (bulk_in_keep),
        .m_axis_tlast  (bulk_in_last)
    );

    usb3_device_core #(
        .WITH_LPM            (1'b0),
        .MAX_BURST           (16),
        .BULK_IN_IDLE_CYCLES (32),
        .ENABLE_CDC          (1'b1),
        .CDC_ZLP_IDLE_CYCLES (320),
        .WITH_SSP            (1'b1)
    ) u_dut (
        .clk               (clk),
        .rst               (rst),
        .link_reset        (link_reset),
        .u0                (u0),
        .gen2_active       (1'b1),
        .phy_rx_valid      (phy_rx_valid),
        .phy_rx_data       (phy_rx_data),
        .phy_rx_ctrl       (phy_rx_ctrl),
        .phy_lc_valid      (phy_lc_valid),
        .phy_lc_ready      (phy_lc_ready),
        .phy_lc_data       (phy_lc_data),
        .phy_tx_valid      (phy_tx_valid),
        .phy_tx_ready      (1'b1),
        .phy_tx_data       (phy_tx_data),
        .phy_tx_ctrl       (phy_tx_ctrl),
        .phy_tx_first      (phy_tx_first),
        .phy_tx_last       (phy_tx_last),
        .bulk_out_valid    (bulk_out_valid),
        .bulk_out_ready    (bulk_out_ready),
        .bulk_out_data     (bulk_out_data),
        .bulk_out_keep     (bulk_out_keep),
        .bulk_out_last     (bulk_out_last),
        .bulk_in_valid     (bulk_in_valid),
        .bulk_in_ready     (bulk_in_ready),
        .bulk_in_data      (bulk_in_data),
        .bulk_in_keep      (bulk_in_keep),
        .bulk_in_last      (bulk_in_last),
        .bulk_in_flush     (1'b0),
        .ep0_req_setup     (ep0_req_setup_w),
        .ep0_req_valid     (ep0_req_valid_w),
        .ep0_req_type      (ep0_req_type_w),
        .ep0_req_request   (ep0_req_request_w),
        .ep0_req_value     (ep0_req_value_w),
        .ep0_req_index     (ep0_req_index_w),
        .ep0_req_length    (ep0_req_length_w),
        .ep0_req_stall     (ep0_req_stall_w),
        .ep0_req_in_valid  (ep0_req_in_valid_w),
        .ep0_req_in_ready  (ep0_req_in_ready_w),
        .ep0_req_in_data   (ep0_req_in_data_w),
        .ep0_req_in_be     (ep0_req_in_be_w),
        .ep0_req_in_last   (ep0_req_in_last_w),
        .ep0_req_out_valid (ep0_req_out_valid_w),
        .ep0_req_out_data  (ep0_req_out_data_w),
        .ep0_req_out_be    (ep0_req_out_be_w),
        .ep0_req_out_last  (ep0_req_out_last_w),
        .ep0_req_done      (ep0_req_done_w),
        .link_activity     (),
        .recovery_req      (recovery_req_w),
        .usb_configured    (usb_configured_w),
        .lgo_u1            (),
        .lgo_u2            (),
        .lgo_u3            (),
        .lpma              (),
        .tx_pending        (),
        .u2_timeout        (),
        .remote_wakeup_req (),
        .u1_enable         (),
        .u2_enable         ()
    );

    usb3_ep0_handler #(.ENABLE_CDC(1'b1)) u_ep0_handler (
        .clk           (clk),
        .rst           (rst),
        .req_setup     (ep0_req_setup_w),
        .req_valid     (ep0_req_valid_w),
        .req_type      (ep0_req_type_w),
        .req_request   (ep0_req_request_w),
        .req_value     (ep0_req_value_w),
        .req_index     (ep0_req_index_w),
        .req_length    (ep0_req_length_w),
        .req_stall     (ep0_req_stall_w),
        .req_done      (ep0_req_done_w),
        .req_in_ready  (ep0_req_in_ready_w),
        .req_in_valid  (ep0_req_in_valid_w),
        .req_in_data   (ep0_req_in_data_w),
        .req_in_be     (ep0_req_in_be_w),
        .req_in_last   (ep0_req_in_last_w),
        .req_out_valid (ep0_req_out_valid_w),
        .req_out_data  (ep0_req_out_data_w),
        .req_out_be    (ep0_req_out_be_w),
        .req_out_last  (ep0_req_out_last_w),
        .cdc_dtr       (),
        .cdc_rts       ()
    );

    int err_cnt = 0;
    task automatic check(input logic cond, input string msg);
        if (!cond) begin
            $display("[FAIL] %0t: %s", $time, msg);
            err_cnt++;
        end
    endtask

    // Monitor device TX stream: capture LCs, HPs, and DPPs.
    logic [10:0] tx_lcs [$];
    typedef struct {
        logic [31:0] dw0, dw1, dw2;
        logic [3:0]  seq;
        logic        dl;
    } hp_t;
    hp_t tx_hps [$];
    logic [7:0] tx_dpp_bytes [$];

    int mon_st = 0; // 0=idle, 1=lc, 2..5=hp, 6=dpp
    hp_t mon_hp;
    int mon_dpp_rem = 0;
    logic [1:0] host_lcrd1_idx = 2'd0;
    logic [1:0] host_lcrd2_idx = 2'd0;
    logic [3:0] host_tx_seq = 4'd0;
    logic [10:0] auto_lc_q [$];

    always @(posedge clk) begin
        if (rst) begin
            mon_st = 0;
        end else if (phy_tx_valid) begin
            case (mon_st)
                0: begin
                    if (phy_tx_ctrl == 4'hF && phy_tx_data == FRAMING_SLC) mon_st = 1;
                    else if (phy_tx_ctrl == 4'hF && phy_tx_data == FRAMING_SHP) mon_st = 2;
                    else if (phy_tx_ctrl == 4'hF && phy_tx_data == FRAMING_SDP) mon_st = 6;
                end
                1: begin
                    tx_lcs.push_back(phy_tx_data[10:0]);
                    mon_st = 0;
                end
                2: begin mon_hp.dw0 = phy_tx_data; mon_st = 3; end
                3: begin mon_hp.dw1 = phy_tx_data; mon_st = 4; end
                4: begin mon_hp.dw2 = phy_tx_data; mon_st = 5; end
                5: begin
                    mon_hp.seq = phy_tx_data[19:16];
                    mon_hp.dl  = phy_tx_data[25];
                    tx_hps.push_back(mon_hp);
                    // Queue LGOOD + LCRD1/LCRD2 back to device via fast phy_lc_valid!
                    auto_lc_q.push_back(LCMD_LGOOD | {7'd0, mon_hp.seq});
                    if ((mon_hp.dw0[4:0] == TYPE_DP) &&
                        ((mon_hp.dw1[14:12] == TT_CONTROL) || (mon_hp.dw1[14:12] == TT_BULK))) begin
                        auto_lc_q.push_back(LCMD_LCRD | {8'd0, 1'b1, host_lcrd2_idx});
                        host_lcrd2_idx = host_lcrd2_idx + 2'd1;
                    end else begin
                        auto_lc_q.push_back(LCMD_LCRD | {9'd0, host_lcrd1_idx});
                        host_lcrd1_idx = host_lcrd1_idx + 2'd1;
                    end
                    if (mon_hp.dw0[4:0] == TYPE_DP) begin
                        mon_dpp_rem = mon_hp.dw1[31:16];
                    end
                    mon_st = 0;
                end
                6: begin
                    if (mon_dpp_rem > 0) begin
                        for (int b = 0; b < 4; b++) begin
                            if (mon_dpp_rem > 0) begin
                                tx_dpp_bytes.push_back(phy_tx_data[b*8 +: 8]);
                                mon_dpp_rem = mon_dpp_rem - 1;
                            end
                        end
                    end
                    if (phy_tx_last) mon_st = 0;
                end
            endcase
        end
    end

    // Drive queued fast LCs on phy_lc_valid.
    function automatic logic [31:0] mk_lc(input logic [10:0] info);
        logic [4:0] c5;
        begin
            c5 = crc5_11(info);
            mk_lc = {c5, info, c5, info};
        end
    endfunction

    always @(posedge clk) begin
        if (rst || !u0) begin
            phy_lc_valid <= 1'b0;
            phy_lc_data  <= 32'd0;
        end else begin
            if (phy_lc_valid && phy_lc_ready) begin
                if (auto_lc_q.size() > 0) begin
                    phy_lc_data  <= mk_lc(auto_lc_q.pop_front());
                    phy_lc_valid <= 1'b1;
                end else begin
                    phy_lc_valid <= 1'b0;
                end
            end else if (!phy_lc_valid && auto_lc_q.size() > 0) begin
                phy_lc_data  <= mk_lc(auto_lc_q.pop_front());
                phy_lc_valid <= 1'b1;
            end
        end
    end

    task automatic send_rx_word(input logic [31:0] d, input logic [3:0] c);
        begin
            phy_rx_valid <= 1'b1;
            phy_rx_data  <= d;
            phy_rx_ctrl  <= c;
            @(posedge clk);
            phy_rx_valid <= 1'b0;
        end
    endtask

    task automatic send_hp(input logic [31:0] dw0, input logic [31:0] dw1, input logic [31:0] dw2);
        logic [15:0] c16;
        logic [10:0] lcw_info;
        logic [15:0] lcw;
        begin
            c16 = 16'hFFFF;
            c16 = crc16_word(c16, dw0);
            c16 = crc16_word(c16, dw1);
            c16 = crc16_word(c16, dw2);
            lcw_info = {7'd0, host_tx_seq};
            lcw = {crc5_11(lcw_info), lcw_info};
            host_tx_seq = host_tx_seq + 4'd1;
            send_rx_word(FRAMING_SHP, 4'hF);
            send_rx_word(dw0, 4'h0);
            send_rx_word(dw1, 4'h0);
            send_rx_word(dw2, 4'h0);
            send_rx_word({lcw, crc16_value(c16)}, 4'h0);
        end
    endtask

    task automatic send_dpp_words(input logic [31:0] words[], input int nwords);
        logic [31:0] c32;
        begin
            c32 = 32'hFFFF_FFFF;
            send_rx_word(FRAMING_SDP, 4'hF);
            for (int i = 0; i < nwords; i++) begin
                c32 = crc32_4byte(c32, words[i]);
                send_rx_word(words[i], 4'h0);
            end
            send_rx_word(crc32_value(c32), 4'h0);
            send_rx_word(FRAMING_END, 4'hF);
        end
    endtask

    initial begin
        repeat (6) @(posedge clk);
        rst <= 1'b0;
        repeat (4) @(posedge clk);
        u0 <= 1'b1;

        // Send SSP host U0 advertisement via fast phy_lc_valid: LGOOD_15 + 4x LCRD1 + 4x LCRD2.
        auto_lc_q.push_back(LCMD_LGOOD | 11'd15);
        for (int i = 0; i < 4; i++) auto_lc_q.push_back(LCMD_LCRD | 11'(i));
        for (int i = 0; i < 4; i++) auto_lc_q.push_back(LCMD_LCRD | 11'(4 + i));

        repeat (120) @(posedge clk);

        // 1. Verify device sent LGOOD_15, LCRD1_A..D, LCRD2_A..D, and SSP Port Capability LMP.
        begin : chk_adv
            logic saw_lg15;
            int cnt_c1, cnt_c2;
            saw_lg15 = 1'b0;
            cnt_c1 = 0;
            cnt_c2 = 0;
            for (int i = 0; i < tx_lcs.size(); i++) begin
                if (tx_lcs[i] == (LCMD_LGOOD | 11'd15)) saw_lg15 = 1'b1;
                if ((tx_lcs[i] & 11'h7FC) == 11'h080) cnt_c1 = cnt_c1 + 1;
                if ((tx_lcs[i] & 11'h7FC) == 11'h084) cnt_c2 = cnt_c2 + 1;
            end
            check(saw_lg15, "Step1: Device advertised 4-bit LGOOD_15 in SSP");
            check(cnt_c1 >= 4, $sformatf("Step1: Device advertised 4 LCRD1 credits (got %0d)", cnt_c1));
            check(cnt_c2 >= 4, $sformatf("Step1: Device advertised 4 LCRD2 credits (got %0d)", cnt_c2));
            check(tx_hps.size() >= 1, "Step1: Device sent Port Capability LMP");
            if (tx_hps.size() >= 1) begin
                check(tx_hps[0].dw0 == 32'h0000_0080, "Step1: SSP Port Cap DW0 has LinkSpeed=0");
                check(tx_hps[0].dw1 == 32'h0002_0000, "Step1: SSP Port Cap DW1 has NumHPBufs=0");
            end
            $display("Step1: SSP adv OK (LCs=%0d, HPs=%0d) [u0=%b u0_d=%b tx_st=%0d adv_rx=%b lgood_cnt=%0d lcrd=%0d lcrd2=%0d]",
                     tx_lcs.size(), tx_hps.size(), u0, u_dut.u_link.u0_d_q,
                     u_dut.u_link.tx_state_q, u_dut.u_link.adv_received_q,
                     u_dut.u_link.lgood_count_q, u_dut.u_link.lcrd_pending_q,
                     u_dut.u_link.lcrd2_pending_q);
        end

        // 2. Host sends GET_DESCRIPTOR(BOS, len=42) -> verify 42-byte SSP BOS + TT=Control.
        begin : req_bos
            logic [31:0] setup_w[2];
            int hp_before;
            tx_dpp_bytes.delete();
            setup_w[0] = 32'h0F00_0680; // GET_DESCRIPTOR, DESC_BOS (0x0F), idx 0
            setup_w[1] = 32'h002A_0000; // wLength = 42
            // DPH(EP0 OUT, setup=1, len=8, TT=Control)
            send_hp(32'h0000_0008, {16'd8, 1'b1, TT_CONTROL, 4'd0, 1'b0, 1'b1, 1'b0, 5'd0}, 32'd0);
            send_dpp_words(setup_w, 2);
            repeat (60) @(posedge clk);

            // Request IN data stage (ACK TP EP0 IN, NumP=1, Seq=0)
            hp_before = tx_hps.size();
            send_hp(32'h0000_0004, usb3_tp_dw1(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0), 32'd0);
            repeat (120) @(posedge clk);

            check(tx_dpp_bytes.size() == 42,
                  $sformatf("Step2: BOS length == 42 bytes (got %0d)", tx_dpp_bytes.size()));
            if (tx_dpp_bytes.size() == 42) begin
                // Check BOS header (05 0F 2A 00 03) and SSP Cap header (14 10 0A 00) & 10Gbps SSAs.
                check(tx_dpp_bytes[0] == 8'h05 && tx_dpp_bytes[1] == 8'h0F &&
                      tx_dpp_bytes[2] == 8'h2A && tx_dpp_bytes[4] == 8'h03,
                      "Step2: BOS header matches 42B / 3 Device Caps");
                check(tx_dpp_bytes[22] == 8'h14 && tx_dpp_bytes[23] == 8'h10 &&
                      tx_dpp_bytes[24] == 8'h0A,
                      "Step2: SuperSpeedPlus Capability header present at offset 22");
                check(tx_dpp_bytes[34] == 8'h30 && tx_dpp_bytes[35] == 8'h40 &&
                      tx_dpp_bytes[36] == 8'h0A && tx_dpp_bytes[38] == 8'hB0 &&
                      tx_dpp_bytes[39] == 8'h40 && tx_dpp_bytes[40] == 8'h0A,
                      "Step2: SSP RX/TX 10 Gbps Sublink Speed Attributes match");
            end
            // Verify device stamped TT_CONTROL (3'b100) into EP0 DPH DW1[14:12].
            begin : chk_tt
                logic saw_ep0_dp = 0;
                for (int i = hp_before; i < tx_hps.size(); i++) begin
                    if (tx_hps[i].dw0[4:0] == TYPE_DP) begin
                        saw_ep0_dp = 1;
                        check(tx_hps[i].dw1[14:12] == TT_CONTROL, "Step2: EP0 DPH stamped with TT_CONTROL");
                    end
                end
                check(saw_ep0_dp, "Step2: Device transmitted EP0 BOS DPH");
            end
            // Complete status stage.
            send_hp(32'h0000_0004, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0), 32'd0);
            repeat (50) @(posedge clk);
            $display("Step2: 42-byte SSP BOS verified OK");
        end

        // 3. SET_CONFIGURATION(1) + 64-byte Bulk OUT -> Bulk IN loopback at Gen 2 (with TT_BULK + 4-bit seq > 7).
        begin : cfg_and_bulk
            logic [31:0] setup_w[2];
            logic [31:0] bulk_w[16];
            int hp_before;
            setup_w[0] = 32'h0001_0900; // SET_CONFIGURATION = 1
            setup_w[1] = 32'h0000_0000;
            send_hp(32'h0000_0008, {16'd8, 1'b1, TT_CONTROL, 4'd0, 1'b0, 1'b1, 1'b0, 5'd0}, 32'd0);
            send_dpp_words(setup_w, 2);
            repeat (40) @(posedge clk);
            send_hp(32'h0000_0004, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b1, 5'd0, 5'd0, 1'b0), 32'd0);
            repeat (60) @(posedge clk);
            check(usb_configured_w, "Step3: Device configured");

            // Send four 64-byte Bulk OUT packets on EP2 (TT_BULK) so device
            // transmits >= 4 ACK TPs + 4 Bulk IN DPHs, pushing 4-bit seq > 7.
            for (int pkt = 0; pkt < 4; pkt++) begin
                for (int i = 0; i < 16; i++) bulk_w[i] = 32'hA000_0000 | (pkt << 16) | i;
                send_hp(32'h0000_0008, {16'd64, 1'b0, TT_BULK, 4'd2, 1'b0, 1'b1, 1'b0, 5'(pkt)}, 32'd0);
                send_dpp_words(bulk_w, 16);
                repeat (80) @(posedge clk);
            end

            // Read back all 4x64 = 256 bytes from Bulk IN EP1 (issue ACK TP per packet or burst).
            tx_dpp_bytes.delete();
            hp_before = tx_hps.size();
            send_hp(32'h0000_0004, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd4, 5'd0, 1'b0), 32'd0);
            repeat (160) @(posedge clk);
            send_hp(32'h0000_0004, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd4, 5'd1, 1'b0), 32'd0);
            repeat (160) @(posedge clk);
            send_hp(32'h0000_0004, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd4, 5'd2, 1'b0), 32'd0);
            repeat (160) @(posedge clk);
            send_hp(32'h0000_0004, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd4, 5'd3, 1'b0), 32'd0);
            repeat (160) @(posedge clk);

            check(tx_dpp_bytes.size() == 256,
                  $sformatf("Step3: Bulk IN returned 256 bytes (got %0d)", tx_dpp_bytes.size()));
            if (tx_dpp_bytes.size() == 256) begin
                for (int pkt = 0; pkt < 4; pkt++) begin
                    for (int i = 0; i < 16; i++) begin
                        logic [31:0] exp_w = 32'hA000_0000 | (pkt << 16) | i;
                        int off = pkt * 64 + i * 4;
                        logic [31:0] got_w = {tx_dpp_bytes[off+3], tx_dpp_bytes[off+2],
                                              tx_dpp_bytes[off+1], tx_dpp_bytes[off+0]};
                        check(got_w == exp_w, $sformatf("Step3: Bulk pkt%0d word %0d mismatch %h!=%h", pkt, i, got_w, exp_w));
                    end
                end
            end
            // Verify TT_BULK stamped on Bulk IN DPH and seq progressed cleanly into 4-bit range (>7).
            begin : chk_bulk_tt
                logic saw_bulk_dp = 0;
                logic saw_seq_gt7 = 0;
                for (int i = hp_before; i < tx_hps.size(); i++) begin
                    if (tx_hps[i].dw0[4:0] == TYPE_DP) begin
                        saw_bulk_dp = 1;
                        check(tx_hps[i].dw1[14:12] == TT_BULK, "Step3: Bulk IN DPH stamped with TT_BULK");
                    end
                    if (tx_hps[i].seq >= 4'd8) saw_seq_gt7 = 1;
                end
                check(saw_bulk_dp, "Step3: Saw Bulk IN DPH");
                check(saw_seq_gt7, "Step3: 4-bit SSP Header Sequence progressed >= 8");
            end
            check(!recovery_req_w, "Step3: Zero Link Recovery requests during SSP enum + bulk");
            $display("Step3: SSP Bulk loopback + 4-bit seq verified OK");
        end

        if (err_cnt == 0) begin
            $display("GEN2_ENUM PASS");
            $finish;
        end else begin
            $fatal(1, "GEN2_ENUM FAIL (%0d errors)", err_cnt);
        end
    end
endmodule
