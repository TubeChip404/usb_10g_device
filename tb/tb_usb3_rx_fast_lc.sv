`timescale 1ns/1ps
`default_nettype none

module tb_usb3_rx_fast_lc;
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    logic rx_clk  = 1'b0;
    logic sys_clk = 1'b0;
    logic rx_rst  = 1'b1;
    logic sys_rst = 1'b1;
    always #4 rx_clk = ~rx_clk; // 125 MHz, 80 bits per wire clock
    initial begin
        #1;
        forever #4 sys_clk = ~sys_clk; // 125 MHz, different phase
    end

    logic         s_valid = 1'b0;
    logic [127:0] s_data = '0;
    logic         data_stream = 1'b0;
    logic         rx_ready = 1'b0;
    wire          m_valid;
    wire [31:0]   m_data;
    wire [3:0]    m_ctrl;
    wire          lc_valid;
    logic         lc_ready = 1'b1;
    wire [31:0]   lc_data;
    wire [15:0]   err_cnt, corr_cnt;

    usb3_gen2_link_rx dut (
        .rx_clk             (rx_clk),
        .rx_rst             (rx_rst),
        .sys_clk            (sys_clk),
        .sys_rst            (sys_rst),
        .s_valid            (s_valid),
        .s_data             (s_data),
        .data_stream        (data_stream),
        .rx_ready           (rx_ready),
        .m_valid            (m_valid),
        .m_data             (m_data),
        .m_ctrl             (m_ctrl),
        .lc_valid           (lc_valid),
        .lc_ready           (lc_ready),
        .lc_data            (lc_data),
        .framing_err_count  (err_cnt),
        .framing_corr_count (corr_cnt)
    );

    function automatic logic [31:0] mk_lc(input logic [10:0] info);
        logic [4:0] c5;
        c5 = crc5_11(info);
        mk_lc = {c5, info, c5, info};
    endfunction

    byte byte_q[$];
    logic [35:0] expected_q[$], main_q[$];
    logic [31:0] lc_q[$];
    int lc_cyc_q[$], lc_main_q[$];
    int sys_cyc = 0;
    int rx_cyc = 0;
    int blocks = 0;
    int max_depth = 0;
    bit saw_main_full = 0;
    bit saw_lc_full = 0;

    always @(posedge rx_clk) begin
        rx_cyc <= rx_cyc + 1;
        if (s_valid) blocks <= blocks + 1;
        if (dut.blk_count_q > max_depth) max_depth <= dut.blk_count_q;
        if (dut.main_wr_full_w) saw_main_full <= 1;
        if (dut.lc_wr_full_w) saw_lc_full <= 1;
        if (s_valid && data_stream && !dut.push_w) $fatal(1, "RX input queue overflow");
    end

    always @(posedge sys_clk) begin
        if (!sys_rst) begin
            sys_cyc <= sys_cyc + 1;
            if (!rx_ready && (m_valid || lc_valid)) $fatal(1, "Output before U0");
            if (m_valid) main_q.push_back({m_ctrl, m_data});
            if (lc_valid && lc_ready) begin
                lc_q.push_back(lc_data);
                lc_cyc_q.push_back(sys_cyc);
                lc_main_q.push_back(main_q.size());
            end
        end
    end

    task automatic clear_scoreboard();
        expected_q.delete();
        main_q.delete();
        lc_q.delete();
        lc_cyc_q.delete();
        lc_main_q.delete();
    endtask

    task automatic check_main(input int test_id);
        int wait_cyc;
        wait_cyc = expected_q.size() + 1200;
        while (main_q.size() < expected_q.size() && wait_cyc > 0) begin
            @(negedge sys_clk);
            wait_cyc--;
        end
        repeat (32) @(negedge sys_clk);
        if (main_q.size() != expected_q.size() || err_cnt !== 0)
            $fatal(1, "Test%0d: got %0d words, expected %0d, errors=%0d", test_id, main_q.size(), expected_q.size(), err_cnt);
        for (int i = 0; i < expected_q.size(); i++) begin
            if (main_q[i] !== expected_q[i])
                $fatal(1, "Test%0d: word[%0d]=%h expected %h", test_id, i, main_q[i], expected_q[i]);
        end
        $display("Test%0d: checked all %0d main data/control words, errors=%0d", test_id, main_q.size(), err_cnt);
    endtask

    task automatic push_u32(input logic [31:0] w);
        for (int i = 0; i < 4; i++) byte_q.push_back(w[i*8 +: 8]);
    endtask

    task automatic push_data(input logic [31:0] w);
        push_u32(w);
        expected_q.push_back({4'h0, w});
    endtask

    task automatic push_lc(input logic [10:0] info);
        push_u32({GEN2_SYM_EPF, {3{GEN2_SYM_SLC}}});
        push_u32(mk_lc(info));
    endtask

    task automatic push_tp(input logic [3:0] hseq, input logic [31:0] marker);
        push_u32({GEN2_SYM_EPF, {3{GEN2_SYM_SHP}}});
        expected_q.push_back({4'hF, FRAMING_SHP});
        push_data(32'h0000_0004);
        push_data(marker);
        push_data(32'hAAAA_5555);
        push_data({12'd0, hseq, 16'hBEEF});
    endtask

    task automatic push_dph(input logic [3:0] hseq, input byte tag, input logic [15:0] len, input bit bad_rep);
        push_u32({GEN2_SYM_EPF, {3{GEN2_SYM_DPHP}}});
        expected_q.push_back({4'hF, FRAMING_SHP});
        push_data(32'h0000_0008);
        push_data({len, 16'h6200});
        push_data({24'd0, tag});
        push_data({12'd0, hseq, 16'h1234});
        push_u32(bad_rep ? {16'h0012, 16'h0013} : {len, len});
    endtask

    task automatic push_dph_dpp1024(input logic [3:0] hseq, input byte tag);
        push_dph(hseq, tag, 16'd1024, 1'b0);
        push_u32({GEN2_SYM_EPF, {3{GEN2_SYM_SDP}}});
        expected_q.push_back({4'hF, FRAMING_SDP});
        for (int w = 0; w < 256; w++) push_data({tag, 8'(w), 8'(w ^ 8'h5A), 8'(hseq)});
        push_data(32'hCAFE_BABE);
        push_u32({GEN2_SYM_EPF, {3{GEN2_SYM_END}}});
        expected_q.push_back({4'hF, FRAMING_END});
    endtask

    task automatic push_short(input int len);
        logic [35:0] word_out;
        logic [7:0] data_byte;
        push_dph(4'(len), 8'(len), 16'(len), len[0]);
        // One wrong symbol exercises SDP correction at every length.
        push_u32({GEN2_SYM_EPF, GEN2_SYM_SDP, 8'h01, GEN2_SYM_SDP});
        expected_q.push_back({4'hF, FRAMING_SDP});
        word_out = '0;
        for (int j = 0; j < len+8; j++) begin
            if (j < len+4) begin
                data_byte = 8'(j + 3*len);
                byte_q.push_back(data_byte);
                word_out[8*(j%4) +: 8] = data_byte;
            end else begin
                byte_q.push_back((j == len+7) ? GEN2_SYM_EPF : GEN2_SYM_END);
                word_out[8*(j%4) +: 8] = (j == len+7) ? SYM_EPF : SYM_END;
                word_out[32+(j%4)] = 1'b1;
            end
            if (j%4 == 3 || j == len+7) begin
                expected_q.push_back(word_out);
                word_out = '0;
            end
        end
    endtask

    // Drive on falling edges. A 132-bit block needs 132/80 = 33/20
    // cycles; on a one-clock gap s_valid MUST stay high into the next beat.
    task automatic send_blocks_10g();
        int frac;
        logic [127:0] blk;
        frac = 0;
        while (byte_q.size() > 0) begin
            for (int b = 0; b < 16; b++) begin
                if (byte_q.size() > 0) blk[b*8 +: 8] = byte_q.pop_front();
                else                   blk[b*8 +: 8] = GEN2_SYM_IDLE;
            end
            s_valid = 1'b1;
            s_data = blk;
            @(negedge rx_clk);
            frac += 13;
            if (frac >= 20) begin
                frac -= 20;
                s_valid = 1'b0;
                @(negedge rx_clk);
            end
        end
        s_valid = 1'b0;
    endtask

    initial begin
        int start_cyc, start_blocks, lc_send_cyc;
        repeat (10) @(negedge rx_clk);
        rx_rst = 1'b0;
        sys_rst = 1'b0;
        data_stream = 1'b1;
        repeat (6) @(negedge rx_clk);
        rx_ready = 1'b1;

        // Front LCs, 16 KiB with no inter-packet idles, then two more LCs.
        push_lc(LCMD_LGOOD | 11'd3);
        push_lc(LCMD_LBAD);
        send_blocks_10g();
        for (int p = 0; p < 16; p++) push_dph_dpp1024(4'(p), 8'(8'hA0 + p));
        start_cyc = rx_cyc;
        start_blocks = blocks;
        send_blocks_10g();
        if (blocks - start_blocks != 1060 || rx_cyc - start_cyc != 1749)
            $fatal(1, "Incorrect wire rate: %0d blocks in %0d cycles", blocks-start_blocks, rx_cyc-start_cyc);
        $display("Test1: %0d blocks in %0d cycles at 125 MHz (10.000 Gb/s), peak input FIFO=%0d", blocks-start_blocks, rx_cyc-start_cyc, max_depth);
        lc_send_cyc = sys_cyc;
        push_lc(LCMD_LGOOD | 11'd5);
        push_lc(LCMD_LCRD);
        send_blocks_10g();
        repeat (30) @(negedge sys_clk);
        if (lc_q.size() != 4 || lc_q[0] !== mk_lc(LCMD_LGOOD | 11'd3) || lc_q[1] !== mk_lc(LCMD_LBAD) ||
            lc_q[2] !== mk_lc(LCMD_LGOOD | 11'd5) || lc_q[3] !== mk_lc(LCMD_LCRD)) $fatal(1, "Front/rear LC sequence");
        if (lc_main_q[1] > 8 || lc_main_q[3] >= 2000 || lc_cyc_q[3]-lc_send_cyc > 30)
            $fatal(1, "LC did not bypass main backlog");
        $display("Test1: trailing LC latency=%0d clocks at word %0d/4224", lc_cyc_q[3]-lc_send_cyc, lc_main_q[3]);
        check_main(1);
        if (lc_q.size() != 4 || corr_cnt !== 0) $fatal(1, "Unexpected LC or framing correction");

        // Recovery in a partially drained main entry, with a stalled LC.
        clear_scoreboard();
        @(negedge rx_clk);
        lc_ready = 1'b0;
        push_dph_dpp1024(4'd7, 8'hEE);
        push_dph_dpp1024(4'd8, 8'hFF);
        push_lc(LCMD_LGOOD | 11'd9);
        send_blocks_10g();
        repeat (24) @(negedge rx_clk);
        if (!lc_valid || lc_data !== mk_lc(LCMD_LGOOD | 11'd9) || main_q.size() >= 528)
            $fatal(1, "Missing pre-Recovery backlog");
        while (dut.main_idx_q == 0) @(negedge rx_clk);
        data_stream = 1'b0;
        rx_ready = 1'b0;
        repeat (8) @(negedge rx_clk);
        clear_scoreboard();
        data_stream = 1'b1;
        lc_ready = 1'b1;
        push_lc(LCMD_LGOOD | 11'd12);
        push_tp(4'd1, 32'h1234_5678);
        send_blocks_10g();
        repeat (20) @(negedge rx_clk);
        if (main_q.size() || lc_q.size()) $fatal(1, "Outputs escaped before U0");
        rx_ready = 1'b1;
        check_main(2);
        if (lc_q.size() != 1 || lc_q[0] !== mk_lc(LCMD_LGOOD | 11'd12)) $fatal(1, "Stale LC leaked");

        // Unaligned framing, all DPP tails, bad replica, slow LC and EDB.
        clear_scoreboard();
        @(negedge rx_clk);
        for (int n = 0; n < 32; n++) begin
            repeat (n%16) byte_q.push_back(GEN2_SYM_IDLE);
            push_short(n);
            send_blocks_10g();
            repeat (8) @(negedge rx_clk);
        end
        push_lc(LCMD_LUP);
        expected_q.push_back({4'hF, FRAMING_SLC});
        expected_q.push_back({4'h0, mk_lc(LCMD_LUP)});
        push_dph(4'd1, 8'hED, 16'd4, 1'b0);
        push_u32({GEN2_SYM_EPF, {3{GEN2_SYM_EDB}}});
        expected_q.push_back({4'hF, FRAMING_EDB});
        push_tp(4'd2, 32'h12AB_3456);
        send_blocks_10g();
        check_main(3);
        if (lc_q.size() || corr_cnt !== 32) $fatal(1, "Slow LC routing/correction count");

        // Fill both CDC FIFOs in turn, including writes already in flight.
        clear_scoreboard();
        @(negedge rx_clk);
        lc_ready = 1'b0;
        for (int n = 0; n < 40; n++) push_lc(LCMD_LGOOD | 11'(n%16));
        send_blocks_10g();
        repeat (30) @(negedge rx_clk);
        if (!saw_lc_full || !lc_valid || lc_data !== mk_lc(LCMD_LGOOD)) $fatal(1, "LC stall not exercised");
        lc_ready = 1'b1;
        repeat (90) @(negedge rx_clk);
        if (lc_q.size() != 40) $fatal(1, "LC count after stall=%0d", lc_q.size());
        for (int n = 0; n < 40; n++) begin
            if (lc_q[n] !== mk_lc(LCMD_LGOOD | 11'(n%16))) $fatal(1, "LC stall order at %0d", n);
        end
        rx_ready = 1'b0;
        for (int n = 0; n < 15; n++) push_dph_dpp1024(4'(n), 8'(n));
        send_blocks_10g();
        repeat (24) @(negedge rx_clk);
        if (!saw_main_full || main_q.size()) $fatal(1, "Main stall not exercised");
        rx_ready = 1'b1;
        check_main(4);
        if (lc_q.size() != 40) $fatal(1, "Extra LC");
        $display("RX_FAST_LC PASS");
        $finish;
    end

    initial begin
        #500000;
        $fatal(1, "RX_FAST_LC timeout");
    end
endmodule
`default_nettype wire
