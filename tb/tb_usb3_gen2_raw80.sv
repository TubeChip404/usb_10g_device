// Continuous 10 Gb/s raw PHY loopback. No packet framer or link model is used.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_gen2_raw80;
    import usb3_pkg::*;
    localparam int DW=80;
    logic clk=0, rst=1;
    always #4 clk=!clk;
    logic [3:0] mode=0; // TSEQ, TS1, TS2, data
    wire valid, ready, os, skp_due;
    wire [DW-1:0] raw;
    logic [DW-1:0] prev;
    int offset;
    logic invert, sending=0;
    logic [127:0] payload;
    logic [127:0] expected[$];
    wire [2*DW-1:0] window={raw,prev};
    // Shift *towards* later bits: don't drop the initial SYNC at any offset.
    wire [DW-1:0] channel=window[DW-offset +: DW] ^ {DW{invert}};
    wire aline, lock, pol, bad, sync, sds, skp, tseq, ts1, ts2, received;
    wire [127:0] data;
    wire [15:0] herr;
    int ntseq, nts1, nts2, nsync, nsds, nskp, sent, seen, total_words=0;
    logic started;

    usb3_gen2_tx #(.DW(DW), .SYNC_INTERVAL_TSEQ(32)) tx (
        .clk(clk), .rst(rst), .enable(|mode), .tx_tseq(mode[3]),
        .tx_ts1(mode[2]), .tx_ts2(mode[1]), .tx_data(mode[0]), .link_config(8'h00),
        .s_valid(sending), .s_ready(ready), .s_data(payload), .s_last(sent%66==65),
        .tx_os_pulse(os), .tx_idle_pulse(), .skp_pending_out(skp_due),
        .m_valid(valid), .m_data(raw));
    usb3_gen2_rx #(.DW(DW)) rx (
        .clk(clk), .rst(rst), .s_valid(valid), .s_data(channel),
        .m_valid(received), .m_data(data), .data_stream(), .aligned(aline), .locked(lock),
        .polarity(pol), .align_err(bad), .rx_tseq(tseq), .rx_ts1(ts1), .rx_ts2(ts2),
        .rx_ts_link_cfg(), .rx_sds(sds), .rx_sync(sync), .rx_skp(skp),
        .blk_count(), .hdr_err_count(herr));

    always @(posedge clk) begin
        if (rst) begin
            started=0; ntseq=0; nts1=0; nts2=0; nsync=0; nsds=0; nskp=0;
            sent=0; seen=0; expected.delete(); prev<='0;
        end else begin
            if (started && valid !== 1'b1) $fatal(1,"TX gap mode=%h offset=%0d",mode,offset);
            if (valid) begin
                started=1; total_words++; prev<=raw;
                if (^raw === 1'bx) $fatal(1,"Unknown bit in TX word");
            end
            if (bad || herr!=0) $fatal(1,"RX alignment error offset=%0d inv=%b mode=%h sent=%0d",offset,invert,mode,sent);
            if (tseq) ntseq++;
            if (ts1) nts1++;
            if (ts2) nts2++;
            if (sync) nsync++;
            if (sds) nsds++;
            if (skp) begin
                nskp++;
                if (rx.aln_skp_cnt_w !== 20) $fatal(1,"SKP length mismatch");
            end
            if (ready) begin
                expected.push_back(sending ? payload : GEN2_IDLE_PAYLOAD);
                if (sending) sent++;
            end
            if (received) begin
                if (!expected.size()) $fatal(1,"unsolicited data");
                if (data !== expected.pop_front()) $fatal(1,"RX data mismatch offset=%0d inv=%b block=%0d",offset,invert,seen);
                seen++;
            end
        end
    end

    initial begin
        for (int phase=0;phase<160;phase++) begin
            @(negedge clk); rst=1; mode=0; offset=phase%80; invert=phase>=80;
            repeat (4) @(negedge clk);
            rst=0; mode=8;
            repeat (150) @(negedge clk);
            if (!ntseq || !aline || pol!==invert) $fatal(1,"TSEQ failed phase=%0d",phase);
            mode=4; repeat (96) @(negedge clk);
            mode=2; repeat (96) @(negedge clk);
            if (!nts1 || !nts2) $fatal(1,"training failed phase=%0d",phase);
            mode=1; sending=1;
            while (sent < 198) begin
                payload={32'(phase),32'(sent),32'(~sent),32'(sent*78953)};
                @(negedge clk);
            end
            sending=0; repeat (32) @(negedge clk);
            if (!lock || nsds!=1 || nsync<3 || nskp<4 || seen<sent)
                $fatal(1,"phase=%0d lock=%b SDS=%0d SYNC=%0d SKP=%0d RX=%0d",phase,lock,nsds,nsync,nskp,seen);
            mode=4; repeat (90) @(negedge clk);
            mode=2; repeat (80) @(negedge clk);
            mode=1; repeat (36) @(negedge clk);
            if (!aline || !lock || nsds!=2 || expected.size()>18)
                $fatal(1,"Recovery failed phase=%0d",phase);
        end
        $display("GEN2_RAW80 PASS: 80 offsets x 2 polarities, %0d continuous raw words, 31680 checked payload blocks",total_words);
        $finish;
    end
    initial begin #2000000; $fatal(1,"raw80 timeout"); end
endmodule
`default_nettype wire
