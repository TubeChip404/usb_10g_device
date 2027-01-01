//==============================================================================
// Module Name  : usb3_gtx10g_init (usb3_gtx10g_tx_init and usb3_gtx10g_rx_init)
// Description  : Dual-rate (5 Gbps Gen 1 / 10 Gbps Gen 2) reset and dynamic
//                RXCDR_CFG DRP reconfiguration sequencing for Kintex-7 GTXE2
//                with QPLL @ 10.0 GHz.
//                - TX init: QPLL reset, wait QPLLLOCK, 500 ns delay, release
//                  GTTXRESET, assert TXUSERRDY, wait TXRESETDONE.
//                - RX init: waits QPLLLOCK, writes the rate-appropriate 72-bit
//                  SSC-tolerant RXCDR_CFG across DRP 9'h0A8..9'h0AC (preserving
//                  reserved bits [15:8] of 9'h0AC via read-modify-write), then
//                  releases GTRXRESET, asserts RXUSERRDY, and waits RXRESETDONE.
//                - Any change in rate_10g automatically triggers RX DRP reload
//                  and GTRXRESET re-initialization so the CDR locks cleanly at
//                  the newly negotiated 5G or 10G rate with SSC.
// Clock Domain : clk (sys_clk, 125 MHz).
// Reset Type   : rst, active-high synchronous.
// Latency      : Registered deglitched outputs; watchdog-protected FSMs.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gtx10g_tx_init (
    input  wire clk,
    input  wire rst,
    input  wire restart,
    input  wire pll_lock,
    input  wire tx_reset_done,
    output wire pll_reset,
    output wire gttxreset,
    output wire txuserrdy,
    output wire ready
);
    localparam logic [2:0] ST_POWER           = 3'd0;
    localparam logic [2:0] ST_WAIT_PLL        = 3'd1;
    localparam logic [2:0] ST_WAIT_INIT       = 3'd2;
    localparam logic [2:0] ST_WAIT_RESET_DONE = 3'd3;
    localparam logic [2:0] ST_READY           = 3'd4;
    localparam logic [16:0] WATCHDOG_MAX      = 17'd125000; // 1 ms @ 125 MHz

    (* ASYNC_REG = "TRUE" *) logic pll_lock_s1_q, pll_lock_s2_q;
    (* ASYNC_REG = "TRUE" *) logic tx_done_s1_q, tx_done_s2_q;
    logic [2:0]  state_q;
    logic [7:0]  delay_q;
    logic [16:0] watchdog_q;
    logic        pll_reset_q;
    logic        gttxreset_q;
    logic        txuserrdy_q;

    assign pll_reset = pll_reset_q;
    assign gttxreset = gttxreset_q;
    assign txuserrdy = txuserrdy_q;
    assign ready     = (state_q == ST_READY);

    always_ff @(posedge clk) begin
        if (rst) begin
            pll_lock_s1_q <= 1'b0;
            pll_lock_s2_q <= 1'b0;
            tx_done_s1_q  <= 1'b0;
            tx_done_s2_q  <= 1'b0;
            state_q       <= ST_POWER;
            delay_q       <= 8'd0;
            watchdog_q    <= 17'd0;
            pll_reset_q   <= 1'b1;
            gttxreset_q   <= 1'b1;
            txuserrdy_q   <= 1'b0;
        end else begin
            pll_lock_s1_q <= pll_lock;
            pll_lock_s2_q <= pll_lock_s1_q;
            tx_done_s1_q  <= tx_reset_done;
            tx_done_s2_q  <= tx_done_s1_q;

            pll_reset_q <= (state_q == ST_POWER);
            gttxreset_q <= (state_q == ST_POWER) | (state_q == ST_WAIT_PLL) |
                           (state_q == ST_WAIT_INIT);
            txuserrdy_q <= (state_q == ST_WAIT_RESET_DONE) | (state_q == ST_READY);

            if (restart || ((state_q != ST_READY) && (watchdog_q == WATCHDOG_MAX))) begin
                state_q    <= ST_POWER;
                delay_q    <= 8'd0;
                watchdog_q <= 17'd0;
            end else begin
                if (state_q == ST_READY) begin
                    watchdog_q <= 17'd0;
                end else begin
                    watchdog_q <= watchdog_q + 17'd1;
                end
                case (state_q)
                    ST_POWER: begin
                        if (delay_q == 8'd63) begin
                            state_q <= ST_WAIT_PLL;
                            delay_q <= 8'd0;
                        end else begin
                            delay_q <= delay_q + 8'd1;
                        end
                    end
                    ST_WAIT_PLL: begin
                        if (pll_lock_s2_q) begin
                            state_q <= ST_WAIT_INIT;
                            delay_q <= 8'd0;
                        end
                    end
                    ST_WAIT_INIT: begin
                        if (delay_q == 8'd63) begin
                            state_q <= ST_WAIT_RESET_DONE;
                            delay_q <= 8'd0;
                        end else begin
                            delay_q <= delay_q + 8'd1;
                        end
                    end
                    ST_WAIT_RESET_DONE: begin
                        if (tx_done_s2_q) begin
                            state_q <= ST_READY;
                        end
                    end
                    default: begin
                        state_q <= ST_READY;
                    end
                endcase
            end
        end
    end

endmodule


module usb3_gtx10g_rx_init #(
    // Gen 1 (5 Gbps, RXOUT_DIV=2, 8b/10b, SSC 0/-5000 ppm)
    parameter logic [71:0] RXCDR_CFG_GEN1 = 72'h0388008BFF40200008,
    // Gen 2 (10 Gbps, RXOUT_DIV=1, 128b/132b, SSC 0/-5000 ppm @ 33 kHz):
    // Keep the AX7325 top-level baseline; idle trials did not establish a
    // repeatable advantage for the experimental DRP 0x0AB=0x8800 setting.
    parameter logic [71:0] RXCDR_CFG_GEN2  = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2 = 1'b1
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        restart,
    input  wire        cdr_ovrd_en,
    input  wire        rate_10g,
    input  wire        pll_lock,
    input  wire        rx_reset_done,
    input  wire        drp_rdy,
    input  wire [15:0] drp_do,
    output wire        gtrxreset,
    output wire        rxpd,
    output wire        rxuserrdy,
    output wire        drp_busy,
    output wire        drp_en,
    output wire        drp_we,
    output wire [8:0]  drp_addr,
    output wire [15:0] drp_di,
    output wire        ready
);
    // GTXE2_CHANNEL DRP addresses for RXCDR_CFG[71:0] (UG476 Table C-1).
    localparam logic [8:0] ADDR_CDR_A = 9'h0A8; // [15:0]
    localparam logic [8:0] ADDR_CDR_B = 9'h0A9; // [31:16]
    localparam logic [8:0] ADDR_CDR_C = 9'h0AA; // [47:32]
    localparam logic [8:0] ADDR_CDR_D = 9'h0AB; // [63:48]
    localparam logic [8:0] ADDR_CDR_E = 9'h0AC; // [7:0] = RXCDR_CFG[71:64], [15:8] reserved
    localparam logic [8:0] ADDR_DIV   = 9'h088; // [2:0] = RXOUT_DIV (0=/1, 1=/2), [6:4] = TXOUT_DIV
    localparam logic [8:0] ADDR_LPM   = 9'h029; // RX_DFE_LPM_CFG: 16'h0954 (DFE), 16'h0904 (LPM)

    localparam logic [3:0] ST_POWER           = 4'd0;
    localparam logic [3:0] ST_WAIT_INIT       = 4'd1;
    localparam logic [3:0] ST_DRP_WR_A        = 4'd2;
    localparam logic [3:0] ST_DRP_WR_B        = 4'd3;
    localparam logic [3:0] ST_DRP_WR_C        = 4'd4;
    localparam logic [3:0] ST_DRP_WR_D        = 4'd5;
    localparam logic [3:0] ST_DRP_RD_E        = 4'd6;
    localparam logic [3:0] ST_DRP_WR_E        = 4'd7;
    localparam logic [3:0] ST_DRP_WAIT        = 4'd8;
    localparam logic [3:0] ST_WAIT_RESET_DONE = 4'd9;
    localparam logic [3:0] ST_READY           = 4'd10;
    localparam logic [3:0] ST_DRP_RD_DIV      = 4'd11;
    localparam logic [3:0] ST_DRP_WR_DIV      = 4'd12;
    localparam logic [3:0] ST_DRP_WR_LPM      = 4'd13;

    localparam logic [19:0] WATCHDOG_MAX = 20'd500000; // 4 ms @ 125 MHz

    (* ASYNC_REG = "TRUE" *) logic pll_lock_s1_q, pll_lock_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_done_s1_q, rx_done_s2_q;

    logic [3:0]  state_q;
    logic [3:0]  drp_next_q;
    logic        drp_is_read_e_q;
    logic        drp_is_read_div_q;
    logic [7:0]  delay_q;
    logic [19:0] watchdog_q;
    logic        rate_latched_q;
    logic [7:0]  cdr_e_hi_q;
    logic [15:0] div_reg_q;

    logic        gtrxreset_q;
    logic        rxpd_q;
    logic        rxuserrdy_q;
    logic        drp_en_q;
    logic        drp_we_q;
    logic [8:0]  drp_addr_q;
    logic [15:0] drp_di_q;

    // One latched rate drives the whole DRP transaction. A change during a
    // write restarts the sequence before the receiver can assert ready.
    wire [2:0]   rx_div_w  = rate_latched_q ? 3'b000 : 3'b001;
    wire [15:0]  rx_eq_w   = (rate_latched_q && ENABLE_DFE_GEN2) ? 16'h0954 : 16'h0904;
    wire [71:0]  cdr_cfg_w = rate_latched_q ? RXCDR_CFG_GEN2 : RXCDR_CFG_GEN1;
    wire         rate_changed_w = (rate_10g != rate_latched_q);

    assign gtrxreset = gtrxreset_q;
    assign rxpd      = rxpd_q;
    assign rxuserrdy = rxuserrdy_q;
    assign drp_en    = drp_en_q;
    assign drp_we    = drp_we_q;
    assign drp_addr  = drp_addr_q;
    assign drp_di    = drp_di_q;
    assign drp_busy  = ((state_q >= ST_DRP_WR_A) && (state_q <= ST_DRP_WAIT)) ||
                       (state_q == ST_DRP_RD_DIV) || (state_q == ST_DRP_WR_DIV) ||
                       (state_q == ST_DRP_WR_LPM);
    assign ready     = (state_q == ST_READY) && !rate_changed_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            pll_lock_s1_q   <= 1'b0;
            pll_lock_s2_q   <= 1'b0;
            rx_done_s1_q    <= 1'b0;
            rx_done_s2_q    <= 1'b0;
            state_q         <= ST_POWER;
            drp_next_q      <= ST_POWER;
            drp_is_read_e_q <= 1'b0;
            drp_is_read_div_q <= 1'b0;
            delay_q         <= 8'd0;
            watchdog_q      <= 20'd0;
            rate_latched_q  <= 1'b0;
            cdr_e_hi_q      <= 8'h00;
            div_reg_q       <= 16'h0011;
            gtrxreset_q     <= 1'b1;
            rxpd_q          <= 1'b1;
            rxuserrdy_q     <= 1'b0;
            drp_en_q        <= 1'b0;
            drp_we_q        <= 1'b0;
            drp_addr_q      <= 9'd0;
            drp_di_q        <= 16'd0;
        end else begin
            pll_lock_s1_q <= pll_lock;
            pll_lock_s2_q <= pll_lock_s1_q;
            rx_done_s1_q  <= rx_reset_done;
            rx_done_s2_q  <= rx_done_s1_q;

            // Default one-cycle DRP pulse cleared.
            drp_en_q <= 1'b0;
            drp_we_q <= 1'b0;

            // Deglitched asynchronous GTX control outputs.
            gtrxreset_q <= (state_q != ST_WAIT_RESET_DONE) && (state_q != ST_READY);
            rxpd_q      <= (state_q == ST_POWER);
            rxuserrdy_q <= (state_q == ST_WAIT_RESET_DONE) || (state_q == ST_READY);

            if (restart || rate_changed_w ||
                ((state_q != ST_READY) && (watchdog_q == WATCHDOG_MAX))) begin
                state_q        <= ST_POWER;
                delay_q        <= 8'd0;
                watchdog_q     <= 20'd0;
                rate_latched_q <= rate_10g;
            end else begin
                if (state_q == ST_READY) begin
                    watchdog_q <= 20'd0;
                end else begin
                    watchdog_q <= watchdog_q + 20'd1;
                end

                case (state_q)
                    ST_POWER: begin
                        rate_latched_q <= rate_10g;
                        state_q        <= ST_WAIT_INIT;
                        delay_q        <= 8'd0;
                    end
                    ST_WAIT_INIT: begin
                        if (pll_lock_s2_q && (delay_q == 8'd63)) begin
                            state_q <= ST_DRP_RD_DIV;
                            delay_q <= 8'd0;
                        end else if (pll_lock_s2_q) begin
                            delay_q <= delay_q + 8'd1;
                        end
                    end
                    ST_DRP_RD_DIV: begin
                        // Read-modify-write 9'h088 so RXOUT_DIV[2:0] matches rate_10g
                        // (000=/1 @ 10G, 001=/2 @ 5G) before GTRXRESET deasserts.
                        drp_en_q          <= 1'b1;
                        drp_we_q          <= 1'b0;
                        drp_addr_q        <= ADDR_DIV;
                        drp_di_q          <= 16'd0;
                        drp_is_read_e_q   <= 1'b0;
                        drp_is_read_div_q <= 1'b1;
                        drp_next_q        <= ST_DRP_WR_DIV;
                        state_q           <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_DIV: begin
                        drp_en_q          <= 1'b1;
                        drp_we_q          <= 1'b1;
                        drp_addr_q        <= ADDR_DIV;
                        drp_di_q          <= {div_reg_q[15:3], rx_div_w};
                        drp_is_read_e_q   <= 1'b0;
                        drp_is_read_div_q <= 1'b0;
                        drp_next_q        <= cdr_ovrd_en ? ST_WAIT_RESET_DONE : ST_DRP_WR_A;
                        state_q           <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_A: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_A;
                        drp_di_q        <= cdr_cfg_w[15:0];
                        drp_is_read_e_q <= 1'b0;
                        drp_is_read_div_q <= 1'b0;
                        drp_next_q      <= ST_DRP_WR_B;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_B: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_B;
                        drp_di_q        <= cdr_cfg_w[31:16];
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_DRP_WR_C;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_C: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_C;
                        drp_di_q        <= cdr_cfg_w[47:32];
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_DRP_WR_D;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_D: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_D;
                        drp_di_q        <= cdr_cfg_w[63:48];
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_DRP_RD_E;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_RD_E: begin
                        // Read-modify-write 9'h0AC so reserved bits [15:8] stay intact.
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b0;
                        drp_addr_q      <= ADDR_CDR_E;
                        drp_di_q        <= 16'd0;
                        drp_is_read_e_q <= 1'b1;
                        drp_next_q      <= ST_DRP_WR_E;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_E: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_E;
                        drp_di_q        <= {cdr_e_hi_q, cdr_cfg_w[71:64]};
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_DRP_WR_LPM;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_LPM: begin
                        // UG476: RX_DFE_LPM_CFG = 16'h0954 for DFE (Gen 2 10G),
                        // 16'h0904 for LPM (Gen 1 5G).
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_LPM;
                        drp_di_q        <= rx_eq_w;
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_WAIT_RESET_DONE;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WAIT: begin
                        if (drp_rdy) begin
                            if (drp_is_read_e_q) begin
                                cdr_e_hi_q <= drp_do[15:8];
                            end
                            if (drp_is_read_div_q) begin
                                div_reg_q <= drp_do;
                            end
                            state_q <= drp_next_q;
                        end
                    end
                    ST_WAIT_RESET_DONE: begin
                        if (rx_done_s2_q) begin
                            state_q <= ST_READY;
                        end
                    end
                    ST_READY: begin
                        state_q <= ST_READY;
                    end
                    default: begin
                        state_q <= ST_POWER;
                    end
                endcase
            end
        end
    end

endmodule

// RXBUFRESET is asynchronous at the GTX. Drive it with a single registered
// pulse after 65536 stable 125 MHz training cycles (524 us), not a decoded bus.
module usb3_gtx10g_buf_init (
    input wire clk, rst, training,
    output logic buf_reset
);
    logic [16:0] elapsed_q;
    always_ff @(posedge clk) begin
        if (rst || !training) begin
            elapsed_q <= 17'd0;
            buf_reset <= 1'b0;
        end else begin
            if (!(&elapsed_q)) elapsed_q <= elapsed_q + 1'b1;
            buf_reset <= (elapsed_q[16:4] == 13'h1000);
        end
    end
endmodule

`default_nettype wire
