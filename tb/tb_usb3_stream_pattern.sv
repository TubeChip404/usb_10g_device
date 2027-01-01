// Application-level checks across the MiB boundary and on malformed OUT data.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_stream_pattern;
    bit clk=0,rst=1,configured=0,gen2=0,take=0,put=0,last=0;
    logic [63:0] data;
    logic [7:0] keep=8'hff;
    wire valid,ready,in_last;
    wire [63:0] in_data;
    wire [7:0] in_keep;
    wire [127:0] status;
    always #4 clk=!clk;
    usb3_bulk_stream app (
        .clk(clk),.rst(rst),.configured(configured),.gen2_active(gen2),
        .out_valid(put),.out_ready(ready),.out_data(data),.out_keep(keep),.out_last(last),
        .in_ready(take),.in_valid(valid),.in_data(in_data),.in_keep(in_keep),.in_last(in_last),
        .status(status));
    task automatic tick; @(negedge clk); endtask
    task automatic run_pattern(input bit is_gen2);
        gen2=is_gen2; configured=0; rst=1; take=0; put=0; keep=8'hff;
        repeat(4) tick(); rst=0; tick();
        if(valid || ready) $fatal(1,"active before configuration");
        configured=1; tick();
        if(status[34:32] !== (is_gen2 ? 3'b001 : 3'b100)) $fatal(1,"wrong rate flags");
        for(int i=0;i<131200;i++) begin
            logic [31:0] w;
            w = (i==131072) ? i : (i%131072);
            if (!valid || !ready || in_keep!==8'hff || in_data!=={~w,w} || in_last!==(i%128==127))
                $fatal(1,"unexpected beat %0d",i);
            put=1; data={~w,w}; last=(i%128==127); take=1;
            if(i%1001==0) begin
                take=0; tick(); put=0; take=1;
                if(in_data!==data || !valid) $fatal(1,"source changed under stall");
            end
            tick();
            if(status[33] || status[95:64]!==i+1 || status[127:96]!==i+1) $fatal(1,"checker count %0d",i);
        end
        for(int kind=0;kind<3;kind++) begin
            rst=1; tick(); rst=0;
            if(status[127:35]!==0 || status[33]) $fatal(1,"reset did not clear status");
            put=1; data=64'hffffffff00000000 ^ (kind==0); last=(kind==1); keep=(kind==2)?8'h7f:8'hff;
            tick(); put=0; repeat(10) tick();
            if(!status[33] || status[95:64]!=1) $fatal(1,"missing sticky error %0d",kind);
        end
    endtask
    initial begin
        run_pattern(0);
        run_pattern(1);
        $display("STREAM_PATTERN PASS: Gen1/Gen2, MiB rollover, independent stalls, sticky data/last/keep errors");
        $finish;
    end
endmodule
`default_nettype wire
