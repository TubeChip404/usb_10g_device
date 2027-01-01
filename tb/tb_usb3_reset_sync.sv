// RAM-facing resets must never change between rising edges. The asynchronous
// capture pair must remember even a loss of lock while the user clock stops.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_reset_sync;
    bit clk=0, run_clk=1, locked=1;
    wire raw, local_rst;
    always #4 if(run_clk) clk = !clk;
    usb3_reset_sync a(.clk(clk), .pll_locked(locked), .rst(raw));
    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) b(
        .clk(clk), .pll_locked(locked), .rst(local_rst));
    time last_edge;
    always @(posedge clk) last_edge = $time;
    always @(local_rst) if($time && $time != last_edge)
        $fatal(1,"RAM reset changed outside clock edge");

    task automatic tick(input bit expect_raw, input bit expect_local);
        @(posedge clk); #1;
        if({raw,local_rst} !== {expect_raw,expect_local})
            $fatal(1,"reset mismatch: raw=%b local=%b expected=%b%b",raw,local_rst,expect_raw,expect_local);
    endtask
    initial begin
        #1; locked=0;
        repeat(4) tick(1,1);
        locked=1;
        tick(1,1); tick(0,1); tick(0,1); tick(0,0);
        // Lost lock entirely between rising edges, then during a clock stop.
        for(int k=0;k<2;k++) begin
            @(negedge clk); run_clk=(k==0);
            #1; locked=0; #1;
            if(raw!==1 || local_rst!==0) $fatal(1,"incorrect asynchronous capture");
            if(k) #80;
            locked=1; run_clk=1;
            tick(1,0); tick(0,1); tick(0,1); tick(0,0);
        end
        #1; locked=0;
        tick(1,0); repeat(8) tick(1,1);
        locked=1; tick(1,1); tick(0,1); tick(0,1); tick(0,0);
        $display("RESET_SYNC PASS: startup, short pulse, stopped clock, sustained loss and relock");
        $finish;
    end
    initial begin #2000; $fatal(1,"reset test timeout"); end
endmodule
`default_nettype wire
