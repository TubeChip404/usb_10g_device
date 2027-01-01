//==============================================================================
// Module Name  : tb_usb3_cdc
// Description  : Directed verification of standalone USB3 CDC-ACM serial port
//                with internal FPGA loopback:
//                - Standalone CDC-ACM descriptors (02/02/01, PID 0x605C, 85B CFG)
//                - CDC-ACM EP0 class requests on IF0 (GET/SET_LINE_CODING,
//                  SET_CONTROL_LINE_STATE, SEND_BREAK)
//                - EP3 Interrupt IN NRDY response
//                - EP2 Bulk OUT -> FPGA FIFO -> EP1 Bulk IN loopback (1B, 7B,
//                  1024B + automatic ZLP, and 2x1024B burst + ZLP)
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module tb_usb3_cdc;
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    logic clk = 1'b0;
    always #4 clk = ~clk;

    logic rst = 1'b1;
    logic link_reset = 1'b0;
    logic u0 = 1'b0;

    logic        phy_rx_valid = 1'b0;
    logic [31:0] phy_rx_data  = 32'h0;
    logic [3:0]  phy_rx_ctrl  = 4'h0;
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
    wire         cdc_dtr_w, cdc_rts_w;
    wire         usb_configured_w, recovery_req_w;

    usb3_bulk_loopback #(.DATA_WIDTH(32), .KEEP_WIDTH(4), .FIFO_DEPTH(1024)) u_bulk_lb (
        .clk(clk), .rst(rst),
        .s_axis_tvalid(bulk_out_valid), .s_axis_tready(bulk_out_ready),
        .s_axis_tdata(bulk_out_data), .s_axis_tkeep(bulk_out_keep), .s_axis_tlast(bulk_out_last),
        .m_axis_tvalid(bulk_in_valid), .m_axis_tready(bulk_in_ready),
        .m_axis_tdata(bulk_in_data), .m_axis_tkeep(bulk_in_keep), .m_axis_tlast(bulk_in_last)
    );

    usb3_device_core #(
        .WITH_LPM            (1'b0),
        .MAX_BURST           (16),
        .BULK_IN_IDLE_CYCLES (32),
        .ENABLE_CDC          (1'b1),
        .CDC_ZLP_IDLE_CYCLES (320)
    ) u_dut (
        .clk(clk), .rst(rst), .link_reset(link_reset), .u0(u0),
        .gen2_active(1'b0),
        .phy_rx_valid(phy_rx_valid), .phy_rx_data(phy_rx_data), .phy_rx_ctrl(phy_rx_ctrl),
        .phy_lc_valid(1'b0), .phy_lc_ready(), .phy_lc_data(32'd0),
        .phy_tx_valid(phy_tx_valid), .phy_tx_ready(1'b1),
        .phy_tx_data(phy_tx_data), .phy_tx_ctrl(phy_tx_ctrl),
        .phy_tx_first(phy_tx_first), .phy_tx_last(phy_tx_last),
        .bulk_out_valid(bulk_out_valid), .bulk_out_ready(bulk_out_ready),
        .bulk_out_data(bulk_out_data), .bulk_out_keep(bulk_out_keep), .bulk_out_last(bulk_out_last),
        .bulk_in_valid(bulk_in_valid), .bulk_in_ready(bulk_in_ready),
        .bulk_in_data(bulk_in_data), .bulk_in_keep(bulk_in_keep), .bulk_in_last(bulk_in_last),
        .bulk_in_flush(1'b0),
        .ep0_req_setup(ep0_req_setup_w), .ep0_req_valid(ep0_req_valid_w),
        .ep0_req_type(ep0_req_type_w), .ep0_req_request(ep0_req_request_w),
        .ep0_req_value(ep0_req_value_w), .ep0_req_index(ep0_req_index_w),
        .ep0_req_length(ep0_req_length_w), .ep0_req_stall(ep0_req_stall_w),
        .ep0_req_in_valid(ep0_req_in_valid_w), .ep0_req_in_ready(ep0_req_in_ready_w),
        .ep0_req_in_data(ep0_req_in_data_w), .ep0_req_in_be(ep0_req_in_be_w),
        .ep0_req_in_last(ep0_req_in_last_w),
        .ep0_req_out_valid(ep0_req_out_valid_w), .ep0_req_out_data(ep0_req_out_data_w),
        .ep0_req_out_be(ep0_req_out_be_w), .ep0_req_out_last(ep0_req_out_last_w),
        .ep0_req_done(ep0_req_done_w),
        .link_activity(), .recovery_req(recovery_req_w), .usb_configured(usb_configured_w),
        .lgo_u1(), .lgo_u2(), .lgo_u3(), .lpma(), .tx_pending(),
        .u2_timeout(), .remote_wakeup_req(), .u1_enable(), .u2_enable()
    );

    usb3_ep0_handler #(.ENABLE_CDC(1'b1)) u_ep0_handler (
        .clk(clk), .rst(rst),
        .req_setup(ep0_req_setup_w), .req_valid(ep0_req_valid_w),
        .req_type(ep0_req_type_w), .req_request(ep0_req_request_w),
        .req_value(ep0_req_value_w), .req_index(ep0_req_index_w),
        .req_length(ep0_req_length_w), .req_stall(ep0_req_stall_w),
        .req_done(ep0_req_done_w),
        .req_in_ready(ep0_req_in_ready_w), .req_in_valid(ep0_req_in_valid_w),
        .req_in_data(ep0_req_in_data_w), .req_in_be(ep0_req_in_be_w),
        .req_in_last(ep0_req_in_last_w),
        .req_out_valid(ep0_req_out_valid_w), .req_out_data(ep0_req_out_data_w),
        .req_out_be(ep0_req_out_be_w), .req_out_last(ep0_req_out_last_w),
        .cdc_dtr(cdc_dtr_w), .cdc_rts(cdc_rts_w)
    );

    int errors = 0;
    task automatic check(input logic cond, input string msg);
        if (!cond) begin
            $display("[FAIL] %s", msg);
            errors = errors + 1;
        end
    endtask

    // Device TX monitor.
    int rx_st = 0;
    logic [31:0] dw0, dw1, dw2, dw3;
    logic [2:0]  lgood_q [0:63];
    int          lgood_wr = 0, lgood_rd = 0;
    int          dev_hp_cnt = 0, host_lcrd_sent = 0;
    logic [1:0]  host_lcrd_idx = 2'd0;
    logic [2:0]  host_seq = 3'd0;

    int          last_tp_cnt = 0;
    logic [3:0]  last_tp_sub = 4'd0;
    logic [3:0]  last_tp_ept = 4'd0;
    logic        last_tp_dir = 1'b0;
    logic [4:0]  last_tp_nump = 5'd0;
    logic [4:0]  last_tp_seq = 5'd0;

    int          ep3_nrdy_cnt = 0;
    int          ep1_nrdy_cnt = 0;
    int          ep1_erdy_cnt = 0;

    int          dph_cnt = 0;
    logic [3:0]  dph_ept = 4'd0;
    logic        dph_dir = 1'b0;
    logic [15:0] dph_len = 16'd0;
    logic [4:0]  dph_seq = 5'd0;
    logic [31:0] dpp_words [0:260];
    int          dpp_widx = 0;
    int          dpp_done_cnt = 0;

    always @(posedge clk) begin
        if (rst) begin
            rx_st <= 0;
        end else if (phy_tx_valid) begin
            case (rx_st)
                0: begin
                    if (phy_tx_ctrl == 4'hF && phy_tx_data == FRAMING_SHP) rx_st <= 1;
                    else if (phy_tx_ctrl == 4'hF && phy_tx_data == FRAMING_SLC) rx_st <= 5;
                    else if (phy_tx_ctrl == 4'hF && phy_tx_data == FRAMING_SDP) begin
                        dpp_widx <= 0;
                        rx_st <= 6;
                    end
                end
                1: begin dw0 <= phy_tx_data; rx_st <= 2; end
                2: begin dw1 <= phy_tx_data; rx_st <= 3; end
                3: begin dw2 <= phy_tx_data; rx_st <= 4; end
                4: begin
                    dw3 <= phy_tx_data;
                    rx_st <= 0;
                    lgood_q[lgood_wr & 63] <= phy_tx_data[18:16];
                    lgood_wr <= lgood_wr + 1;
                    dev_hp_cnt <= dev_hp_cnt + 1;
                    if (dw0[4:0] == TYPE_TP) begin
                        last_tp_cnt  <= last_tp_cnt + 1;
                        last_tp_sub  <= dw1[3:0];
                        last_tp_ept  <= dw1[11:8];
                        last_tp_dir  <= dw1[7];
                        last_tp_nump <= dw1[20:16];
                        last_tp_seq  <= dw1[25:21];
                        if (dw1[11:8] == 4'd3 && dw1[7] && dw1[3:0] == TP_SUB_NRDY)
                            ep3_nrdy_cnt <= ep3_nrdy_cnt + 1;
                        if (dw1[11:8] == 4'd1 && dw1[7] && dw1[3:0] == TP_SUB_NRDY)
                            ep1_nrdy_cnt <= ep1_nrdy_cnt + 1;
                        if (dw1[11:8] == 4'd1 && dw1[7] && dw1[3:0] == TP_SUB_ERDY)
                            ep1_erdy_cnt <= ep1_erdy_cnt + 1;
                    end else if (dw0[4:0] == TYPE_DP) begin
                        dph_cnt <= dph_cnt + 1;
                        dph_ept <= dw1[11:8];
                        dph_dir <= dw1[7];
                        dph_len <= dw1[31:16];
                        dph_seq <= dw1[4:0];
                    end
                end
                5: rx_st <= 0;
                6: begin
                    if (phy_tx_ctrl == 4'h0) begin
                        if (dpp_widx < 260) dpp_words[dpp_widx] <= phy_tx_data;
                        dpp_widx <= dpp_widx + 1;
                    end else begin
                        if (dpp_widx < 260) dpp_words[dpp_widx] <= phy_tx_data;
                        dpp_widx <= dpp_widx + 1;
                        if (phy_tx_ctrl == 4'hF && phy_tx_data == FRAMING_END) begin
                            dpp_done_cnt <= dpp_done_cnt + 1;
                            rx_st <= 0;
                        end else if (phy_tx_ctrl[3] && phy_tx_data[31:24] == SYM_EPF) begin
                            dpp_done_cnt <= dpp_done_cnt + 1;
                            rx_st <= 0;
                        end else if (phy_tx_ctrl[2] && phy_tx_data[23:16] == SYM_EPF) begin
                            dpp_done_cnt <= dpp_done_cnt + 1;
                            rx_st <= 0;
                        end else if (phy_tx_ctrl[1] && phy_tx_data[15:8] == SYM_EPF) begin
                            dpp_done_cnt <= dpp_done_cnt + 1;
                            rx_st <= 0;
                        end else if (phy_tx_ctrl[0] && phy_tx_data[7:0] == SYM_EPF) begin
                            dpp_done_cnt <= dpp_done_cnt + 1;
                            rx_st <= 0;
                        end
                    end
                end
            endcase
        end
    end

    task automatic send_word(input logic [31:0] d, input logic [3:0] c);
        @(negedge clk);
        phy_rx_valid = 1'b1; phy_rx_data = d; phy_rx_ctrl = c;
        @(posedge clk);
        @(negedge clk);
        phy_rx_valid = 1'b0; phy_rx_data = 32'h0; phy_rx_ctrl = 4'h0;
    endtask

    task automatic send_lc(input logic [10:0] info);
        logic [4:0] c5;
        c5 = crc5_11(info);
        send_word(FRAMING_SLC, 4'hF);
        send_word({c5, info, c5, info}, 4'h0);
    endtask

    task automatic ack_device_hps();
        logic [2:0] s;
        while (lgood_rd < lgood_wr) begin
            s = lgood_q[lgood_rd & 63];
            lgood_rd = lgood_rd + 1;
            send_lc(LCMD_LGOOD | {8'd0, s});
        end
        while (host_lcrd_sent < dev_hp_cnt) begin
            host_lcrd_sent = host_lcrd_sent + 1;
            send_lc(LCMD_LCRD | {9'd0, host_lcrd_idx});
            host_lcrd_idx = host_lcrd_idx + 2'd1;
        end
    endtask

    task automatic pump(input int n);
        int i;
        for (i = 0; i < n; i = i + 1) begin
            @(posedge clk);
            if ((i & 7) == 7) ack_device_hps();
        end
        ack_device_hps();
    endtask

    task automatic send_hp(input logic [31:0] w0, input logic [31:0] w1, input logic [31:0] w2);
        logic [15:0] c16;
        logic [10:0] lcw;
        logic [4:0]  c5;
        c16 = crc16_word(16'hFFFF, w0);
        c16 = crc16_word(c16, w1);
        c16 = crc16_word(c16, w2);
        lcw = {8'd0, host_seq};
        c5  = crc5_11(lcw);
        send_word(FRAMING_SHP, 4'hF);
        send_word(w0, 4'h0);
        send_word(w1, 4'h0);
        send_word(w2, 4'h0);
        send_word({c5, lcw, crc16_value(c16)}, 4'h0);
        host_seq = host_seq + 3'd1;
    endtask

    task automatic send_dpp_bytes(input int nbytes, input logic [7:0] base_byte);
        logic [31:0] crc, w, cval;
        int full_w, rem, i;
        crc = 32'hFFFF_FFFF;
        send_word(FRAMING_SDP, 4'hF);
        full_w = nbytes / 4;
        rem    = nbytes % 4;
        for (i = 0; i < full_w; i = i + 1) begin
            w = {8'(base_byte + i*4 + 3), 8'(base_byte + i*4 + 2),
                 8'(base_byte + i*4 + 1), 8'(base_byte + i*4 + 0)};
            crc = crc32_4byte(crc, w);
            send_word(w, 4'h0);
        end
        if (rem == 0) begin
            send_word(crc32_value(crc), 4'h0);
            send_word(FRAMING_END, 4'hF);
        end else if (rem == 1) begin
            w = {24'h0, 8'(base_byte + full_w*4)};
            crc = crc32_1byte(crc, w);
            cval = crc32_value(crc);
            send_word({cval[23:0], w[7:0]}, 4'h0);
            send_word({SYM_END, SYM_END, SYM_END, cval[31:24]}, 4'b1110);
            send_word({24'h0, SYM_EPF}, 4'b0001);
        end else if (rem == 2) begin
            w = {16'h0, 8'(base_byte + full_w*4 + 1), 8'(base_byte + full_w*4)};
            crc = crc32_2byte(crc, w);
            cval = crc32_value(crc);
            send_word({cval[15:0], w[15:0]}, 4'h0);
            send_word({SYM_END, SYM_END, cval[31:16]}, 4'b1100);
            send_word({16'h0, SYM_EPF, SYM_END}, 4'b0011);
        end else begin
            w = {8'h0, 8'(base_byte + full_w*4 + 2), 8'(base_byte + full_w*4 + 1), 8'(base_byte + full_w*4)};
            crc = crc32_3byte(crc, w);
            cval = crc32_value(crc);
            send_word({cval[7:0], w[23:0]}, 4'h0);
            send_word({SYM_END, cval[31:8]}, 4'b1000);
            send_word({8'h0, SYM_EPF, SYM_END, SYM_END}, 4'b0111);
        end
    endtask

    task automatic send_setup(input logic [31:0] s0, input logic [31:0] s1);
        logic [31:0] crc;
        send_hp({7'd0, 20'd0, TYPE_DP}, usb3_dph_dw1(5'd0, 4'd0, 1'b0, 16'd8, 1'b0, 1'b1), 32'd0);
        crc = crc32_4byte(32'hFFFF_FFFF, s0);
        crc = crc32_4byte(crc, s1);
        send_word(FRAMING_SDP, 4'hF);
        send_word(s0, 4'h0);
        send_word(s1, 4'h0);
        send_word(crc32_value(crc), 4'h0);
        send_word(FRAMING_END, 4'hF);
    endtask

    task automatic send_ep0_out7(input logic [31:0] w0, input logic [23:0] w1);
        logic [31:0] crc, cval;
        send_hp({7'd0, 20'd0, TYPE_DP}, usb3_dph_dw1(5'd1, 4'd0, 1'b0, 16'd7, 1'b0, 1'b0), 32'd0);
        crc = crc32_4byte(32'hFFFF_FFFF, w0);
        crc = crc32_3byte(crc, {8'h0, w1});
        cval = crc32_value(crc);
        send_word(FRAMING_SDP, 4'hF);
        send_word(w0, 4'h0);
        send_word({cval[7:0], w1}, 4'h0);
        send_word({SYM_END, cval[31:8]}, 4'b1000);
        send_word({8'h0, SYM_EPF, SYM_END, SYM_END}, 4'b0111);
    endtask

    initial begin
        int d0, t0;
        repeat (5) @(negedge clk);
        rst = 1'b0;
        repeat (5) @(negedge clk);
        u0 = 1'b1;

        // U0 Link Advertisement
        send_lc(LCMD_LGOOD | 11'd7);
        send_lc(LCMD_LCRD  | 11'd0);
        send_lc(LCMD_LCRD  | 11'd1);
        send_lc(LCMD_LCRD  | 11'd2);
        send_lc(LCMD_LCRD  | 11'd3);
        pump(40);

        // 1. GET_DESCRIPTOR(Device, 18B)
        d0 = dpp_done_cnt;
        send_setup(32'h0100_0680, 32'h0012_0000);
        pump(40);
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0), 32'd0);
        pump(60);
        check(dpp_done_cnt == d0 + 1, "Device descriptor received");
        check(dph_len == 16'd18, "Device descriptor length 18");
        check(dpp_words[1] == 32'h0901_0202, "Device class 02/02/01 (CDC-ACM)");
        check(dpp_words[2] == 32'h605c_1d50, "Standalone CDC VID=1D50 PID=605C");
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0), 32'd0);
        pump(30);

        // 2. GET_DESCRIPTOR(Config, 85B)
        d0 = dpp_done_cnt;
        send_setup(32'h0200_0680, 32'h0055_0000);
        pump(40);
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0), 32'd0);
        pump(120);
        check(dpp_done_cnt == d0 + 1, "CDC Config descriptor received");
        check(dph_len == 16'd85, "CDC Config descriptor length 85");
        check(dpp_words[0] == 32'h0055_0209, "Config header wTotalLength=85");
        check(dpp_words[1][7:0] == 8'd2, "Config bNumInterfaces=2");
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0), 32'd0);
        pump(30);

        // 3. SET_CONFIGURATION(1)
        send_setup(32'h0001_0900, 32'h0000_0000);
        pump(40);
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0), 32'd0);
        pump(40);
        check(usb_configured_w == 1'b1, "Device configured");

        // 4. CDC GET_LINE_CODING (default 115200 8N1)
        d0 = dpp_done_cnt;
        send_setup(32'h0000_21A1, 32'h0007_0000);
        pump(40);
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0), 32'd0);
        pump(60);
        check(dpp_done_cnt == d0 + 1, "GET_LINE_CODING default DPP received");
        check(dph_len == 16'd7, "GET_LINE_CODING length 7");
        check(dpp_words[0] == 32'h0001_C200, "Default baud 115200");
        check(dpp_words[1][23:0] == 24'h08_00_00, "Default 8N1");
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0), 32'd0);
        pump(30);

        // 5. CDC SET_LINE_CODING (921600 8N1) + readback via GET_LINE_CODING
        send_setup(32'h0000_2021, 32'h0007_0000);
        pump(40);
        send_ep0_out7(32'h000E_1000, 24'h08_00_00);
        pump(50);
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0), 32'd0);
        pump(40);
        d0 = dpp_done_cnt;
        send_setup(32'h0000_21A1, 32'h0007_0000);
        pump(40);
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd0, 1'b1, 5'd1, 5'd0, 1'b0), 32'd0);
        pump(60);
        check(dpp_done_cnt == d0 + 1, "GET_LINE_CODING after SET received");
        check(dpp_words[0] == 32'h000E_1000, "Updated baud 921600");
        check(dpp_words[1][23:0] == 24'h08_00_00, "Updated 8N1");
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0), 32'd0);
        pump(30);

        // 6. CDC SET_CONTROL_LINE_STATE (DTR=1, RTS=1)
        send_setup(32'h0003_2221, 32'h0000_0000);
        pump(40);
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_STATUS, 4'd0, 1'b0, 5'd0, 5'd0, 1'b0), 32'd0);
        pump(30);
        check(cdc_dtr_w == 1'b1 && cdc_rts_w == 1'b1, "DTR/RTS latched");

        // 7. EP3 Interrupt IN poll -> must reply NRDY
        t0 = ep3_nrdy_cnt;
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd3, 1'b1, 5'd1, 5'd0, 1'b0), 32'd0);
        pump(40);
        check(ep3_nrdy_cnt == t0 + 1, "EP3 Interrupt IN replied NRDY");

        // 8. CDC Loopback Test A: 1-byte packet (0x41 'A') on EP2 OUT -> EP1 IN
        t0 = ep1_nrdy_cnt;
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd0, 1'b0), 32'd0);
        pump(40);
        check(ep1_nrdy_cnt == t0 + 1, "EP1 IN initially replies NRDY");

        t0 = ep1_erdy_cnt;
        send_hp({7'd0, 20'd0, TYPE_DP}, usb3_dph_dw1(5'd0, 4'd2, 1'b0, 16'd1, 1'b0, 1'b0), 32'd0);
        send_dpp_bytes(1, 8'h41);
        pump(80);
        check(ep1_erdy_cnt == t0 + 1, "EP1 IN sent ERDY after 1B CDC OUT");
        d0 = dpp_done_cnt;
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd0, 1'b0), 32'd0);
        pump(60);
        check(dpp_done_cnt == d0 + 1, "EP1 IN returned 1B loopback DPP");
        check(dph_ept == 4'd1 && dph_len == 16'd1, "EP1 IN 1B header ok");
        check(dpp_words[0][7:0] == 8'h41, "EP1 IN 1B payload == 0x41");
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd1, 1'b0), 32'd0);
        pump(40);

        // 9. CDC Loopback Test B: 7-byte non-aligned string on EP2 OUT -> EP1 IN
        send_hp({7'd0, 20'd0, TYPE_DP}, usb3_dph_dw1(5'd1, 4'd2, 1'b0, 16'd7, 1'b0, 1'b0), 32'd0);
        send_dpp_bytes(7, 8'h30);
        pump(80);
        d0 = dpp_done_cnt;
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd1, 1'b0), 32'd0);
        pump(60);
        check(dpp_done_cnt == d0 + 1, "EP1 IN returned 7B loopback DPP");
        check(dph_ept == 4'd1 && dph_len == 16'd7, "EP1 IN 7B header ok");
        check(dpp_words[0] == 32'h3332_3130, "EP1 IN 7B word0 ok");
        check(dpp_words[1][23:0] == 24'h36_35_34, "EP1 IN 7B word1 ok");
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd2, 1'b0), 32'd0);
        pump(40);

        // 10. CDC Loopback Test C: Exact 1024B packet on EP2 OUT -> EP1 IN 1024B + automatic ZLP!
        send_hp({7'd0, 20'd0, TYPE_DP}, usb3_dph_dw1(5'd2, 4'd2, 1'b0, 16'd1024, 1'b0, 1'b0), 32'd0);
        send_dpp_bytes(1024, 8'h10);
        pump(700);
        d0 = dpp_done_cnt;
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd2, 1'b0), 32'd0);
        pump(400);
        check(dpp_done_cnt >= d0 + 1, "EP1 IN returned 1024B loopback DPP");
        check(dph_ept == 4'd1 && (dph_len == 16'd1024 || dph_len == 16'd0), "EP1 IN 1024B/ZLP header");
        // Acknowledge 1024B packet (seq 2 -> next 3) and wait for auto-ZLP if not yet sent
        if (dpp_done_cnt == d0 + 1) begin
            send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd3, 1'b0), 32'd0);
            pump(200);
        end
        check(dpp_done_cnt == d0 + 2 && dph_ept == 4'd1 && dph_len == 16'd0,
              "EP1 IN auto-flushed 0-byte ZLP after 1024B packet");
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd4, 1'b0), 32'd0);
        pump(40);

        // 11. CDC Loopback Test D: Back-to-back 2x1024B burst -> 2x1024B + auto-ZLP
        send_hp({7'd0, 20'd0, TYPE_DP}, usb3_dph_dw1(5'd3, 4'd2, 1'b0, 16'd1024, 1'b0, 1'b0), 32'd0);
        send_dpp_bytes(1024, 8'hA0);
        send_hp({7'd0, 20'd0, TYPE_DP}, usb3_dph_dw1(5'd4, 4'd2, 1'b0, 16'd1024, 1'b0, 1'b0), 32'd0);
        send_dpp_bytes(1024, 8'hB0);
        pump(1000);
        d0 = dpp_done_cnt;
        send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd4, 1'b0), 32'd0);
        pump(800);
        check(dpp_done_cnt >= d0 + 2, "EP1 IN returned 2x1024B burst DPPs");
        if (dpp_done_cnt == d0 + 2) begin
            send_hp({7'd0, 20'd0, TYPE_TP}, usb3_tp_dw1(TP_SUB_ACK, 4'd1, 1'b1, 5'd16, 5'd6, 1'b0), 32'd0);
            pump(200);
        end
        check(dpp_done_cnt == d0 + 3 && dph_ept == 4'd1 && dph_len == 16'd0,
              "EP1 IN auto-flushed ZLP after 2x1024B burst");

        check(recovery_req_w == 1'b0, "No link recovery requested");

        if (errors == 0)
            $display("CDC PASS");
        else
            $display("CDC FAIL errors=%0d", errors);
        $finish;
    end
endmodule

`default_nettype wire
