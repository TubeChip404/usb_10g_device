`timescale 1ns/1ps
`default_nettype none
// An LBAD can arrive on any cycle of a second outgoing header. Its credit
// belongs to the replay only. Exercise both SSP credit pools independently.
module tb_usb3_tx_replay;
    import usb3_pkg::*;
    import usb3_crc_pkg::*;
    bit clk, rst=1, u0, cmd_valid, hp_valid, payload, ready=1;
    logic [31:0] cmd;
    wire cmd_ready, hp_ready, done, recovery;
    int sent, released, lrty, errors;
    always #4 clk = ~clk;
    usb3_link #(.WITH_FAST_TX_LC(1)) dut (
        .clk(clk), .rst(rst), .link_reset(1'b0), .u0(u0), .gen2_active(1'b1),
        .phy_rx_valid(1'b0), .phy_rx_data(0), .phy_rx_ctrl(4'd0),
        .phy_lc_valid(cmd_valid), .phy_lc_data(cmd), .phy_lc_ready(cmd_ready),
        .phy_tx_ready(ready), .phy_tx_lc_ready(1'b1), .rx_hp_release(1'b0),
        .tx_hp_valid(hp_valid), .tx_hp_ready(hp_ready),
        .tx_hp_dw0({27'd0,payload ? TYPE_DP : TYPE_TP}), .tx_hp_dw1(32'h00000180),
        .tx_hp_dw2(0), .tx_hp_dpp(payload), .tx_dpp_valid(1'b1),
        .tx_dpp_data(0), .tx_dpp_bytes(3'd0), .tx_dpp_last(1'b1),
        .tx_dpp_done(done), .recovery_req(recovery));
    always @(posedge clk) begin
        if (rst) begin sent=0; released=0; lrty=0; end
        else begin
            if (dut.tx_hp_send_done) sent++;
            if (dut.tx_state_q==dut.TX_LC1 && dut.tx_pipe_ready &&
                dut.lc_info_q==LCMD_LRTY) lrty++;
            if (done) released++;
            if (recovery) $fatal(1,"unexpected Recovery");
        end
    end
    task automatic lc(input logic [10:0] id);
        cmd={2{crc5_11(id),id}}; cmd_valid=1;
        @(posedge clk); if (!cmd_ready) $fatal(1,"LC blocked");
        @(negedge clk); cmd_valid=0;
    endtask
    task automatic start_link;
        rst=1; u0=0; ready=1; repeat(4) @(negedge clk);
        rst=0; u0=1; repeat(3) @(negedge clk);
        lc(11'h00f);
        for (int i=0;i<8;i++) lc(LCMD_LCRD | 11'(i));
        repeat(8) @(negedge clk);
        if (sent!=1) $fatal(1,"missing port capability");
        lc(LCMD_LGOOD); lc(LCMD_LCRD);
    endtask
    task automatic submit(input bit dp);
        hp_valid=1; payload=dp;
        do @(posedge clk); while (!hp_ready);
        @(negedge clk); hp_valid=0;
    endtask
    initial begin
        #200000; $fatal(1,"replay timeout");
    end
    initial begin
        for (int mode=0;mode<2;mode++) begin
            for (int phase=0;phase<5;phase++) begin
                start_link();
                submit(0);
                while (sent!=2) @(negedge clk);
                submit(mode[0]);
                while (dut.tx_state_q!=dut.TX_HP0) @(negedge clk);
                repeat(phase) @(negedge clk);
                lc(LCMD_LBAD);
                repeat(35) @(negedge clk);
                if (sent!=5 || lrty!=1 || released!=mode)
                    $fatal(1,"sent=%d lrty=%d done=%d",sent,lrty,released);
                lc(11'h001); lc(11'h002);
                lc(11'h081); lc(mode ? 11'h084 : 11'h082);
                if (dut.remote_credits_q!==4 || dut.remote_credits2_q!==4 ||
                    dut.lbad_t1_q!==0 || dut.lbad_t2_q!==0 || dut.tx_hp_count_q!==0) begin
                    $display("lost credit dp=%0d phase=%0d t1=%0d t2=%0d",mode,phase,
                             dut.remote_credits_q,dut.remote_credits2_q);
                    errors++;
                end
            end
        end
        // Lose U0 while the payload is queued behind a blocked TP.
        start_link(); ready=0; submit(0); submit(1);
        repeat(3) @(negedge clk);
        u0=0; repeat(6) @(negedge clk);
        if (released!=1) begin
            $display("queued DPH release count=%0d",released);
            errors++;
        end
        if (errors) $fatal(1,"%0d replay/abort failures",errors);
        $display("TX_REPLAY PASS"); $finish;
    end
endmodule
`default_nettype wire
