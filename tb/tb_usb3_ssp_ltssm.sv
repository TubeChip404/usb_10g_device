//==============================================================================
// Module Name  : tb_usb3_ssp_ltssm
// Description  : Self-checking testbench for USB 3.2 SuperSpeedPlus Polling
//                (SCD1/SCD2 + LBPM PortMatch/PortConfig) and dual-speed LTSSM
//                negotiation:
//                  1. Gen 2x1 host <-> Gen 2x1 device: completes SCD1, SCD2,
//                     LBPM PHY Capability & PHY Ready, asserts gen2=1.
//                  2. Gen 1x1 host (plain 10 us Polling.LFPS) <-> Gen 2x1
//                     device: detects 16 plain Polling.LFPS bursts, asserts
//                     ss_fallback=1 and gen2=0 (clean 5 Gbps fallback).
//                  3. Gen 1x1 SSP host (SCD1/SCD2 + LBPM cap=0x00) <-> Gen 2x1
//                     device: negotiates highest common speed (gen2=0, done=1).
// Clock Domain : clk (125 MHz, TIMER_SCALE=125 for fast simulation).
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`timescale 1ns / 1ps

module tb_usb3_ssp_ltssm;
    localparam int SCALE = 125;

    logic clk = 1'b0;
    always #4 clk = ~clk;

    logic rst = 1'b1;
    logic start_dev = 1'b0;
    logic start_host_g2 = 1'b0;
    logic start_host_g1_ssp = 1'b0;
    logic plain_host_en = 1'b0;
    logic [1:0] host_mode = 2'd0; // 0=Gen2 SSP, 1=Gen1 plain, 2=Gen1 SSP

    wire dev_tx_act, dev_tx_lfps, dev_done, dev_fb, dev_fail, dev_gen2;
    wire [3:0] dev_st;

    wire h2_tx_act, h2_tx_lfps, h2_done, h2_fb, h2_fail, h2_gen2;
    wire h1s_tx_act, h1s_tx_lfps, h1s_done, h1s_fb, h1s_fail, h1s_gen2;
    wire plain_tx_lfps;

    wire host_tx_lfps = (host_mode == 2'd0) ? (h2_tx_act ? h2_tx_lfps : 1'b0) :
                        (host_mode == 2'd1) ? plain_tx_lfps :
                                              (h1s_tx_act ? h1s_tx_lfps : 1'b0);

    // Device RX idle = ~host_tx_lfps; Host RX idle = ~(dev_tx_act & dev_tx_lfps).
    wire dev_rx_idle  = ~host_tx_lfps;
    wire host_rx_idle = ~(dev_tx_act & dev_tx_lfps);

    usb3_ssp_polling #(
        .SYS_CLK_HZ   (125_000_000),
        .TIMER_SCALE  (SCALE),
        .GEN2_CAPABLE (1'b1)
    ) u_dev (
        .clk         (clk),
        .rst         (rst),
        .start       (start_dev),
        .rx_idle     (dev_rx_idle),
        .tx_active   (dev_tx_act),
        .tx_lfps     (dev_tx_lfps),
        .done        (dev_done),
        .ss_fallback (dev_fb),
        .fail        (dev_fail),
        .gen2        (dev_gen2),
        .state       (dev_st)
    );

    usb3_ssp_polling #(
        .SYS_CLK_HZ   (125_000_000),
        .TIMER_SCALE  (SCALE),
        .GEN2_CAPABLE (1'b1)
    ) u_host_g2 (
        .clk         (clk),
        .rst         (rst),
        .start       (start_host_g2),
        .rx_idle     (host_rx_idle),
        .tx_active   (h2_tx_act),
        .tx_lfps     (h2_tx_lfps),
        .done        (h2_done),
        .ss_fallback (h2_fb),
        .fail        (h2_fail),
        .gen2        (h2_gen2),
        .state       ()
    );

    usb3_ssp_polling #(
        .SYS_CLK_HZ   (125_000_000),
        .TIMER_SCALE  (SCALE),
        .GEN2_CAPABLE (1'b0)
    ) u_host_g1_ssp (
        .clk         (clk),
        .rst         (rst),
        .start       (start_host_g1_ssp),
        .rx_idle     (host_rx_idle),
        .tx_active   (h1s_tx_act),
        .tx_lfps     (h1s_tx_lfps),
        .done        (h1s_done),
        .ss_fallback (h1s_fb),
        .fail        (h1s_fail),
        .gen2        (h1s_gen2),
        .state       ()
    );

    usb3_ssp_scd_gen #(
        .SYS_CLK_HZ  (125_000_000),
        .TIMER_SCALE (SCALE)
    ) u_host_plain (
        .clk     (clk),
        .rst     (rst),
        .enable  (plain_host_en),
        .mode    (2'd0), // plain 10 us Polling.LFPS
        .tx_lfps (plain_tx_lfps),
        .count   ()
    );

    int err_cnt = 0;
    task automatic check(input logic cond, input string msg);
        if (!cond) begin
            $display("[FAIL] %0t: %s", $time, msg);
            err_cnt++;
        end
    endtask

    initial begin
        // --- Test 1: Gen 2x1 Host <-> Gen 2x1 Device ---
        host_mode = 2'd0;
        rst = 1'b1;
        repeat (5) @(posedge clk);
        rst = 1'b0;
        start_dev = 1'b1;
        start_host_g2 = 1'b1;

        begin : t1
            int cyc = 0;
            while (!(dev_done && h2_done) && !dev_fail && !h2_fail && cyc < 50000) begin
                @(posedge clk); cyc++;
            end
            check(dev_done && h2_done, "Test1: Gen2<->Gen2 both reached DONE");
            check(dev_gen2 && h2_gen2, "Test1: Gen2<->Gen2 negotiated gen2=1");
            check(!dev_fb && !dev_fail, "Test1: no fallback or fail");
            $display("Test1 (Gen2<->Gen2) done in %0d cycles", cyc);
        end

        // --- Test 2: Gen 1 Plain Host <-> Gen 2x1 Device (SS Fallback) ---
        start_dev = 1'b0; start_host_g2 = 1'b0;
        host_mode = 2'd1;
        repeat (10) @(posedge clk);
        start_dev = 1'b1;
        plain_host_en = 1'b1;

        begin : t2
            int cyc = 0;
            while (!dev_fb && !dev_done && !dev_fail && cyc < 50000) begin
                @(posedge clk); cyc++;
            end
            check(dev_fb, "Test2: Gen1 plain host triggered ss_fallback");
            check(!dev_gen2 && !dev_fail, "Test2: gen2=0 on SS fallback");
            $display("Test2 (Gen1 plain fallback) done in %0d cycles", cyc);
        end

        // --- Test 3: Gen 1 SSP Host <-> Gen 2x1 Device (Common Cap = Gen 1) ---
        start_dev = 1'b0; plain_host_en = 1'b0;
        host_mode = 2'd2;
        repeat (10) @(posedge clk);
        start_dev = 1'b1;
        start_host_g1_ssp = 1'b1;

        begin : t3
            int cyc = 0;
            while (!(dev_done && h1s_done) && !dev_fail && !h1s_fail && cyc < 50000) begin
                @(posedge clk); cyc++;
            end
            check(dev_done && h1s_done, "Test3: Gen1-SSP<->Gen2 both reached DONE");
            check(!dev_gen2 && !h1s_gen2, "Test3: highest common capability = Gen 1 (gen2=0)");
            $display("Test3 (Gen1-SSP<->Gen2) done in %0d cycles", cyc);
        end

        if (err_cnt == 0) begin
            $display("SSP_LTSSM PASS");
            $finish;
        end else begin
            $fatal(1, "SSP_LTSSM FAIL (%0d errors)", err_cnt);
        end
    end
endmodule
