//==============================================================================
// Module Name  : usb3_skp (usb3_tx_skp_inserter and usb3_rx_skp_filter)
// Description  : Gen1 clock compensation.
//                TX inserts one 4-symbol SKP word every 176 data words, only
//                between packets (first/last protected) and when enabled.
//                RX removes every SKP symbol at any symbol position and packs
//                the remaining symbols back into 4-symbol words. Removing SKP
//                can shift the word boundary; the PHY adds a U0 framing
//                aligner on the SHP/SDP/SLC markers after descrambling.
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_tx_skp_inserter (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        s_valid,
    output wire        s_ready,
    input  wire [31:0] s_data,
    input  wire [3:0]  s_ctrl,
    input  wire        s_first,
    input  wire        s_last,
    output wire        m_valid,
    input  wire        m_ready,
    output wire [31:0] m_data,
    output wire [3:0]  m_ctrl
);
    import usb3_pkg::*;

    localparam int SKP_INTERVAL_WORDS = 176;

    logic [7:0] data_count_q;
    logic       skip_grant_q;
    logic [1:0] skip_count_q;
    logic       insert_w;
    logic       input_fire_w;
    logic       dequeue_w;
    logic       queue_w;

    assign insert_w     = enable & skip_grant_q & (skip_count_q != 2'd0);
    assign m_valid      = insert_w ? 1'b1 : s_valid;
    assign m_data       = insert_w ? {4{SYM_SKP}} : s_data;
    assign m_ctrl       = insert_w ? 4'b1111 : s_ctrl;
    assign s_ready      = insert_w ? 1'b0 : m_ready;
    assign input_fire_w = s_valid & s_ready;
    assign dequeue_w    = insert_w & m_ready;
    assign queue_w      = enable & input_fire_w &
                          (data_count_q == SKP_INTERVAL_WORDS - 1);

    always_ff @(posedge clk) begin
        if (rst) begin
            data_count_q <= 8'd0;
            skip_grant_q <= 1'b1;
            skip_count_q <= 2'd0;
        end else if (!enable) begin
            data_count_q <= 8'd0;
            skip_grant_q <= 1'b1;
            skip_count_q <= 2'd0;
        end else begin
            // Queue one SKP word every 176 accepted data words.
            if (input_fire_w) begin
                if (data_count_q == SKP_INTERVAL_WORDS - 1) begin
                    data_count_q <= 8'd0;
                end else begin
                    data_count_q <= data_count_q + 8'd1;
                end
                if (s_last) begin
                    skip_grant_q <= 1'b1;
                end else if (s_first) begin
                    skip_grant_q <= 1'b0;
                end
            end

            // Up to two SKP words can be queued.
            case ({queue_w, dequeue_w})
                2'b10: if (skip_count_q != 2'd2) skip_count_q <= skip_count_q + 2'd1;
                2'b01: if (skip_count_q != 2'd0) skip_count_q <= skip_count_q - 2'd1;
                default: skip_count_q <= skip_count_q;
            endcase
        end
    end

endmodule


module usb3_rx_skp_filter (
    input  wire        clk,
    input  wire        rst,
    input  wire        in_valid,
    input  wire [31:0] in_data,
    input  wire [3:0]  in_ctrl,
    output wire        out_valid,
    output wire [31:0] out_data,
    output wire [3:0]  out_ctrl
);
    import usb3_pkg::*;

    logic [3:0] skp_w;
    logic [3:0] keep_w;
    logic [2:0] frag_count_w;
    logic [31:0] frag_data_w;
    logic [3:0]  frag_ctrl_w;
    logic        frag_valid_q;
    logic [2:0]  frag_count_q;
    logic [31:0] frag_data_q;
    logic [3:0]  frag_ctrl_q;
    logic [63:0] buf_data_q;
    logic [7:0]  buf_ctrl_q;
    logic [2:0]  count_q;
    logic [3:0]  total_w;
    logic [63:0] comb_data_w;
    logic [7:0]  comb_ctrl_w;
    logic        has_word_w;
    logic        valid_q;
    logic [31:0] data_q;
    logic [3:0]  ctrl_q;

    always_comb begin
        for (int i = 0; i < 4; i = i + 1) begin
            skp_w[i] = in_ctrl[i] && (in_data[8*i +: 8] == SYM_SKP);
        end
    end

    assign keep_w = ~skp_w;

    // Compact the non-SKP symbols of the incoming word into the low
    // fragment bytes, preserving symbol order.
    always_comb begin
        frag_count_w = 3'd0;
        frag_data_w  = 32'd0;
        frag_ctrl_w  = 4'd0;
        for (int i = 0; i < 4; i = i + 1) begin
            if (keep_w[i]) begin
                frag_data_w[8*frag_count_w +: 8] = in_data[8*i +: 8];
                frag_ctrl_w[frag_count_w] = in_ctrl[i];
                frag_count_w = frag_count_w + 3'd1;
            end
        end
    end

    // Pipeline stage between fragment compaction and barrel-shift packing so
    // the 250 MHz rx_clk path meets timing with margin.
    always_ff @(posedge clk) begin
        if (rst) begin
            frag_valid_q <= 1'b0;
            frag_count_q <= 3'd0;
            frag_data_q  <= 32'd0;
            frag_ctrl_q  <= 4'd0;
        end else begin
            frag_valid_q <= in_valid;
            if (in_valid) begin
                frag_count_q <= frag_count_w;
                frag_data_q  <= frag_data_w;
                frag_ctrl_q  <= frag_ctrl_w;
            end
        end
    end

    assign total_w = {1'b0, count_q} + {1'b0, frag_count_q};
    assign has_word_w = (total_w >= 4'd4);

    // Append the compact fragment to the buffered symbols. Up to 7 symbols
    // are present, so at most one 4-symbol output word is produced per input.
    always_comb begin
        comb_data_w = 64'd0;
        comb_ctrl_w = 8'd0;
        for (int p = 0; p < 8; p = p + 1) begin
            if (p < count_q) begin
                comb_data_w[8*p +: 8] = buf_data_q[8*p +: 8];
                comb_ctrl_w[p] = buf_ctrl_q[p];
            end else if (p < total_w) begin
                comb_data_w[8*p +: 8] = frag_data_q[8*(p-count_q) +: 8];
                comb_ctrl_w[p] = frag_ctrl_q[p-count_q];
            end
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            valid_q     <= 1'b0;
            data_q      <= 32'h0000_0000;
            ctrl_q      <= 4'b0000;
            buf_data_q  <= 64'd0;
            buf_ctrl_q  <= 8'd0;
            count_q     <= 3'd0;
        end else if (frag_valid_q) begin
            valid_q <= has_word_w;
            if (has_word_w) begin
                data_q     <= comb_data_w[31:0];
                ctrl_q     <= comb_ctrl_w[3:0];
                buf_data_q <= {32'd0, comb_data_w[63:32]};
                buf_ctrl_q <= {4'd0, comb_ctrl_w[7:4]};
                count_q    <= total_w[2:0] - 3'd4;
            end else begin
                data_q     <= 32'h0000_0000;
                ctrl_q     <= 4'b0000;
                buf_data_q <= {32'd0, comb_data_w[31:0]};
                buf_ctrl_q <= {4'd0, comb_ctrl_w[3:0]};
                count_q    <= total_w[2:0];
            end
        end else begin
            valid_q <= 1'b0;
        end
    end

    assign out_valid = valid_q;
    assign out_data  = data_q;
    assign out_ctrl  = ctrl_q;

endmodule

`default_nettype wire
