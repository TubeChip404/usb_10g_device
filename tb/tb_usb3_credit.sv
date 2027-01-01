`timescale 1ns/1ps
module tb_usb3_credit;
    import usb3_pkg::*;
    import usb3_crc_pkg::*;
    bit clk=0,rst=1,u0=0,v=0,ready=1;
    logic [1:0] hold_count=0;
    logic [31:0] data;
    logic [3:0] ctrl;
    wire recovery,ack,hp;
    wire [31:0] cmd;
    int t2=0,t1=0,lg=0;
    always #4 clk=!clk;
    usb3_link #(.WITH_FAST_TX_LC(1)) dut (
      .clk(clk),.rst(rst),.link_reset(1'b0),.u0(u0),.gen2_active(1'b1),.t2_hold(hold_count),
      .phy_rx_valid(v),.phy_rx_data(data),.phy_rx_ctrl(ctrl),.phy_lc_valid(1'b0),.phy_lc_data(32'b0),.phy_tx_ready(1'b1),
      .phy_tx_lc_valid(ack),.phy_tx_lc_ready(ready),.phy_tx_lc_data(cmd),.rx_hp_valid(hp),.rx_hp_release(hp),
      .tx_hp_valid(1'b0),.tx_hp_dw0(0),.tx_hp_dw1(0),.tx_hp_dw2(0),.tx_hp_dpp(1'b0),
      .tx_dpp_valid(1'b0),.tx_dpp_data(0),.tx_dpp_bytes(3'd0),.tx_dpp_last(1'b0),.recovery_req(recovery));
    always @(posedge clk) begin
      if (rst) begin t1=0;t2=0;lg=0;end
      else if(ack && ready) begin
        if((cmd[10:0]&11'h7fc)==11'h084) begin
            if(cmd[1:0]!==t2[1:0]) $fatal(1,"out-of-order T2");t2++;
        end
        else if((cmd[10:0]&11'h7fc)==11'h080) t1++;
        else if(cmd[10:4]==0) lg++;
      end
      if(!rst && recovery) $fatal(1,"unexpected recovery");
    end
    task automatic word(input logic [31:0] d,input logic [3:0] c);
      @(negedge clk); data=d;ctrl=c;v=1;
    endtask
    task automatic idle(input int n);
      @(negedge clk);v=0;repeat(n) @(negedge clk);
    endtask
    // These are header-credit tests. DPP CRC is checked separately by the
    // wide endpoint test; an arbitrary payload tail must not affect LCRD2.
    task automatic send_dp(input int i,input logic [31:0] dw1);
        logic [10:0] seq;logic [15:0] crc;seq=i;
        crc=crc16_word(crc16_word(crc16_word(16'hffff,32'h16000008),dw1),32'h08000000);
        word(FRAMING_SHP,15);word(32'h16000008,0);word(dw1,0);word(32'h08000000,0);
        word({crc5_11(seq),seq,crc16_value(crc)},0);
        word(FRAMING_SDP,15);repeat((dw1[31:16]>>2)+1) word(32'hdeadbeef,0);word(FRAMING_END,15);
        idle(6);
    endtask
    initial begin
        for(int h=0;h<4;h++) begin
            rst=1;u0=0;hold_count=h;idle(8);rst=0;u0=1;idle(15);
            if(t1!=4 || t2!=4 || lg!=1) $fatal(1,"advertisement");
            word(FRAMING_SLC,15);word({2{crc5_11(11'hf),11'hf}},0);
            for(int i=0;i<6;i++) begin
                send_dp(i,32'h0400621f);
                if(lg!=2+i || t2!=4+((i+1>h)?i+1-h:0)) $fatal(1,"count h=%d t2=%d lg=%d",h,t2,lg);
            end
            ready=0;idle(520); if(t2!=10-h) $fatal(1,"LC blocked");
            ready=1;idle(12); if(t2!=10 || t1!=4 || lg!=7) $fatal(1,"credit leak");
            send_dp(6,32'h0400621f);
            send_dp(7,32'h0010621f);
            idle(4);if(t2!=12 || lg!=9) $fatal(1,"short packet did not release T2");
            send_dp(8,32'h0400621f);
            u0=0;idle(16);t1=0;t2=0;lg=0;u0=1;idle(16);
            if(t1!=4 || t2!=4 || lg!=1) $fatal(1,"incorrect advertisement after recovery");
        end
        $display("CREDIT PASS 0..3 hold, initial ads, LGOOD, backpressure, expiry, rotation, short and recovery");$finish;
    end
endmodule
