`timescale 1ns/1ps
`default_nettype none
module tb_usb3_gtx10g_buf_init;
    logic clk = 0, rst = 1, training = 0;
    wire buf_reset;
    always #4 clk = !clk;
    usb3_gtx10g_buf_init dut (.*);
    task automatic check_run(input int cycles);
        for (int i=0; i<cycles; i++) begin
            @(negedge clk);
            if (buf_reset !== (training && !rst && i>=65536 && i<65552))
                $fatal(1,"cycle=%0d rst=%b training=%b reset=%b",i,rst,training,buf_reset);
        end
    endtask
    initial begin
        check_run(4);
        rst=0; training=1; check_run(65400);
        training=0; check_run(256);
        training=1; check_run(270000); // counter saturates, no second reset
        training=0; check_run(70000);  // U0 or Recovery
        training=1; check_run(65540);
        rst=1; check_run(4);          // abort during the pulse
        rst=0; check_run(66000);
        $display("GTX_BUF_INIT PASS");
        $finish;
    end
endmodule
`default_nettype wire
