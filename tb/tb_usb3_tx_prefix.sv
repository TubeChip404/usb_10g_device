// Compare prefix release and full store-and-forward at the same input rate.
// The clocks have different phases and TX runs 625 ppm faster than the source.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_tx_prefix #(parameter bit QUAD=0);
    import usb3_pkg::*;
    bit sys=0, tx=0, rst=1, flush=1, pair=0;
    always #4 sys=!sys;
    initial begin #1.61; forever #3.9975 tx=!tx; end
    logic [31:0] lo,hi;
    logic [63:0] upper;
    bit [1:0] offered=0;
    int stalls=0;
    logic [3:0] ctrl;
    wire [1:0] ready,bv,br,last,skp;
    wire [127:0] block_data [0:1];
    integer sc=0, start_cycle, early_latency, full_latency;
    integer sent[0:1], pos[0:1];
    logic [127:0] expected [0:66];
    logic [1072*8-1:0] frame;
    always @(posedge sys) if (!rst) sc<=sc+1;
    for(genvar k=0;k<2;k++) begin : g
        usb3_gen2_link_tx #(.WIDE_BULK(1'b1),.EARLY_BULK_IN(k==1)) packer (
            .sys_clk(sys),.sys_rst(rst),.tx_clk(tx),.tx_rst(rst),
            .s_valid(offered[k]),.s_data(lo),.s_ctrl(ctrl),.s_ready(ready[k]),
            .s_quad_valid(QUAD && pair),.s_quad_data(upper),
            .s_hi_valid(pair),.s_hi_data(hi),.flush(flush),.s_lc_valid(1'b0),
            .s_lc_data(32'd0),.s_lc_ready(),.skp_pending(skp[k]),
            .m_valid(bv[k]),.m_data(block_data[k]),.m_last(last[k]),.m_ready(br[k]));
        usb3_gen2_tx #(.DW(80)) serializer (
            .clk(tx),.rst(rst || flush),.enable(!flush),.tx_tseq(1'b0),.tx_ts1(1'b0),
            .tx_ts2(1'b0),.tx_data(1'b1),.link_config(8'd0),.s_valid(bv[k]),
            .s_ready(br[k]),.s_data(block_data[k]),.s_last(last[k]),
            .skp_pending_out(skp[k]),.tx_os_pulse(),.tx_idle_pulse(),.m_valid(),.m_data());
        always @(posedge tx) begin
            if(rst || flush) begin sent[k]=0;pos[k]=0;end
            else begin
                if(pos[k]!=0 && br[k] && !bv[k]) $fatal(1,"idle inside DPP mode=%0d block=%0d",k,pos[k]);
                if(bv[k] && br[k]) begin
                    if(sent[k]==0 && pos[k]==0) begin
                        if(k==1) early_latency=sc-start_cycle; else full_latency=sc-start_cycle;
                    end
                    if (last[k] !== (pos[k]==66)) $fatal(1,"incorrect last marker");
                    if (block_data[k] !== expected[pos[k]]) $fatal(1,"data mismatch mode=%d entry=%d",k,pos[k]);
                    if(last[k]) begin sent[k]++;pos[k]=0;end else pos[k]++;
                end
            end
        end
    end
    task automatic word(input logic [31:0] v, input logic [3:0] c, input bit dual=0, input logic [31:0] h=0);
        logic [1:0] accepted;
        offered=2'b11;lo=v;ctrl=c;pair=dual;hi=h;
        upper={v+32'd3,v+32'd2};
        // A faster producer can fill the FIFO. Each packer must accept a
        // beat only once, even if the other packer is still stalled.
        do begin
            @(posedge sys); accepted=ready & offered;
            if (!QUAD && ready!==2'b11) $fatal(1,"unexpected input backpressure: %b",ready);
            if (offered!=accepted && pair) stalls++;
            @(negedge sys); offered=offered & ~accepted;
        end while (offered!=0);
        pair=0;
    endtask
    task automatic send_packet(input bit abort_mid, input int gap=0);
        word(FRAMING_SHP,15); word(8,0); word(32'h04006180,0); word(0,0);word(32'h12345678,0);word(FRAMING_SDP,15);
        for(int i=0;i<(abort_mid?70:128);i+=(QUAD?2:1)) begin
            // Stress the remaining margin only AFTER the prefix is released.
            if(i==80) repeat(gap) @(negedge sys);
            word(2*i,0,1,2*i+1);
        end
        if(!abort_mid) begin word(32'hdeadbeef,0);word(FRAMING_END,15);end
    endtask
    initial begin
        frame={1072{GEN2_SYM_IDLE}};
        frame[0+:32]={GEN2_SYM_EPF,{3{GEN2_SYM_DPHP}}};frame[32+:32]=8;
        frame[64+:32]=32'h04006180;frame[96+:32]=0;frame[128+:32]=32'h12345678;
        frame[160+:32]=32'h04000400;frame[192+:32]={GEN2_SYM_EPF,{3{GEN2_SYM_SDP}}};
        for(int j=0;j<256;j++) frame[224+j*32+:32]=j;
        frame[8416+:32]=32'hdeadbeef;frame[8448+:32]={GEN2_SYM_EPF,{3{GEN2_SYM_END}}};
        for(int j=0;j<67;j++) expected[j]=frame[j*128+:128];
        repeat(12) @(negedge sys);rst=0; repeat(10) @(negedge sys);flush=0;
        repeat(10) @(negedge sys);start_cycle=sc;
        send_packet(1);if(pos[1]==0 || pos[0]!=0) $fatal(1,"prefix timing not exercised");
        flush=1;repeat(80) @(negedge sys);flush=0;repeat(12) @(negedge sys);
        start_cycle=sc;
        repeat(48) send_packet(0);
        repeat(QUAD ? 650 : 400) @(negedge sys);
        if (sent[0]!=48 || sent[1]!=48 || pos[0]!=0 || pos[1]!=0) $fatal(1,"missing/extra units");
        if(QUAD) begin
            if(early_latency>20 || full_latency-early_latency<50 || stalls==0)
                $fatal(1,"quad latency or FIFO pressure not exercised");
        end else if(early_latency>45 || full_latency-early_latency<90) $fatal(1,"latency not improved");
        for(int i=0;i<32;i++) send_packet(0,8);
        repeat(QUAD ? 650 : 400) @(negedge sys);
        if (sent[0]!=80 || sent[1]!=80 || pos[0]!=0 || pos[1]!=0) $fatal(1,"gap test lost a unit");
        if(QUAD) $display("QUAD_PREFIX PASS: %0d -> %0d clocks, %0d stalled payload cycles",full_latency,early_latency,stalls);
        $display("TX_PREFIX PASS: first block %0d -> %0d sys clocks, 48 continuous + 32 with 8-clock gap per mode, no underflow after Recovery",full_latency,early_latency);$finish;
    end
    initial begin #200000;$fatal(1,"prefix timeout");end
endmodule
module tb_usb3_quad_prefix;
    tb_usb3_tx_prefix #(.QUAD(1)) bench();
endmodule
`default_nettype wire
