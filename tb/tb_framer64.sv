`timescale 1ns/1ps
module tb_framer64 #(parameter bit RX_WIDE=1'b1);
    import usb3_pkg::*;
    logic sys=0, gt=0, rst=1;
    always #4 sys=!sys;
    initial begin #1; forever #4 gt=!gt; end
    logic v=0,hv=0;
    logic [31:0] d,hd;
    logic [3:0] c;
    wire r,bv,blast,mv,mhv;
    wire [127:0] blk;
    wire [31:0] md,mhd;
    wire [3:0] mc;
    wire [15:0] errs;
    int ticks=0, stalls=0, checked=0, hpairs=0, sent=0, pkts=0, ends=0;
    wire br = ticks>=800 && ticks%5!=0 && ticks%5!=2;
    wire rr = checked<140 || ticks%7!=3;
    usb3_gen2_link_tx #(.WIDE_BULK(1'b1)) tx (
        .sys_clk(sys),.sys_rst(rst),.tx_clk(gt),.tx_rst(rst),
        .s_valid(v),.s_ready(r),.s_ctrl(c),.s_data(d),.s_hi_valid(hv),.s_hi_data(hd),
        .flush(1'b0),.s_lc_valid(1'b0),.s_lc_data('0),.skp_pending(1'b0),
        .m_valid(bv),.m_ready(br),.m_data(blk),.m_last(blast));
    usb3_gen2_link_rx #(.WIDE_BULK(RX_WIDE)) rx (
        .sys_clk(sys),.sys_rst(rst),.rx_clk(gt),.rx_rst(rst),
        .s_valid(bv&&br),.s_data(blk),.data_stream(!rst),.rx_ready(rr),.lc_ready(1'b1),
        .m_valid(mv),.m_data(md),.m_ctrl(mc),.m_hi_valid(mhv),.m_hi_data(mhd),.framing_err_count(errs));
    logic [68:0] exp_q[$];
    logic [68:0] x;
    always @(posedge gt) begin
       if(bv && br && blast) ends++;
       if(!rst && errs!=0) $fatal(1,"RX protocol error depth=%0d ends=%0d ticks=%0d",rx.blk_count_q,ends,ticks);
    end
    always @(posedge sys) if(!rst) begin
        ticks<=ticks+1;
        if(ticks>30000) $fatal(1,"timeout sent=%d checked=%d",sent,checked);
        if(tx.sys_fill_q>24) $fatal(1,"TX fill overflow");
        if(mhv && !mv) $fatal(1,"unexpected high word");
        if(RX_WIDE && checked>6 && checked<134 && !mv) $fatal(1,"RX bubble %d",checked);
        if(v && hv && !r) begin
            if(pkts==0) $fatal(1,"TX bubble %0d",sent);
            stalls++;
        end
        if(mv) begin
            if(!exp_q.size()) $fatal(1,"extra data");
            x=exp_q.pop_front();
            if({mhv,mc,md}!==x[36:0] || (mhv && mhd!==x[68:37]))
                $fatal(1,"beat %0d expected %h got %h",checked,x,{mhd,mhv,mc,md});
            if(mhv) hpairs++;
            checked++;
            if(RX_WIDE && checked==134 && hpairs!=128) $fatal(1,"RX 1024B payload beat count");
        end
    end
    task automatic beat(input logic [31:0] lo, input logic [3:0] ctrl,input bit pair,input logic [31:0] hi);
        @(negedge sys); v=1; d=lo; c=ctrl; hv=pair; hd=hi;
        do @(posedge sys); while(!r);
        if(pair) sent++;
    endtask
    task automatic word1(input logic [31:0] lo,input logic [3:0] ctrl);
        exp_q.push_back({32'b0,1'b0,ctrl,lo});
        beat(lo,ctrl,0,0);
    endtask
    task automatic packet(input int n,input logic [3:0] ep,input bit dir,input bit mixed);
        logic [31:0] body [0:257];
        logic [3:0] ctrl [0:257];
        logic [31:0] crc;
        int i,j;
        bit pair;
        crc=32'hdeadc0de ^ n;
        for(i=0;i<258;i++) begin body[i]=0; ctrl[i]=0; end
        for(i=0;i<n+8;i++) begin
            if(i<n) body[i/4][8*(i%4)+:8]=i*199+pkts*73;
            else if(i<n+4) body[i/4][8*(i%4)+:8]=crc[(i-n)*8+:8];
            else begin
                body[i/4][8*(i%4)+:8]=i==n+7 ? SYM_EPF : SYM_END;
                ctrl[i/4][i%4]=1;
            end
        end
        word1(FRAMING_SHP,4'hf);
        word1(8,0);
        word1({n[15:0],4'd0,ep,dir,7'h0},0);
        word1(32'h12000200,0);
        word1(32'h12abcdef,0);
        word1(FRAMING_SDP,4'hf);
        i=0;
        while(i*4<n+8) begin
            pair=(RX_WIDE && ep==2 && !dir && i*4+8<=n);
            exp_q.push_back({pair ? body[i+1] : 32'd0,pair,ctrl[i],body[i]});
            i+=pair ? 2 : 1;
        end
        j=0;
        while(j*4<n+8) begin
            pair=(j*4+8<=n && (!mixed || (j%3!=0)));
            beat(body[j],ctrl[j],pair,pair ? body[j+1] : 32'd0);
            j+=pair ? 2 : 1;
        end
        pkts++;
        if(pkts==1 && sent!=128) $fatal(1,"TX 1024B payload beat count");
    endtask
    initial begin
        repeat(16) @(negedge sys); rst=0;
        repeat(6) packet(1024,2,0,0);
        // Do not drain between bursts. This tests the short-packet parser
        // immediately after a full-rate release of the stalled TX FIFO.
        for(int n=0;n<=40;n++) packet(n,2,0,n%2);
        packet(1023,2,0,1);
        packet(1024,0,0,0);
        packet(1024,2,1,0);
        packet(1019,1,0,1);
        packet(1024,2,0,0);
        @(negedge sys); v=0; hv=0;
        while(exp_q.size()!=0) @(negedge sys);
        repeat(64) @(negedge sys);
        if(errs!==0 || stalls==0 || ends!=pkts) $fatal(1,"errs=%0d stalls=%0d ends=%0d packets=%0d",errs,stalls,ends,pkts);
        $display("FRAMER64 PASS packets=%0d checked=%0d RXpairs=%0d TXpairStalls=%0d 1024B=128 contiguous TX/RX beats",pkts,checked,hpairs,stalls);
        $finish;
    end
endmodule
