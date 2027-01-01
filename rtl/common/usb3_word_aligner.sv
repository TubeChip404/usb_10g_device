//==============================================================================
// Module Name  : usb3_word_aligner
// Description  : Rotating RX word aligner.
//                FRAMING=0 aligns on COM during training; FRAMING=1 aligns
//                on the SHP/SDP/SLC framing markers after descrambling to
//                recover from a SKP-removal word-boundary shift.
//                It holds one 4-symbol word and outputs 4 symbols starting at
//                the current alignment. A new COM run start updates the
//                alignment for the following word, so a COM run that spans two
//                input words is aligned without dropping/reordering symbols.
//                The input stream is continuous (valid gaps are allowed).
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_word_aligner #(
    parameter bit FRAMING = 1'b0
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        in_valid,
    input  wire [31:0] in_data,
    input  wire [3:0]  in_ctrl,
    output wire        out_valid,
    output wire [31:0] out_data,
    output wire [3:0]  out_ctrl
);
    import usb3_pkg::*;

    logic        buf_valid_q;
    logic [31:0] buf_data_q;
    logic [3:0]  buf_ctrl_q;
    logic [1:0]  alignment_q;

    logic [3:0]  marker_w;
    logic [1:0]  first_marker_w;
    logic        prev_last_marker_w;
    logic        run_start_w;
    logic [1:0]  alignment_sel_w;
    logic [63:0] window_data_w;
    logic [7:0]  window_ctrl_w;
    logic [31:0] aligned_data_w;
    logic [3:0]  aligned_ctrl_w;

    always_comb begin
        for (int i = 0; i < 4; i = i + 1) begin
            if (FRAMING) begin
                marker_w[i] = in_ctrl[i] &&
                              ((in_data[8*i +: 8] == SYM_SHP) ||
                               (in_data[8*i +: 8] == SYM_SDP) ||
                               (in_data[8*i +: 8] == SYM_SLC));
            end else begin
                marker_w[i] = in_ctrl[i] && (in_data[8*i +: 8] == SYM_COM);
            end
        end
        if (marker_w[0]) begin
            first_marker_w = 2'd0;
        end else if (marker_w[1]) begin
            first_marker_w = 2'd1;
        end else if (marker_w[2]) begin
            first_marker_w = 2'd2;
        end else begin
            first_marker_w = 2'd3;
        end
    end

    assign prev_last_marker_w = buf_ctrl_q[3] &&
                                (FRAMING ?
                                 ((buf_data_q[31:24] == SYM_SHP) ||
                                  (buf_data_q[31:24] == SYM_SDP) ||
                                  (buf_data_q[31:24] == SYM_SLC)) :
                                 (buf_data_q[31:24] == SYM_COM));
    assign run_start_w        = enable && (|marker_w) && !prev_last_marker_w;
    // Apply an earlier alignment immediately so the new marker run is not
    // partially leaked into the current output word; apply a later alignment
    // on the next word so the current aligned word finishes intact.
    assign alignment_sel_w    = (run_start_w && (first_marker_w < alignment_q)) ?
                                first_marker_w : alignment_q;
    assign window_data_w      = {in_data, buf_data_q};
    assign window_ctrl_w      = {in_ctrl, buf_ctrl_q};
    assign out_valid          = buf_valid_q & in_valid;

    always_comb begin
        case (alignment_sel_w)
            2'd0: begin
                aligned_data_w = window_data_w[31:0];
                aligned_ctrl_w = window_ctrl_w[3:0];
            end
            2'd1: begin
                aligned_data_w = window_data_w[39:8];
                aligned_ctrl_w = window_ctrl_w[4:1];
            end
            2'd2: begin
                aligned_data_w = window_data_w[47:16];
                aligned_ctrl_w = window_ctrl_w[5:2];
            end
            default: begin
                aligned_data_w = window_data_w[55:24];
                aligned_ctrl_w = window_ctrl_w[6:3];
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            buf_valid_q <= 1'b0;
            buf_data_q  <= 32'h0000_0000;
            buf_ctrl_q  <= 4'b0000;
            alignment_q <= 2'd0;
        end else if (in_valid) begin
            if (run_start_w) begin
                alignment_q <= first_marker_w;
            end
            buf_data_q  <= in_data;
            buf_ctrl_q  <= in_ctrl;
            buf_valid_q <= 1'b1;
        end
    end

    assign out_data = aligned_data_w;
    assign out_ctrl = aligned_ctrl_w;

endmodule

`default_nettype wire
