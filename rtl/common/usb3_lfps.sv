//==============================================================================
// Module Name  : usb3_lfps (usb3_lfps_tx and usb3_lfps_rx)
// Description  : USB3 Gen1 LFPS Polling generator and burst detectors.
//                - TX: 1 us LFPS burst every 10 us, approximately 25 MHz square
//                  wave, electrical idle between bursts; exit_active forces a
//                  continuous LFPS burst controlled by the LTSSM.
//                - RX: measures the low-going (non-idle) burst of the filtered
//                  transceiver electrical-idle signal, reports a Polling
//                  burst in 0.6..1.4 us, exposes U1 (>=300 ns) and U2/U3
//                  (>=80 us) exit/wakeup burst levels, and detects Warm Reset
//                  from continuous decode-error activity over 25 ms.
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_lfps_tx #(
    parameter int BURST_CYCLES  = 125,   // 1 us at 125 MHz
    parameter int REPEAT_CYCLES = 1250,  // 10 us at 125 MHz
    parameter int HALF_PERIOD   = 3      // ~20.8 MHz LFPS square wave
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        exit_active,
    input  wire        idle_req,
    output wire        tx_lfps,
    output wire        tx_idle,
    output wire [19:0] tx_pattern,
    output wire [15:0] tx_count
);
    logic [15:0] phase_q;
    logic [3:0]  half_q;
    logic        lfps_clk_q;
    logic [15:0] count_q;
    logic        poll_burst_w, burst_w;

    assign poll_burst_w = enable & (phase_q < BURST_CYCLES);
    assign burst_w      = exit_active | poll_burst_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            phase_q    <= 16'd0;
            half_q     <= 4'd0;
            lfps_clk_q <= 1'b0;
            count_q    <= 16'd0;
        end else if (!enable && !exit_active) begin
            phase_q    <= 16'd0;
            half_q     <= 4'd0;
            lfps_clk_q <= 1'b0;
            count_q    <= 16'd0;
        end else begin
            if (enable) begin
                // Count the start of each polling burst.
                if (phase_q == 16'd0) begin
                    count_q <= count_q + 16'd1;
                end
                if (phase_q == REPEAT_CYCLES - 1) begin
                    phase_q <= 16'd0;
                end else begin
                    phase_q <= phase_q + 16'd1;
                end
            end else begin
                phase_q <= 16'd0;
                count_q <= 16'd0;
            end

            // Free-running LFPS clock, rounded to an integer number of sys cycles.
            // HALF_PERIOD = 3 -> 24 ns high / 24 ns low (48 ns period, ~20.8 MHz).
            if (half_q == (HALF_PERIOD - 1)) begin
                half_q <= 4'd0;
                lfps_clk_q <= ~lfps_clk_q;
            end else begin
                half_q <= half_q + 4'd1;
            end
        end
    end

    assign tx_lfps    = burst_w;
    assign tx_idle    = exit_active ? 1'b0 :
                        enable      ? ~poll_burst_w : idle_req;
    assign tx_pattern = {20{lfps_clk_q}};
    assign tx_count   = count_q;

endmodule


module usb3_lfps_rx #(
    parameter int BURST_MIN = 75,   // 0.6 us at 125 MHz
    parameter int BURST_MAX = 185,  // 1.4 us + 10-cycle idle-filter stretch at 125 MHz
    // USB 3.2 Table 6-31: responder LFPS detection latency t11-t10 starts at
    // 300 ns for U1, U2, and U3 (80 us is the TX burst minimum t13-t11, NOT
    // the RX detect threshold!). Account for the 80 ns idle-filter stretch so
    // a 200 ns Ping.LFPS (<=320 ns stretched) never falsely triggers exit.
    parameter int U1_EXIT_MIN = 55, // 440 ns at 125 MHz
    parameter int U2_EXIT_MIN = 62, // 496 ns at 125 MHz
    parameter int PING_MIN = 5,     // 40 ns at 125 MHz
    parameter int PING_MAX = 25,    // 200 ns at 125 MHz
    parameter int RESET_DETECT_CYCLES = 3125000 // 25 ms at 125 MHz
) (
    input  wire clk,
    input  wire rst,
    input  wire rx_idle,
    input  wire rx_errors,
    output wire rx_polling,
    output wire rx_u1_exit,
    output wire rx_u2_exit,
    output wire rx_ping,
    output wire rx_reset
);
    logic        measure_q;
    logic [15:0] length_q;
    logic        detect_q;
    logic        ping_q;
    logic [23:0] reset_count_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            measure_q <= 1'b0;
            length_q  <= 16'd0;
            detect_q  <= 1'b0;
            ping_q    <= 1'b0;
            reset_count_q <= 24'd0;
        end else begin
            detect_q <= 1'b0;
            ping_q   <= 1'b0;
            if (!rx_idle && rx_errors) begin
                if (reset_count_q != 24'hFF_FFFF)
                    reset_count_q <= reset_count_q + 24'd1;
            end else begin
                reset_count_q <= 24'd0;
            end
            if (!measure_q) begin
                if (!rx_idle) begin
                    // A new active burst starts.
                    measure_q <= 1'b1;
                    length_q  <= 16'd1;
                end
            end else begin
                if (!rx_idle) begin
                    if (length_q != 16'hFFFF) begin
                        length_q <= length_q + 16'd1;
                    end
                end else begin
                    measure_q <= 1'b0;
                    if ((length_q >= BURST_MIN) && (length_q <= BURST_MAX)) begin
                        detect_q <= 1'b1;
                    end
                    if ((length_q >= PING_MIN) && (length_q <= PING_MAX)) begin
                        ping_q <= 1'b1;
                    end
                    length_q <= 16'd0;
                end
            end
        end
    end

    assign rx_polling = detect_q;
    assign rx_ping    = ping_q;
    assign rx_u1_exit = measure_q && (length_q >= U1_EXIT_MIN);
    assign rx_u2_exit = measure_q && (length_q >= U2_EXIT_MIN);
    assign rx_reset   = (reset_count_q >= RESET_DETECT_CYCLES);

endmodule

`default_nettype wire
