//==============================================================================
// Module Name  : tb_usb3_gtx10g_init
// Description  : Self-checking testbench for dual-rate Kintex-7 GTXE2 QPLL
//                initialization and dynamic SSC RXCDR_CFG DRP loader
//                (usb3_gtx10g_tx_init and usb3_gtx10g_rx_init).
//                Verifies:
//                  1. Power-up QPLL/TX/RX init writes RXCDR_CFG_GEN1 across
//                     DRP 9'h0A8..9'h0AC while preserving 9'h0AC[15:8].
//                  2. Switching rate_10g 0 -> 1 automatically triggers GTRXRESET
//                     and writes RXCDR_CFG_GEN2 across DRP 9'h0A8..9'h0AC.
//                  3. Switching rate_10g 1 -> 0 reloads RXCDR_CFG_GEN1 cleanly.
// Clock Domain : clk (125 MHz).
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`timescale 1ns / 1ps

module tb_usb3_gtx10g_init;
    localparam logic [71:0] CDR_G1 = 72'h0388008BFF40200008;
    localparam logic [71:0] CDR_G2 = 72'h0380008BFF10200010;

    logic clk = 1'b0;
    always #4 clk = ~clk;

    logic rst = 1'b1;
    logic tx_restart = 1'b0, rx_restart = 1'b0;
    logic rate_10g = 1'b0;
    logic pll_lock = 1'b0;
    logic tx_reset_done = 1'b0, rx_reset_done = 1'b0;

    wire pll_reset, gttxreset, txuserrdy, tx_ready;
    wire gtrxreset, rxpd, rxuserrdy, drp_busy, drp_en, drp_we, rx_ready;
    wire [8:0]  drp_addr;
    wire [15:0] drp_di;
    logic       drp_rdy = 1'b0;
    logic [15:0] drp_do = 16'd0;

    // Simulated GTXE2 DRP registers 0x0A8..0x0AC (pre-seed 0x0AC[15:8] = 8'hA5) and 0x088.
    logic [15:0] drp_mem [0:4];
    logic [15:0] drp_div = 16'h0011;
    logic [15:0] drp_eq = 16'h0000;
    int err_cnt = 0;

    usb3_gtx10g_tx_init u_tx_init (
        .clk           (clk),
        .rst           (rst),
        .restart       (tx_restart),
        .pll_lock      (pll_lock),
        .tx_reset_done (tx_reset_done),
        .pll_reset     (pll_reset),
        .gttxreset     (gttxreset),
        .txuserrdy     (txuserrdy),
        .ready         (tx_ready)
    );

    // Exercise the production defaults, independently of the expected values.
    usb3_gtx10g_rx_init u_rx_init (
        .clk           (clk),
        .rst           (rst),
        .restart       (rx_restart),
        .cdr_ovrd_en   (1'b0),
        .rate_10g      (rate_10g),
        .pll_lock      (pll_lock),
        .rx_reset_done (rx_reset_done),
        .drp_rdy       (drp_rdy),
        .drp_do        (drp_do),
        .gtrxreset     (gtrxreset),
        .rxpd          (rxpd),
        .rxuserrdy     (rxuserrdy),
        .drp_busy      (drp_busy),
        .drp_en        (drp_en),
        .drp_we        (drp_we),
        .drp_addr      (drp_addr),
        .drp_di        (drp_di),
        .ready         (rx_ready)
    );

    task automatic check(input logic cond, input string msg);
        if (!cond) begin
            $display("[FAIL] %0t: %s", $time, msg);
            err_cnt++;
        end
    endtask

    int c_pll = 0, c_tx = 0, c_rx = 0;
    always_ff @(posedge clk) begin
        if (pll_reset) begin pll_lock <= 1'b0; c_pll <= 0; end
        else if (c_pll < 10) c_pll <= c_pll + 1;
        else pll_lock <= 1'b1;

        if (gttxreset || !txuserrdy) begin tx_reset_done <= 1'b0; c_tx <= 0; end
        else if (c_tx < 12) c_tx <= c_tx + 1;
        else tx_reset_done <= 1'b1;

        if (gtrxreset || !rxuserrdy || rxpd) begin rx_reset_done <= 1'b0; c_rx <= 0; end
        else if (c_rx < 15) c_rx <= c_rx + 1;
        else rx_reset_done <= 1'b1;

        drp_rdy <= 1'b0;
        if (drp_en) begin
            drp_rdy <= 1'b1;
            if (drp_addr >= 9'h0A8 && drp_addr <= 9'h0AC) begin
                if (drp_we) drp_mem[drp_addr - 9'h0A8] <= drp_di;
                else        drp_do <= drp_mem[drp_addr - 9'h0A8];
            end else if (drp_addr == 9'h029 && drp_we) begin
                drp_eq <= drp_di;
            end else if (drp_addr == 9'h088) begin
                if (drp_we) drp_div <= drp_di;
                else        drp_do  <= drp_div;
            end
        end
    end

    wire [71:0] loaded_cdr_w = {drp_mem[4][7:0], drp_mem[3], drp_mem[2], drp_mem[1], drp_mem[0]};

    task automatic check_profile(input logic gen2);
        check(loaded_cdr_w === (gen2 ? CDR_G2 : CDR_G1), "RXCDR_CFG");
        check(drp_mem[4][15:8] === 8'hA5, "CDR reserved bits");
        check(drp_div === (gen2 ? 16'h0010 : 16'h0011), "RXOUT_DIV and preserved bits");
        check(drp_eq === (gen2 ? 16'h0954 : 16'h0904), "RX_DFE_LPM_CFG");
        check(!drp_busy && !gtrxreset && rxuserrdy, "ready after reset and DRP");
    endtask

    initial begin
        for (int i = 0; i < 4; i++) drp_mem[i] = 16'h0000;
        drp_mem[4] = 16'hA500;

        repeat (5) @(posedge clk);
        rst = 1'b0;

        // 1. Wait initial Gen 1 init.
        begin : w_g1
            automatic int cyc = 0;
            while (!(tx_ready && rx_ready) && cyc < 500) begin @(posedge clk); cyc++; end
            check(tx_ready && rx_ready, "Initial Gen 1 TX+RX ready");
            check_profile(1'b0);
            $display("Gen 1 init done in %0d cycles, CDR=%h", cyc, loaded_cdr_w);
        end

        // 2. Switch to Gen 2 (10 Gbps).
        @(posedge clk);
        rate_10g <= 1'b1;
        repeat (2) @(posedge clk);
        check(!rx_ready, "RX drops ready on 5G->10G rate switch");
        check(tx_ready,  "TX stays ready across RX rate switch");

        begin : w_g2
            automatic int cyc = 0;
            while (!rx_ready && cyc < 500) begin @(posedge clk); cyc++; end
            check(rx_ready, "Gen 2 RX ready after DRP reload");
            check_profile(1'b1);
            $display("Gen 2 switch done in %0d cycles, CDR=%h", cyc, loaded_cdr_w);
        end

        // 3. Switch back to Gen 1 (5 Gbps).
        @(posedge clk);
        rate_10g <= 1'b0;
        repeat (2) @(posedge clk);
        check(!rx_ready, "RX drops ready on 10G->5G fallback");

        begin : w_g1_back
            automatic int cyc = 0;
            while (!rx_ready && cyc < 500) begin @(posedge clk); cyc++; end
            check(rx_ready, "Gen 1 fallback RX ready");
            check_profile(1'b0);
            $display("Gen 1 fallback done in %0d cycles, CDR=%h", cyc, loaded_cdr_w);
        end

        // Abort a partly written Gen 2 profile and check that every field
        // returns to Gen 1 before the receiver is enabled again.
        @(negedge clk); rate_10g = 1;
        begin : interrupt_reload
            automatic int cyc = 0;
            while (!(drp_en && drp_we && drp_addr == 9'h0AA) && cyc < 500) begin
                @(negedge clk); cyc++;
            end
            check(cyc < 500 && !rx_ready && gtrxreset, "interrupted while in reset");
            rate_10g = 0;
            cyc = 0;
            while (!rx_ready && cyc < 500) begin @(negedge clk); cyc++; end
            check(rx_ready, "ready after interrupted switch");
            check_profile(1'b0);
        end
        if (err_cnt == 0) begin
            $display("GTX10G_INIT PASS");
            $finish;
        end else begin
            $fatal(1, "GTX10G_INIT FAIL (%0d errors)", err_cnt);
        end
    end
endmodule
