//==============================================================================
// Module Name  : usb3_idle_handshake
// Description  : USB 3.2 7.5.4.10.2 Idle Symbol handshake.
//                Reports done when two consecutive Idle words (8 symbols) have
//                been received and four Idle words (16 symbols) have been sent
//                after the first received Idle word.
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_idle_handshake (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        rx_valid,
    input  wire [31:0] rx_data,
    input  wire [3:0]  rx_ctrl,
    input  wire        tx_idle_sent,
    output wire        done
);
    logic [1:0] rx_count_q;
    logic       rx_seen_q;
    logic [2:0] tx_count_q;
    logic       rx_idle_w;
    logic       rx_other_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            rx_count_q <= 2'd0;
            rx_seen_q  <= 1'b0;
            tx_count_q <= 3'd0;
        end else if (!enable) begin
            rx_count_q <= 2'd0;
            rx_seen_q  <= 1'b0;
            tx_count_q <= 3'd0;
        end else begin
            if (rx_idle_w) begin
                rx_seen_q <= 1'b1;
                if (rx_count_q != 2'd2) begin
                    rx_count_q <= rx_count_q + 2'd1;
                end
            end else if (rx_other_w) begin
                rx_count_q <= 2'd0;
            end

            if (rx_seen_q && tx_idle_sent && (tx_count_q != 3'd4)) begin
                tx_count_q <= tx_count_q + 3'd1;
            end
        end
    end

    assign rx_idle_w  = rx_valid & (rx_data == 32'h0000_0000) & (rx_ctrl == 4'b0000);
    assign rx_other_w = rx_valid & ((rx_data != 32'h0000_0000) | (rx_ctrl != 4'b0000));
    assign done       = enable & (rx_count_q == 2'd2) & (tx_count_q == 3'd4);

endmodule

`default_nettype wire
