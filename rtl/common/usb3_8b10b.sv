//==============================================================================
// Module Name  : usb3_8b10b (contains usb3_8b10b_enc2 and usb3_8b10b_dec2)
// Description  : Two-symbol USB3 Gen1 8b/10b encoder and decoder, matching the
//                fabric 8b/10b code path used in usb3_pipe. One 16-bit user word
//                is encoded/decoded on each 250 MHz transceiver clock.
//                The encoder keeps the running disparity across clock cycles;
//                the decoder checks validity and running disparity and replaces
//                errored symbols by K28.4 (SUB), as required by USB 3.2 6.3.1.4.
// Clock Domain : tx_clk / rx_clk (250 MHz).
// Reset Type   : rst, active-high synchronous.
// Latency      : 2 clock cycles from a symbol pair to the registered output.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_8b10b_enc2 (
    input  wire        clk,
    input  wire        rst,
    input  wire        ce,
    input  wire [15:0] data_in,
    input  wire [1:0]  ctrl_in,
    output wire [19:0] code_out,
    output wire        rd_out
);
    import usb3_8b10b_pkg::*;

    logic [15:0] data_q;
    logic [1:0]  ctrl_q;
    logic        ce_q;
    logic        rd_state_q;
    logic [19:0] code_q;
    logic        rd_o_q;

    logic [10:0] enc0_w;
    logic [10:0] enc1_rd0_w;
    logic [10:0] enc1_rd1_w;
    logic [9:0]  code0_w;
    logic [9:0]  code1_w;
    logic        rd1_w;
    logic        rd2_w;

    // Stage 1: register the user data so the table lookups start from registers.
    always_ff @(posedge clk) begin
        if (rst) begin
            data_q <= 16'h0000;
            ctrl_q <= 2'b00;
            ce_q   <= 1'b0;
            rd_state_q <= 1'b0;
        end else begin
            data_q <= data_in;
            ctrl_q <= ctrl_in;
            ce_q   <= ce;
            if (ce_q) begin
                rd_state_q <= rd2_w;
            end
        end
    end

    // Stage 2: the second symbol's disparity depends on the first symbol's result.
    // Both possible parity tables for symbol 1 are evaluated in parallel and the
    // first symbol's parity selects the result, keeping the lookup out of a long
    // two-stage series chain.
    always_comb begin
        enc0_w      = enc_lut(data_q[7:0],  ctrl_q[0], rd_state_q);
        enc1_rd0_w  = enc_lut(data_q[15:8], ctrl_q[1], 1'b0);
        enc1_rd1_w  = enc_lut(data_q[15:8], ctrl_q[1], 1'b1);
        code0_w     = enc0_w[9:0];
        rd1_w       = enc0_w[10];
        code1_w     = rd1_w ? enc1_rd1_w[9:0] : enc1_rd0_w[9:0];
        rd2_w       = rd1_w ? enc1_rd1_w[10]  : enc1_rd0_w[10];
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            code_q <= 20'h00000;
            rd_o_q <= 1'b0;
        end else if (ce_q) begin
            code_q <= {code1_w, code0_w};
            rd_o_q <= rd2_w;
        end
    end

    assign code_out = code_q;
    assign rd_out   = rd_o_q;

endmodule


module usb3_8b10b_dec2 (
    input  wire        clk,
    input  wire        rst,
    input  wire        ce,
    input  wire [19:0] code_in,
    output wire [15:0] data_out,
    output wire [1:0]  ctrl_out,
    output wire        error_out
);
    import usb3_8b10b_pkg::*;

    logic [19:0] code_q;
    logic        ce_q;
    logic [12:0] dec0_q;
    logic [12:0] dec1_q;
    logic        ce_s2_q;
    logic        rd_q;
    logic [15:0] data_q;
    logic [1:0]  ctrl_q;
    logic        err_q;

    logic [12:0] dec0_w;
    logic [12:0] dec1_w;
    logic [7:0]  d0_w, d1_w;
    logic        k0_w, k1_w;
    logic [7:0]  d0_sel_w, d1_sel_w;
    logic        k0_sel_w, k1_sel_w;
    logic        err0_w, err1_w;
    logic        rd1_w, rd2_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            code_q <= 20'h00000;
            ce_q   <= 1'b0;
            dec0_q <= 13'h1390;
            dec1_q <= 13'h1390;
            ce_s2_q <= 1'b0;
            rd_q   <= 1'b0;
            data_q <= 16'h0000;
            ctrl_q <= 2'b00;
            err_q  <= 1'b0;
        end else begin
            code_q <= code_in;
            ce_q   <= ce;
            dec0_q <= dec0_w;
            dec1_q <= dec1_w;
            ce_s2_q <= ce_q;
            if (ce_s2_q) begin
                rd_q <= rd2_w;
                data_q <= {d1_sel_w, d0_sel_w};
                ctrl_q <= {k1_sel_w, k0_sel_w};
                err_q  <= err0_w | err1_w;
            end else begin
                rd_q <= rd_q;
                data_q <= data_q;
                ctrl_q <= ctrl_q;
                err_q  <= err_q;
            end
        end
    end

    always_comb begin
        dec0_w = dec_lut(code_q[9:0]);
        dec1_w = dec_lut(code_q[19:10]);

        d0_w = dec0_q[12:5];
        k0_w = dec0_q[4];
        d1_w = dec1_q[12:5];
        k1_w = dec1_q[4];

        // Symbol 0 with the current disparity.
        begin : symbol0
            logic       v0, v1, ro0, ro1, ok, ro;
            logic [9:0] res;
            v0  = dec0_q[3];
            v1  = dec0_q[2];
            ro0 = dec0_q[1];
            ro1 = dec0_q[0];
            ok  = rd_q ? v1 : v0;
            ro  = rd_q ? ro1 : ro0;
            if (ok) begin
                d0_sel_w = d0_w;
                k0_sel_w = k0_w;
                err0_w   = 1'b0;
                rd1_w    = ro;
            end else if (rd_q ? v0 : v1) begin
                d0_sel_w = 8'h9C;
                k0_sel_w = 1'b1;
                err0_w   = 1'b1;
                rd1_w    = rd_q ? ro0 : ro1;
            end else begin
                d0_sel_w = 8'h9C;
                k0_sel_w = 1'b1;
                err0_w   = 1'b1;
                rd1_w    = rd_q;
            end
        end

        // Symbol 1 with the disparity after symbol 0.
        begin : symbol1
            logic       v0, v1, ro0, ro1, ok, ro;
            v0  = dec1_q[3];
            v1  = dec1_q[2];
            ro0 = dec1_q[1];
            ro1 = dec1_q[0];
            ok  = rd1_w ? v1 : v0;
            ro  = rd1_w ? ro1 : ro0;
            if (ok) begin
                d1_sel_w = d1_w;
                k1_sel_w = k1_w;
                err1_w   = 1'b0;
                rd2_w    = ro;
            end else if (rd1_w ? v0 : v1) begin
                d1_sel_w = 8'h9C;
                k1_sel_w = 1'b1;
                err1_w   = 1'b1;
                rd2_w    = rd1_w ? ro0 : ro1;
            end else begin
                d1_sel_w = 8'h9C;
                k1_sel_w = 1'b1;
                err1_w   = 1'b1;
                rd2_w    = rd1_w;
            end
        end
    end

    assign data_out  = data_q;
    assign ctrl_out  = ctrl_q;
    assign error_out = err_q;

endmodule


// Four-symbol (32-bit -> 40-bit) 8b/10b encoder for 125 MHz 40-bit GTX interface.
module usb3_8b10b_enc4 (
    input  wire        clk,
    input  wire        rst,
    input  wire        ce,
    input  wire [31:0] data_in,
    input  wire [3:0]  ctrl_in,
    output wire [39:0] code_out,
    output wire        rd_out
);
    import usb3_8b10b_pkg::*;

    logic [31:0] data_q;
    logic [3:0]  ctrl_q;
    logic        ce_q;
    logic        rd_state_q;
    logic [39:0] code_q;
    logic        rd_o_q;

    logic [10:0] e0_w;
    logic [10:0] e1_r0_w, e1_r1_w;
    logic [10:0] e2_r0_w, e2_r1_w;
    logic [10:0] e3_r0_w, e3_r1_w;
    logic [9:0]  c0_w, c1_w, c2_w, c3_w;
    logic        rd1_w, rd2_w, rd3_w, rd4_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            data_q     <= 32'h0000_0000;
            ctrl_q     <= 4'b0000;
            ce_q       <= 1'b0;
            rd_state_q <= 1'b0;
        end else begin
            data_q <= data_in;
            ctrl_q <= ctrl_in;
            ce_q   <= ce;
            if (ce_q) begin
                rd_state_q <= rd4_w;
            end
        end
    end

    always_comb begin
        e0_w    = enc_lut(data_q[7:0],   ctrl_q[0], rd_state_q);
        e1_r0_w = enc_lut(data_q[15:8],  ctrl_q[1], 1'b0);
        e1_r1_w = enc_lut(data_q[15:8],  ctrl_q[1], 1'b1);
        e2_r0_w = enc_lut(data_q[23:16], ctrl_q[2], 1'b0);
        e2_r1_w = enc_lut(data_q[23:16], ctrl_q[2], 1'b1);
        e3_r0_w = enc_lut(data_q[31:24], ctrl_q[3], 1'b0);
        e3_r1_w = enc_lut(data_q[31:24], ctrl_q[3], 1'b1);

        c0_w  = e0_w[9:0];
        rd1_w = e0_w[10];

        c1_w  = rd1_w ? e1_r1_w[9:0] : e1_r0_w[9:0];
        rd2_w = rd1_w ? e1_r1_w[10]  : e1_r0_w[10];

        c2_w  = rd2_w ? e2_r1_w[9:0] : e2_r0_w[9:0];
        rd3_w = rd2_w ? e2_r1_w[10]  : e2_r0_w[10];

        c3_w  = rd3_w ? e3_r1_w[9:0] : e3_r0_w[9:0];
        rd4_w = rd3_w ? e3_r1_w[10]  : e3_r0_w[10];
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            code_q <= 40'd0;
            rd_o_q <= 1'b0;
        end else if (ce_q) begin
            code_q <= {c3_w, c2_w, c1_w, c0_w};
            rd_o_q <= rd4_w;
        end
    end

    assign code_out = code_q;
    assign rd_out   = rd_o_q;

endmodule


// Four-symbol (40-bit -> 32-bit) 8b/10b decoder for 125 MHz 40-bit GTX interface.
module usb3_8b10b_dec4 (
    input  wire        clk,
    input  wire        rst,
    input  wire        ce,
    input  wire [39:0] code_in,
    output wire [31:0] data_out,
    output wire [3:0]  ctrl_out,
    output wire        error_out
);
    import usb3_8b10b_pkg::*;

    logic [39:0] code_q;
    logic        ce_q;
    logic [12:0] dec_q [0:3];
    logic        ce_s2_q;
    logic        rd_q;
    logic [31:0] data_q;
    logic [3:0]  ctrl_q;
    logic        err_q;

    logic [12:0] dec_w [0:3];
    logic [7:0]  d_sel_w [0:3];
    logic        k_sel_w [0:3];
    logic        err_w   [0:3];
    logic        rd_step_w [0:4];

    always_comb begin
        dec_w[0] = dec_lut(code_q[9:0]);
        dec_w[1] = dec_lut(code_q[19:10]);
        dec_w[2] = dec_lut(code_q[29:20]);
        dec_w[3] = dec_lut(code_q[39:30]);

        rd_step_w[0] = rd_q;
        for (int s = 0; s < 4; s++) begin
            logic v0, v1, ro0, ro1, ok, ro;
            v0  = dec_q[s][3];
            v1  = dec_q[s][2];
            ro0 = dec_q[s][1];
            ro1 = dec_q[s][0];
            ok  = rd_step_w[s] ? v1 : v0;
            ro  = rd_step_w[s] ? ro1 : ro0;
            if (ok) begin
                d_sel_w[s]     = dec_q[s][12:5];
                k_sel_w[s]     = dec_q[s][4];
                err_w[s]       = 1'b0;
                rd_step_w[s+1] = ro;
            end else if (rd_step_w[s] ? v0 : v1) begin
                d_sel_w[s]     = 8'h9C;
                k_sel_w[s]     = 1'b1;
                err_w[s]       = 1'b1;
                rd_step_w[s+1] = rd_step_w[s] ? ro0 : ro1;
            end else begin
                d_sel_w[s]     = 8'h9C;
                k_sel_w[s]     = 1'b1;
                err_w[s]       = 1'b1;
                rd_step_w[s+1] = rd_step_w[s];
            end
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            code_q  <= 40'd0;
            ce_q    <= 1'b0;
            ce_s2_q <= 1'b0;
            rd_q    <= 1'b0;
            data_q  <= 32'h0000_0000;
            ctrl_q  <= 4'b0000;
            err_q   <= 1'b0;
            for (int s = 0; s < 4; s++) begin
                dec_q[s] <= 13'h1390;
            end
        end else begin
            code_q  <= code_in;
            ce_q    <= ce;
            ce_s2_q <= ce_q;
            for (int s = 0; s < 4; s++) begin
                dec_q[s] <= dec_w[s];
            end
            if (ce_s2_q) begin
                rd_q   <= rd_step_w[4];
                data_q <= {d_sel_w[3], d_sel_w[2], d_sel_w[1], d_sel_w[0]};
                ctrl_q <= {k_sel_w[3], k_sel_w[2], k_sel_w[1], k_sel_w[0]};
                err_q  <= err_w[0] | err_w[1] | err_w[2] | err_w[3];
            end
        end
    end

    assign data_out  = data_q;
    assign ctrl_out  = ctrl_q;
    assign error_out = err_q;

endmodule

`default_nettype wire
