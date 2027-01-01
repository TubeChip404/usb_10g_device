// Replay the Gen 2 sequence 6/7 header-error case from the AX7325 capture.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_header_retry;
    import usb3_pkg::*;
    import usb3_crc_pkg::*;
    logic clk=0, rst=1, u0=0, v=0;
    logic [31:0] data=0;
    logic [3:0] ctrl=0;
    wire recovery, ack, hp;
    wire [31:0] ackword;
    int bad=0, rec=0, accepted=0;
    always #4 clk=~clk;
    usb3_link #(.WITH_FAST_TX_LC(1)) dut (
        .clk(clk),.rst(rst),.link_reset(1'b0),.u0(u0),.gen2_active(1'b1),
        .phy_rx_valid(v),.phy_rx_data(data),.phy_rx_ctrl(ctrl),
        .phy_lc_valid(1'b0),.phy_lc_data(32'b0),.phy_tx_ready(1'b1),
        .phy_tx_lc_valid(ack),.phy_tx_lc_ready(1'b1),.phy_tx_lc_data(ackword),
        .rx_hp_valid(hp),.rx_hp_release(hp),.tx_hp_valid(1'b0),
        .tx_hp_dw0(0),.tx_hp_dw1(0),.tx_hp_dw2(0),.tx_hp_dpp(1'b0),
        .tx_dpp_valid(1'b0),.tx_dpp_data(0),.tx_dpp_bytes(3'd0),.tx_dpp_last(1'b0),
        .recovery_req(recovery));
    always @(posedge clk) begin
        if (ack && ackword[10:0]==LCMD_LBAD) bad++;
        if (recovery) rec++;
        if (hp) accepted++;
        if (dut.rx_hdr_tail) $display("hseq=%d crc=%04h expected=%04h LCW ok=%b wait=%b",dut.rx_hdr_seq,dut.rx_word_data_q[15:0],dut.rx_hdr_crc16_expected,dut.rx_hdr_lcw_ok,dut.lbad_wait_q);
    end
    task automatic word(input logic [31:0] d,input logic [3:0] c);
        @(negedge clk); data=d; ctrl=c; v=1;
    endtask
    task automatic idle(input integer n);
        @(negedge clk);v=0; repeat(n) @(negedge clk);
    endtask
    task automatic lc(input logic [10:0] info);
        word(FRAMING_SLC,15);word({2{crc5_11(info),info}},0);
    endtask
    task automatic header(input logic [31:0] a,b,c,d);
        word(FRAMING_SHP,15);word(a,0);word(b,0);word(c,0);word(d,0);
    endtask
    initial begin
        idle(5);rst=0;u0=1;idle(2);lc(LCMD_LGOOD|11'hf);
        for(int i=0;i<6;i++) begin
            logic [10:0] info;
            info=11'(i);
            header(32'h16000004,32'h00846181,32'h08000000,{crc5_11(info),info,16'h3806});
        end
        idle(4);
        if (accepted!=6 || rec || bad) $fatal(1,"initial headers");
        // DW2[5] flipped. The following header is already in flight when LBAD leaves.
        header(32'h16000008,32'h0400621f,32'h08000020,32'h9006a39c);
        word(FRAMING_SDP,15); repeat(257) word(32'hdeadc0de,0);word(FRAMING_END,15);
        header(32'h16000004,32'h00a36181,32'h08000000,32'h68070f24);
        idle(4);
        if (accepted!=6 || bad!=1 || rec || dut.rx_seq_q!=6 || !dut.lbad_wait_q)
            $fatal(1,"waiting for LRTY: hp=%0d bad=%0d rec=%0d",accepted,bad,rec);
        lc(LCMD_LRTY);
        header(32'h16000008,32'h0400621f,32'h08000000,32'hc206a39c);
        word(FRAMING_EDB,15);
        header(32'h16000004,32'h00a36181,32'h08000000,32'h3a070f24);
        idle(6);
        if(accepted!=8 || bad!=1 || rec || dut.rx_seq_q!=8 || dut.lbad_wait_q)
            $fatal(1,"replay: hp=%0d bad=%0d rec=%0d",accepted,bad,rec);
        // A genuine sequence skip outside retry still requests Recovery.
        header(32'h16000004,32'h00a361c1,32'h08000000,32'h9809bd1a);
        idle(6); if(rec!=1 || accepted!=8) $fatal(1,"missed genuine sequence error");
        $display("HEADER_RETRY PASS");$finish;
    end
endmodule
`default_nettype wire
