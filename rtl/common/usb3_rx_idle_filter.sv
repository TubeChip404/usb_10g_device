//==============================================================================
// Module Name  : usb3_rx_idle_filter
// Description  : Synchronizes the transceiver electrical-idle indication into
//                the sys clock and reports idle only after 10 consecutive idle
//                samples. This removes the 25 MHz LFPS toggling from the idle
//                status used by the LFPS burst detector and LTSSM.
// Clock Domain : sys (125 MHz) after a two-flop synchronizer.
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_rx_idle_filter #(
    parameter int IDLE_CYCLES = 10,
    parameter int ACTIVE_MIN  = 5    // 40 ns at 125 MHz: rejects 32 ns GTP OOB spikes
) (
    input  wire clk,
    input  wire rst,
    input  wire rx_elecidle,
    output wire rx_idle
);
    (* ASYNC_REG = "TRUE" *) logic rx_elecidle_s1_q;
    (* ASYNC_REG = "TRUE" *) logic rx_elecidle_s2_q;
    logic [3:0] idle_count_q;
    logic [3:0] active_count_q;
    logic       rx_idle_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            rx_elecidle_s1_q <= 1'b1;
            rx_elecidle_s2_q <= 1'b1;
            idle_count_q     <= IDLE_CYCLES[3:0];
            active_count_q   <= 4'd0;
            rx_idle_q        <= 1'b1;
        end else begin
            rx_elecidle_s1_q <= rx_elecidle;
            rx_elecidle_s2_q <= rx_elecidle_s1_q;

            if (rx_elecidle_s2_q) begin
                active_count_q <= 4'd0;
                if (idle_count_q != IDLE_CYCLES[3:0]) begin
                    idle_count_q <= idle_count_q + 4'd1;
                end
                if (idle_count_q >= (IDLE_CYCLES[3:0] - 4'd1)) begin
                    rx_idle_q <= 1'b1;
                end
            end else begin
                idle_count_q <= 4'd0;
                if (active_count_q != ACTIVE_MIN[3:0]) begin
                    active_count_q <= active_count_q + 4'd1;
                end
                if (active_count_q >= (ACTIVE_MIN[3:0] - 4'd1)) begin
                    rx_idle_q <= 1'b0;
                end
            end
        end
    end

    assign rx_idle = rx_idle_q;

endmodule

`default_nettype wire
