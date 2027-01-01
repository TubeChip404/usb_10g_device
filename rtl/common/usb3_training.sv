//==============================================================================
// Module Name  : usb3_training (usb3_ts_gen, usb3_ts_matcher, usb3_ts_detect)
// Description  : USB3 Gen1 training-sequence generator and detector.
//                - Generator: TSEQ (8 words x TSEQ_SETS), TS1 and TS2
//                  (4 words x 16 sets). A start pulse runs one complete burst.
//                - Detector: four-word matcher, eight consecutive Ordered Sets.
//                Word order is core order (first symbol on bits [7:0]).
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Latency      : Generator is combinational from the accepted-word counters;
//                detector pulses after the last word of the eighth match.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_ts_gen #(
    parameter int TSEQ_SETS = 65536
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        start_tseq,
    input  wire        start_ts1,
    input  wire        start_ts2,
    input  wire        abort,
    input  wire        ts2_reset,
    input  wire        ts2_loopback,
    input  wire        ts2_scrambling,
    input  wire        tx_ready,
    output wire        valid,
    output wire [31:0] data,
    output wire [3:0]  ctrl,
    output wire        first,
    output wire        last,
    output wire        done,
    output wire        active
);
    import usb3_pkg::*;

    localparam logic [1:0] MODE_TSEQ = 2'd0;
    localparam logic [1:0] MODE_TS1  = 2'd1;
    localparam logic [1:0] MODE_TS2  = 2'd2;

    logic [1:0]  mode_q;
    logic        active_q;
    logic [15:0] set_q;
    logic [2:0]  word_q;

    logic [31:0] data_w;
    logic [3:0]  ctrl_w;
    logic        last_word_w;
    logic        last_set_w;
    logic        accept_w;
    logic        complete_w;

    always_comb begin
        data_w = 32'h0000_0000;
        ctrl_w = 4'b0000;
        case (mode_q)
            MODE_TSEQ: begin
                case (word_q)
                    3'd0: data_w = TSEQ_W0;
                    3'd1: data_w = TSEQ_W1;
                    3'd2: data_w = TSEQ_W2;
                    3'd3: data_w = TSEQ_W3;
                    3'd4: data_w = TSEQ_W4;
                    3'd5: data_w = TSEQ_W5;
                    3'd6: data_w = TSEQ_W6;
                    default: data_w = TSEQ_W7;
                endcase
                ctrl_w = (word_q == 3'd0) ? 4'b0001 : 4'b0000;
                last_word_w = (word_q == 3'd7);
                last_set_w  = (set_q == TSEQ_SETS - 1);
            end
            MODE_TS1: begin
                case (word_q)
                    3'd0: data_w = TS1_W0;
                    3'd1: data_w = {TS1_W1[31:16], LINK_CFG_DEFAULT, TS1_W1[7:0]};
                    3'd2: data_w = TS1_W2;
                    default: data_w = TS1_W3;
                endcase
                ctrl_w = (word_q == 3'd0) ? 4'b1111 : 4'b0000;
                last_word_w = (word_q == 3'd3);
                last_set_w  = (set_q == 15);
            end
            default: begin
                case (word_q)
                    3'd0: data_w = TS2_W0;
                    3'd1: data_w = {TS2_W1[31:16],
                                    {4'b0000, ~ts2_scrambling, ts2_loopback, 1'b0, ts2_reset},
                                    TS2_W1[7:0]};
                    3'd2: data_w = TS2_W2;
                    default: data_w = TS2_W3;
                endcase
                ctrl_w = (word_q == 3'd0) ? 4'b1111 : 4'b0000;
                last_word_w = (word_q == 3'd3);
                last_set_w  = (set_q == 15);
            end
        endcase
    end

    assign accept_w   = active_q & tx_ready;
    assign complete_w = accept_w & last_word_w & last_set_w;

    assign valid  = active_q;
    assign data   = data_w;
    assign ctrl   = ctrl_w;
    assign first  = active_q & (word_q == 3'd0) & (set_q == 16'd0);
    assign last   = active_q & last_word_w & last_set_w;
    assign done   = complete_w;
    assign active = active_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            mode_q   <= MODE_TSEQ;
            active_q <= 1'b0;
            set_q    <= 16'd0;
            word_q   <= 3'd0;
        end else if (abort) begin
            active_q <= 1'b0;
            set_q    <= 16'd0;
            word_q   <= 3'd0;
        end else if (!active_q) begin
            if (start_tseq) begin
                mode_q   <= MODE_TSEQ;
                active_q <= 1'b1;
                set_q    <= 16'd0;
                word_q   <= 3'd0;
            end else if (start_ts1) begin
                mode_q   <= MODE_TS1;
                active_q <= 1'b1;
                set_q    <= 16'd0;
                word_q   <= 3'd0;
            end else if (start_ts2) begin
                mode_q   <= MODE_TS2;
                active_q <= 1'b1;
                set_q    <= 16'd0;
                word_q   <= 3'd0;
            end
        end else if (accept_w) begin
            if (last_word_w) begin
                word_q <= 3'd0;
                if (last_set_w) begin
                    set_q    <= 16'd0;
                    // Allow back-to-back TS bursts without a 1-cycle idle gap
                    // that would inject scrambled symbols between ordered sets.
                    if (start_tseq) begin
                        mode_q   <= MODE_TSEQ;
                        active_q <= 1'b1;
                    end else if (start_ts1) begin
                        mode_q   <= MODE_TS1;
                        active_q <= 1'b1;
                    end else if (start_ts2) begin
                        mode_q   <= MODE_TS2;
                        active_q <= 1'b1;
                    end else begin
                        active_q <= 1'b0;
                    end
                end else begin
                    set_q <= set_q + 16'd1;
                end
            end else begin
                word_q <= word_q + 3'd1;
            end
        end
    end

endmodule


module usb3_ts_matcher #(
    parameter logic [31:0] W0_VALUE = 32'h0000_0000,
    parameter logic [31:0] W1_VALUE = 32'h0000_0000,
    parameter logic [31:0] W1_MASK  = 32'hFFFF_FFFF,
    parameter logic [31:0] W2_VALUE = 32'h0000_0000,
    parameter logic [31:0] W3_VALUE = 32'h0000_0000,
    parameter int          N_SETS   = 8
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        valid,
    input  wire [31:0] data,
    input  wire [3:0]  ctrl,
    output wire        detected,
    output wire [7:0]  link_cfg
);
    logic [1:0]  pos_q;
    logic [7:0]  set_q;
    logic [7:0]  cfg_q;
    logic        det_q;

    logic        w0_match_w;
    logic        w1_match_w;
    logic        w2_match_w;
    logic        w3_match_w;
    logic        match_w;

    assign w0_match_w = (ctrl == 4'hF) && (data == W0_VALUE);
    assign w1_match_w = (ctrl == 4'h0) && ((data & W1_MASK) == (W1_VALUE & W1_MASK));
    assign w2_match_w = (ctrl == 4'h0) && (data == W2_VALUE);
    assign w3_match_w = (ctrl == 4'h0) && (data == W3_VALUE);

    always_comb begin
        case (pos_q)
            2'd0: match_w = w0_match_w;
            2'd1: match_w = w1_match_w;
            2'd2: match_w = w2_match_w;
            default: match_w = w3_match_w;
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            pos_q <= 2'd0;
            set_q <= 8'd0;
            cfg_q <= 8'h00;
            det_q <= 1'b0;
        end else begin
            det_q <= 1'b0;
            if (valid) begin
                if (match_w) begin
                    if (pos_q == 2'd1) begin
                        cfg_q <= data[15:8];
                    end
                    if (pos_q == 2'd3) begin
                        pos_q <= 2'd0;
                        if (set_q == N_SETS - 1) begin
                            set_q <= 8'd0;
                            det_q <= 1'b1;
                        end else begin
                            set_q <= set_q + 8'd1;
                        end
                    end else begin
                        pos_q <= pos_q + 2'd1;
                    end
                end else begin
                    set_q <= 8'd0;
                    if (w0_match_w) begin
                        pos_q <= 2'd1;
                    end else begin
                        pos_q <= 2'd0;
                    end
                end
            end
        end
    end

    assign detected = det_q;
    assign link_cfg = cfg_q;

endmodule


module usb3_ts_detect (
    input  wire        clk,
    input  wire        rst,
    input  wire        valid,
    input  wire [31:0] data,
    input  wire [3:0]  ctrl,
    output wire        rx_ts1,
    output wire        rx_ts1_inv,
    output wire        rx_ts2,
    output wire [7:0]  rx_ts2_link_cfg
);
    import usb3_pkg::*;

    usb3_ts_matcher #(
        .W0_VALUE (TS1_W0),
        .W1_VALUE (TS1_W1),
        .W1_MASK  (32'hFFFF_00FF),
        .W2_VALUE (TS1_W2),
        .W3_VALUE (TS1_W3)
    ) u_ts1 (
        .clk      (clk),
        .rst      (rst),
        .valid    (valid),
        .data     (data),
        .ctrl     (ctrl),
        .detected (rx_ts1),
        .link_cfg ()
    );

    usb3_ts_matcher #(
        .W0_VALUE (TS1_W0),
        .W1_VALUE (TS1_INV_W1),
        .W1_MASK  (32'hFFFF_00FF),
        .W2_VALUE (TS1_INV_W2),
        .W3_VALUE (TS1_INV_W3)
    ) u_ts1_inv (
        .clk      (clk),
        .rst      (rst),
        .valid    (valid),
        .data     (data),
        .ctrl     (ctrl),
        .detected (rx_ts1_inv),
        .link_cfg ()
    );

    usb3_ts_matcher #(
        .W0_VALUE (TS2_W0),
        .W1_VALUE (TS2_W1),
        .W1_MASK  (32'hFFFF_00FF),
        .W2_VALUE (TS2_W2),
        .W3_VALUE (TS2_W3)
    ) u_ts2 (
        .clk      (clk),
        .rst      (rst),
        .valid    (valid),
        .data     (data),
        .ctrl     (ctrl),
        .detected (rx_ts2),
        .link_cfg (rx_ts2_link_cfg)
    );

endmodule

`default_nettype wire
