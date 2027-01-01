// A short Recovery must discard both FIFOs, including prefetched entries,
// even if TX has been stalled for longer than the retraining interval.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_tx_flush;
    import usb3_pkg::*;
    bit sys=0, tx=0, rst=1, flush=1, run_tx=1;
    always #4 sys=!sys;
    initial begin #1.3; forever #4.003 if (run_tx) tx=!tx; end
    bit valid=0, lc_valid=0, take=0;
    logic [31:0] data, lc_data;
    logic [3:0] ctrl;
    wire ready, lc_ready, bv, last;
    wire [127:0] block_data;
    usb3_gen2_link_tx dut (
        .sys_clk(sys),.sys_rst(rst),.tx_clk(tx),.tx_rst(rst),.flush(flush),
        .s_valid(valid),.s_ready(ready),.s_data(data),.s_ctrl(ctrl),
        .s_lc_valid(lc_valid),.s_lc_ready(lc_ready),.s_lc_data(lc_data),
        .skp_pending(1'b0),.m_valid(bv),.m_ready(take),.m_last(last),.m_data(block_data));

    task automatic word(input logic [31:0] d, input logic [3:0] c);
        valid=1; data=d; ctrl=c;
        do @(posedge sys); while(!ready);
        @(negedge sys); valid=0;
    endtask
    task automatic fast(input logic [31:0] d);
        lc_valid=1; lc_data=d;
        do @(posedge sys); while(!lc_ready);
        @(negedge sys); lc_valid=0;
    endtask
    task automatic command(input logic [31:0] d);
        word(FRAMING_SLC,15); word(d,0);
    endtask
    int received=0;
    logic [31:0] expected[$];
    always @(posedge tx) if(take && bv) begin
        if(!expected.size()) $fatal(1,"extra block %h",block_data);
        if(!last || block_data !== {{8{GEN2_SYM_IDLE}},expected[0],GEN2_SYM_EPF,{3{GEN2_SYM_SLC}}})
            $fatal(1,"stale or corrupt block %h, expected command %h",block_data,expected[0]);
        void'(expected.pop_front()); received++;
    end
    initial begin
        repeat(10) @(negedge sys); rst=0;
        repeat(10) @(negedge sys); flush=0;
        for(int round=0;round<3;round++) begin
            for(int i=0;i<24;i++) fast(32'hdead0000+i);
            for(int i=0;i<190;i++) command(32'hbad00000+i);
            // Abort a partial unit that has already written a block.
            word(FRAMING_SHP,15); word(8,0); word(32'h04006180,0); word(0,0); word(1,0);
            if(round==2) begin @(negedge tx); run_tx=0; @(negedge sys); end
            flush=1; repeat(round==0 ? 156 : 1) @(negedge sys); flush=0;
            if(round==2) begin
                repeat(12) begin
                    @(negedge sys);
                    if(ready || lc_ready) $fatal(1,"write allowed before TX acknowledged flush");
                end
                run_tx=1;
            end
            // Offer new data immediately; the DUT must backpressure until safe.
            fast(32'h10000000+round); command(32'h20000000+round);
            expected.push_back(32'h10000000+round); expected.push_back(32'h20000000+round);
            repeat(12) @(negedge tx); take=1;
            while(expected.size()) @(negedge tx);
            repeat(10) @(negedge tx); take=0; @(negedge sys);
        end
        // A full 256-entry FIFO of one-block units must not look empty.
        for(int i=0;i<256;i++) begin command(i); expected.push_back(i); end
        repeat(12) @(negedge tx); take=1;
        while(expected.size()) @(negedge tx);
        repeat(12) @(negedge tx);
        $display("TX_FLUSH PASS: 3 recoveries, stopped TX clock, 256 queued units, %0d verified blocks",received);
        $finish;
    end
    initial begin #100000; $fatal(1,"TX timeout after %0d blocks",received); end
endmodule
`default_nettype wire
