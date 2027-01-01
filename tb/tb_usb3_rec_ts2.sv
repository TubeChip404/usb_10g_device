// Replay local Recovery timing relative to ILA trigger 4096 (AX7325, 09:48).
// Command-only experiment: retraining is not a substitute for
// observing the peer's real SDS/Idle. A silent peer must still time out.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_rec_ts2;
    bit clk=0,rst=1,start=0,done=0,ts1=0,ts2=0,hs=0,request=0,guard=0,stream=0;
    logic [7:0] cfg=0;
    wire [4:0] st;
    wire gen2,link_reset,tx2,keep;
    always #4 clk=!clk;
    usb3_ltssm #(.GEN2_CAPABLE(1),.TIMER_SCALE(125)) dut(
        .clk(clk),.rst(rst),.lfps_tx_count(16'd0),.lfps_rx_polling(1'b0),.lfps_rx_u1_exit(1'b0),
        .lfps_rx_u2_exit(1'b0),.rx_idle(1'b0),.lfps_rx_ping(1'b0),.lfps_rx_reset(1'b0),
        .lfps_tx_burst(1'b0),.ts_active(1'b0),.ts_tx_done(done),.ts_rx_ts1(ts1),.ts_rx_ts1_inv(1'b0),
        .ts_rx_ts2(ts2),.ts_rx_ts2_link_cfg(cfg),.idle_handshake_done(hs),.phy_ready(1'b1),
        .ssp_done(start),.ssp_fallback(1'b0),.ssp_fail(1'b0),.ssp_gen2(1'b1),
        .directed_recovery(request),.link_activity(1'b1),.lgo_u1(1'b0),.lgo_u2(1'b0),.lgo_u3(1'b0),
        .lpma(1'b0),.tx_pending(1'b0),.u2_timeout(8'd0),.directed_loopback(1'b0),.loopback_capable(1'b0),
        .remote_wakeup_req(1'b0),.rec_ts2_retry(guard),.rx_stream_active(stream),.state(st),.gen2_active(gen2),
        .link_reset(link_reset),.ts_start_ts2(tx2),.rx_keep(keep));
    task automatic tick; @(negedge clk); endtask
    task automatic check(input int expected);
        if(st!==expected[4:0]) $fatal(1,"state=%d expected=%d",st,expected);
    endtask
    task automatic train;
        rst=1;repeat(5)tick();rst=0;tick();check(1);start=1;tick();start=0;check(2);
        done=1;tick();check(3);ts1=1;tick();ts1=0;check(4);ts2=1;tick();check(4);
        tick();check(5);ts2=0;done=0;hs=1;tick();hs=0;check(6);
        if(!gen2 || link_reset)$fatal(1,"Gen 2 training");
    endtask
    task automatic replay(input bit enable_retry,input int scenario);
        bit hot;
        hot=(scenario==5);
        guard=enable_retry;cfg=0;request=1;tick();request=0;check(7);
        for(int c=0;c<=184;c++) begin
            if(c==92) check(8);
            if(c==156) check(9);
            if(c==157 && hot) begin check(14);return;end
            if(link_reset)$fatal(1,"unexpected reset at %d",c);
            done=c==36||c==63||c==91||c==129||c==155;
            ts1=c==86||c==99;
            ts2=c==121||c==138||c==151||c==164||c==177;
            cfg=hot?8'h01:8'h00;
            tick();
        end
        ts1=0;ts2=0;done=0;check(9);if(!keep)$fatal(1,"lost post-SDS RX keep");
        if(scenario!=0) begin
            stream=(scenario==3);
            for(int c=0;c<300 && st==9;c++) begin
                ts2=scenario!=4 && (c%14)==0;tick();
                if(!gen2 || link_reset)$fatal(1,"unexpected reset");
            end
            ts2=0;stream=0;
            if(enable_retry && (scenario==1 || scenario==2)) begin
                check(8);ts2=1;tick();ts2=0;
                repeat(25)tick();done=1;tick();check(8);done=0;
                repeat(25)tick();done=1;tick();check(9);done=0;
            end else check(9);
        end
        if(scenario==2 || scenario==4) begin
            for(int c=0;c<2300 && st==9;c++) begin ts2=scenario!=4 && (c%14)==0;tick();end
            ts2=0;check(10);if(!link_reset)$fatal(1,"missing timeout reset");
        end else begin
            hs=1;tick();hs=0;check(6);if(!gen2 || link_reset)$fatal(1,"rate changed");
        end
    endtask
    initial begin
        train();replay(1,0);replay(1,1);replay(1,3);replay(1,2);
        train();replay(0,2);train();replay(1,4);train();replay(1,5);
        $display("REC_TS2 PASS: normal, retry once, SDS, disabled, timeout, silent peer and hot reset");$finish;
    end
endmodule
`default_nettype wire
