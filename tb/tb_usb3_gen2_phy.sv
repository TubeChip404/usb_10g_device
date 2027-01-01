//==============================================================================
// Module Name  : tb_usb3_gen2_phy
// Description  : Self-checking testbench for USB 3.2 Gen 2x1 (10 Gbps,
//                128b/132b) PHY datapath and framing:
//                  1. Gen2TX -> arbitrary bit-offset (17 bits) + inverted
//                     polarity channel -> Gen2RX: verifies polarity auto-flip,
//                     SYNC alignment, TS1/TS2 detection, SKP insertion/removal,
//                     SDS lock, and error-free Data Block transport.
//                  2. Full Gen2PIPE (LinkTX + Gen2TX + channel + Gen2RX +
//                     LinkRX) end-to-end packet test:
//                     - Link Command (LGOOD / LCRD2 -> fast source_lc bypass!)
//                     - Non-fast Link Command (LUP -> main rx stream)
//                     - Header Packet (TP)
//                     - Non-deferred DPH + 16-byte DPP (Length Field Replica
//                       insertion/stripping + CRC32 + END framing)
//                     - Retransmitted DPH + 4-byte Nullified DPP (EDB/DPPABORT)
// Clock Domain : sys_clk (125 MHz), 80-bit tx_clk / rx_clk (125 MHz).
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`timescale 1ns / 1ps

module tb_usb3_gen2_phy #(parameter bit WIDE_BULK = 1'b0);
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    logic sys_clk = 1'b0;
    logic gt_clk  = 1'b0;
    always #4 sys_clk = ~sys_clk; // 125 MHz
    initial begin
        #1; // Offset the GT clock from sys_clk to exercise the CDC boundaries.
        forever #4 gt_clk = ~gt_clk;
    end

    logic sys_rst = 1'b1;
    logic gt_rst  = 1'b1;

    // Control into Gen2PIPE.
    logic gen2_active = 1'b1;
    logic ts_tx_tseq = 1'b0, ts_tx_ts1 = 1'b0, ts_tx_ts2 = 1'b0;
    logic idle_hs = 1'b0, tx_ready = 1'b0, rx_ready = 1'b0;

    wire ts_tx_done, ts_rx_ts1, ts_rx_ts2, idle_hs_done;
    wire [7:0] ts_rx_cfg;
    wire rx_aligned, rx_locked, rx_errors;

    logic        link_tx_valid = 1'b0;
    wire         link_tx_ready;
    logic [31:0] link_tx_data  = 32'd0;
    logic [3:0]  link_tx_ctrl  = 4'd0;
    logic        send_hi = 0;
    logic [31:0] send_hi_data = 0;
    wire         recv_hi;
    wire [31:0]  recv_hi_data;

    wire         link_rx_valid;
    wire [31:0]  link_rx_data;
    wire [3:0]   link_rx_ctrl;
    wire         link_lc_valid;
    logic        link_lc_ready = 1'b1;
    wire [31:0]  link_lc_data;

    wire         raw_tx_valid;
    localparam int DW = 80;
    wire [DW-1:0] raw_tx_data;

    // Channel model: inject non-zero bit offset (17 bits) + polarity inversion!
    localparam int BIT_OFF = 17;
    logic       chan_inv = 1'b1;
    logic [DW-1:0] prev_tx_q = '0;
    logic        prev_v_q  = 1'b0;
    logic        raw_rx_valid = 1'b0;
    logic [DW-1:0] raw_rx_data = '0;

    always_ff @(posedge gt_clk) begin
        if (gt_rst) begin
            prev_tx_q    <= '0;
            prev_v_q     <= 1'b0;
            raw_rx_valid <= 1'b0;
            raw_rx_data  <= '0;
        end else if (raw_tx_valid) begin
            logic [2*DW-1:0] cat;
            cat = {raw_tx_data, prev_tx_q};
            raw_rx_data  <= cat[BIT_OFF +: DW] ^ {DW{chan_inv}};
            raw_rx_valid <= prev_v_q;
            prev_tx_q    <= raw_tx_data;
            prev_v_q     <= 1'b1;
        end else begin
            if (prev_v_q) $fatal(1, "80-bit TX inserted a bubble after startup");
            raw_rx_valid <= 1'b0;
        end
    end

    usb3_gen2_pipe #(
        .WIDE_BULK (WIDE_BULK),
        .DW        (DW),
        .TSEQ_SETS (64),
        .TS_SETS   (16)
    ) u_pipe (
        .sys_clk             (sys_clk),
        .sys_rst             (sys_rst),
        .tx_clk              (gt_clk),
        .tx_rst              (gt_rst),
        .rx_clk              (gt_clk),
        .rx_rst              (gt_rst),
        .gen2_active         (gen2_active),
        .ts_tx_tseq          (ts_tx_tseq),
        .ts_tx_ts1           (ts_tx_ts1),
        .ts_tx_ts2           (ts_tx_ts2),
        .ts_tx_ts2_reset     (1'b0),
        .ts_tx_ts2_loopback  (1'b0),
        .idle_handshake      (idle_hs),
        .tx_ready            (tx_ready),
        .rx_ready            (rx_ready),
        .ts_tx_done          (ts_tx_done),
        .ts_rx_ts1           (ts_rx_ts1),
        .ts_rx_ts2           (ts_rx_ts2),
        .ts_rx_ts2_link_cfg  (ts_rx_cfg),
        .idle_handshake_done (idle_hs_done),
        .rx_aligned_sys      (rx_aligned),
        .rx_locked_sys       (rx_locked),
        .rx_errors_sys       (rx_errors),
        .link_tx_valid       (link_tx_valid),
        .link_tx_ready       (link_tx_ready),
        .link_tx_data        (link_tx_data),
        .link_tx_hi_valid    (send_hi),
        .link_tx_hi_data     (send_hi_data),
        .link_tx_ctrl        (link_tx_ctrl),
        .link_tx_lc_valid    (1'b0),
        .link_tx_lc_data     (32'd0),
        .link_tx_lc_ready    (),
        .link_rx_valid       (link_rx_valid),
        .link_rx_data        (link_rx_data),
        .link_rx_hi_valid    (recv_hi),
        .link_rx_hi_data     (recv_hi_data),
        .link_rx_ctrl        (link_rx_ctrl),
        .link_lc_valid       (link_lc_valid),
        .link_lc_ready       (link_lc_ready),
        .link_lc_data        (link_lc_data),
        .raw_tx_valid        (raw_tx_valid),
        .raw_tx_data         (raw_tx_data),
        .raw_rx_valid        (raw_rx_valid),
        .raw_rx_data         (raw_rx_data),
        .dbg_rx_blk_cnt      (),
        .dbg_rx_hdr_err_cnt  (),
        .dbg_rx_frm_err_cnt  ()
    );

    int err_cnt = 0;
    task automatic check(input logic cond, input string msg);
        if (!cond) begin
            $display("[FAIL] %0t: %s", $time, msg);
            err_cnt++;
        end
    endtask

    // Capture queues for main RX words and fast LC bypass words.
    logic [35:0] rx_q [$];
    logic [31:0] lc_q [$];
    int pairs=0, cycles=0, first_pair=0, last_pair=0;

    always_ff @(posedge sys_clk) begin
        if (!sys_rst) begin
            cycles <= cycles + 1;
            if (link_rx_valid) rx_q.push_back({link_rx_ctrl, link_rx_data});
            if (recv_hi) begin
                if (!WIDE_BULK || !link_rx_valid || link_rx_ctrl != 0)
                    $fatal(1,"Invalid high lane");
                if (pairs==0) first_pair <= cycles;
                else if (pairs%128!=0 && cycles!=last_pair+1)
                    $fatal(1,"Gap inside 1024-byte packet at pair %d",pairs);
                last_pair <= cycles;
                pairs <= pairs+1;
                rx_q.push_back({4'h0,recv_hi_data});
            end
            if (link_lc_valid && link_lc_ready) lc_q.push_back(link_lc_data);
        end
    end

    task automatic send_word(input logic [31:0] d, input logic [3:0] c);
        begin
            link_tx_valid <= 1'b1;
            link_tx_data  <= d;
            link_tx_ctrl  <= c;
            @(posedge sys_clk);
            while (!link_tx_ready) @(posedge sys_clk);
            link_tx_valid <= 1'b0;
        end
    endtask

    function automatic logic [31:0] mk_lc_word(input logic [10:0] info);
        logic [4:0] c5;
        begin
            c5 = crc5_11(info);
            mk_lc_word = {c5, info, c5, info};
        end
    endfunction

    initial begin
        repeat (10) @(posedge sys_clk);
        sys_rst = 1'b0;
        gt_rst  = 1'b0;

        // 1. Send TS1 over bit-shifted + inverted channel -> verify polarity flip, align, TS1 rx.
        ts_tx_ts1 = 1'b1;
        begin : wait_ts1
            automatic int cyc = 0;
            automatic logic saw_ts1 = 1'b0;
            while (!saw_ts1 && cyc < 1000) begin
                @(posedge sys_clk);
                if (ts_rx_ts1) saw_ts1 = 1'b1;
                cyc++;
            end
            check(rx_aligned, "Step1: Block Aligner aligned over bit-offset + inverted channel");
            check(saw_ts1,    "Step1: Detected 8 consecutive Gen 2 TS1 Ordered Sets");
            $display("Step1: Aligned + TS1 detected in %0d cycles", cyc);
        end

        // 2. Switch to TS2 -> verify TS2 rx.
        ts_tx_ts1 = 1'b0;
        ts_tx_ts2 = 1'b1;
        begin : wait_ts2
            automatic int cyc = 0;
            automatic logic saw_ts2 = 1'b0;
            while (!saw_ts2 && cyc < 1000) begin
                @(posedge sys_clk);
                if (ts_rx_ts2) saw_ts2 = 1'b1;
                cyc++;
            end
            check(saw_ts2, "Step2: Detected 8 consecutive Gen 2 TS2 Ordered Sets");
            $display("Step2: TS2 detected in %0d cycles", cyc);
        end

        // 3. Enter Idle Handshake -> verify SDS lock + 16x 0x5A Logical Idle handshake.
        ts_tx_ts2 = 1'b0;
        idle_hs   = 1'b1;
        begin : wait_idle
            automatic int cyc = 0;
            while (!idle_hs_done && cyc < 1000) begin @(posedge sys_clk); cyc++; end
            check(rx_locked,    "Step3: SDS received and Block Aligner locked");
            check(idle_hs_done, "Step3: Gen 2 Logical Idle handshake completed");
            $display("Step3: SDS + Idle handshake completed in %0d cycles", cyc);
        end

        // 4. Enter U0 data mode and transmit mixed SSP packets through Gen2LinkTX -> Gen2LinkRX.
        idle_hs  = 1'b0;
        tx_ready = 1'b1;
        rx_ready = 1'b1;
        repeat (20) @(posedge sys_clk);

        // 4a. Fast Link Commands (LGOOD_5 and LCRD2_B) -> must arrive on link_lc_valid!
        send_word(FRAMING_SLC, 4'hF);
        send_word(mk_lc_word(LCMD_LGOOD | 11'd5), 4'h0);
        send_word(FRAMING_SLC, 4'hF);
        send_word(mk_lc_word(LCMD_LCRD | 11'h005), 4'h0); // LCRD2_B (bit2=1, idx=1)

        // 4b. Non-fast Link Command (LUP) -> must arrive on main link_rx_valid.
        send_word(FRAMING_SLC, 4'hF);
        send_word(mk_lc_word(LCMD_LUP), 4'h0);

        // 4c. Header Packet (TP, 20B) -> main stream.
        send_word(FRAMING_SHP, 4'hF);
        send_word(32'h0000_0004, 4'h0); // TYPE_TP
        send_word(32'h1234_5678, 4'h0);
        send_word(32'h9ABC_DEF0, 4'h0);
        send_word(32'h55AA_1122, 4'h0);

        // 4d. Non-deferred DPH + 16-byte DPP (Length Field Replica inserted & stripped cleanly).
        send_word(FRAMING_SHP, 4'hF);
        send_word(32'h0000_0008, 4'h0); // TYPE_DP
        send_word(32'h0010_6100, 4'h0); // length = 16 bytes
        send_word(32'h0000_0000, 4'h0);
        send_word(32'hDEAD_BEEF, 4'h0);
        send_word(FRAMING_SDP, 4'hF);
        send_word(32'h1122_3344, 4'h0);
        send_word(32'h5566_7788, 4'h0);
        send_word(32'h99AA_BBCC, 4'h0);
        send_word(32'hDDEE_FF00, 4'h0);
        send_word(32'hCAFE_BABE, 4'h0); // CRC32 placeholder
        send_word(FRAMING_END, 4'hF);

        // 4e. Retransmitted DPH + 4-byte Nullified DPP (FRAMING_EDB).
        send_word(FRAMING_SHP, 4'hF);
        send_word(32'h0000_0008, 4'h0); // TYPE_DP
        send_word(32'h0010_6100, 4'h0);
        send_word(32'h0000_0000, 4'h0);
        send_word(32'h2222_3333, 4'h0);
        send_word(FRAMING_EDB, 4'hF);

        repeat (200) @(posedge sys_clk);

        // Verify fast LC bypass received LGOOD_5 and LCRD2_B.
        check(lc_q.size() == 2, $sformatf("Step4a: Expected 2 fast LCs, got %0d", lc_q.size()));
        if (lc_q.size() >= 2) begin
            check(lc_q[0] == mk_lc_word(LCMD_LGOOD | 11'd5), "Step4a: Fast LC[0] == LGOOD_5");
            check(lc_q[1] == mk_lc_word(LCMD_LCRD | 11'h005), "Step4a: Fast LC[1] == LCRD2_B");
        end

        // Verify main RX stream received: LUP (2w) + TP (5w) + DPH+DPP (5+7=12w) + DPH+EDB (6w) = 25 words.
        $display("Step4: Received %0d main words, %0d fast LCs (err=%0d corr=%0d)",
                 rx_q.size(), lc_q.size(),
                 u_pipe.u_link_rx.framing_err_count,
                 u_pipe.u_link_rx.framing_corr_count);
        for (int idx = 0; idx < rx_q.size(); idx++) begin
            $display("  rx_q[%0d] = ctrl=%h data=%h", idx, rx_q[idx][35:32], rx_q[idx][31:0]);
        end
        check(rx_q.size() == 25, $sformatf("Step4: Expected 25 main words, got %0d", rx_q.size()));
        if (rx_q.size() == 25) begin
            check(rx_q[0]  == {4'hF, FRAMING_SLC}, "LUP SLC");
            check(rx_q[1]  == {4'h0, mk_lc_word(LCMD_LUP)}, "LUP payload");
            check(rx_q[2]  == {4'hF, FRAMING_SHP}, "TP SHP");
            check(rx_q[3]  == {4'h0, 32'h0000_0004}, "TP DW0");
            check(rx_q[7]  == {4'hF, FRAMING_SHP}, "DPH SHP");
            check(rx_q[8]  == {4'h0, 32'h0000_0008}, "DPH DW0");
            check(rx_q[12] == {4'hF, FRAMING_SDP}, "DPP SDP (Replica stripped)");
            check(rx_q[13] == {4'h0, 32'h1122_3344}, "DPP payload w0");
            check(rx_q[16] == {4'h0, 32'hDDEE_FF00}, "DPP payload w3");
            check(rx_q[17] == {4'h0, 32'hCAFE_BABE}, "DPP CRC32");
            check(rx_q[18] == {4'hF, FRAMING_END}, "DPP END");
            check(rx_q[19] == {4'hF, FRAMING_SHP}, "Retx DPH SHP");
            check(rx_q[24] == {4'hF, FRAMING_EDB}, "Nullified DPP EDB");
        end

        if (WIDE_BULK) begin : wide_payload
            int base, elapsed;
            if (pairs!=0) $fatal(1,"Non-EP2 data was paired");
            // 32 consecutive atomic units. Use different halves so a lane
            // reversal or stale high word is visible even at the FIFO wrap.
            for (int p=0; p<32; p++) begin
                send_word(FRAMING_SHP,15);
                send_word(8,0); send_word(32'h04006200|p,0);
                send_word(0,0); send_word(32'haabbccdd,0);
                send_word(FRAMING_SDP,15);
                for (int j=0; j<128; j++) begin
                    send_hi <= 1;
                    send_hi_data <= ~(p*128+j);
                    send_word(p*128+j,0);
                end
                send_hi <= 0;
                send_word(32'h76543210,0);
                send_word(FRAMING_END,15);
            end
            repeat (600) @(posedge sys_clk);
            if (rx_q.size()!=25+32*264 || pairs!=4096 || u_pipe.u_link_rx.framing_err_count!=0)
                $fatal(1,"PIPE64 queue=%0d pairs=%0d",rx_q.size(),pairs);
            for (int p=0;p<32;p++) begin
                base=25+p*264;
                if (rx_q[base]!=={4'hf,FRAMING_SHP} || rx_q[base+5]!=={4'hf,FRAMING_SDP} ||
                    rx_q[base+262]!==36'h076543210 || rx_q[base+263]!=={4'hf,FRAMING_END})
                    $fatal(1,"Frame boundary %d",p);
                for (int j=0;j<128;j++) begin
                    if (rx_q[base+6+2*j]!=={4'h0,32'(128*p+j)} ||
                        rx_q[base+7+2*j]!=={4'h0,~32'(128*p+j)})
                        $fatal(1,"Frame %0d pair %0d mismatch",p,j);
                end
            end
            elapsed=last_pair-first_pair+1;
            if (elapsed>=8192) $fatal(1,"PIPE64 did not exceed 500 MB/s");
            $display("PIPE64 PASS: %0d pairs in %0d clocks including interpacket gaps, %0.2f MB/s",pairs,elapsed,32768.0*125.0/elapsed);
        end
        if (err_cnt == 0) begin
            $display("GEN2_PHY PASS");
            $finish;
        end else begin
            $fatal(1, "GEN2_PHY FAIL (%0d errors)", err_cnt);
        end
    end
endmodule

module tb_usb3_pipe64;
    tb_usb3_gen2_phy #(.WIDE_BULK(1'b1)) wide();
    initial begin #1000000; $fatal(1,"PIPE64 timeout"); end
endmodule
