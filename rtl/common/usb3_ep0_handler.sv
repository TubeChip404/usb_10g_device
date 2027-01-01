//==============================================================================
// Module Name  : usb3_ep0_handler
// Description  : EP0 class/vendor request handler for the demo device.
//                - Vendor IN 0xA0 returns the 0xA5A5 pattern (up to 2048 B);
//                  Vendor OUT 0xA1 data is accepted and ignored.
//                - When ENABLE_CDC = 1, handles USB CDC-ACM class requests
//                  (bmRequestType 0x21 / 0xA1):
//                    * SET_LINE_CODING (0x20): latches 7-byte line coding
//                    * GET_LINE_CODING (0x21): returns latched line coding
//                      (defaults to 115200 8N1 on reset)
//                    * SET_CONTROL_LINE_STATE (0x22): latches DTR/RTS
//                    * SEND_BREAK (0x23): accepted
//                - Any other class/vendor request is stalled.
// Clock Domain : clk (sys_clk, 125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_ep0_handler #(
    parameter bit ENABLE_CDC = 1'b0,
    parameter bit STREAM_BENCH = 1'b0
) (
    input  wire        clk,
    input  wire        rst,

    input  wire        req_setup,
    input  wire        req_valid,
    input  wire [7:0]  req_type,
    input  wire [7:0]  req_request,
    input  wire [15:0] req_value,
    input  wire [15:0] req_index,
    input  wire [15:0] req_length,
    output wire        req_stall,
    input  wire        req_done,

    input  wire        req_in_ready,
    output wire        req_in_valid,
    output wire [31:0] req_in_data,
    output wire [3:0]  req_in_be,
    output wire        req_in_last,

    input  wire        req_out_valid,
    input  wire [31:0] req_out_data,
    input  wire [3:0]  req_out_be,
    input  wire        req_out_last,

    output wire        cdc_dtr,
    output wire        cdc_rts,
    input  wire [127:0] stream_status = 128'd0
);

    localparam logic [15:0] MAX_BYTES = 16'd2048;

    // Vendor demo requests.
    wire vendor_in  = (req_type[6:5] == 2'b10) &&  req_type[7] &&
                      (req_request == 8'hA0);
    wire vendor_out = (req_type[6:5] == 2'b10) && !req_type[7] &&
                      (req_request == 8'hA1);

    // CDC-ACM class requests (Class=01, Interface recipient=00001).
    wire cdc_cls_out     = ENABLE_CDC && (req_type == 8'h21);
    wire cdc_cls_in      = ENABLE_CDC && (req_type == 8'hA1);
    wire cdc_set_lc      = cdc_cls_out && (req_request == 8'h20);
    wire cdc_get_lc      = cdc_cls_in  && (req_request == 8'h21);
    wire cdc_set_ctrl    = cdc_cls_out && (req_request == 8'h22);
    wire cdc_send_break  = cdc_cls_out && (req_request == 8'h23);

    wire status_in = STREAM_BENCH && !ENABLE_CDC && req_type == 8'hc0 &&
                     req_request == 8'hb0 && req_index == 0 && req_value == 0 && req_length == 16;
    logic status_mode_q;
    logic [127:0] status_q;
    wire supported_in  = vendor_in || cdc_get_lc || status_in;
    wire supported_out = vendor_out || cdc_set_lc || cdc_set_ctrl || cdc_send_break;

    logic        active_q;
    logic        mode_cdc_in_q;
    logic        mode_cdc_out_q;
    logic        out_word_idx_q;
    logic [15:0] bytes_q;
    logic [9:0]  words_q;
    logic [9:0]  word_index_q;
    logic        done_q;

    // Default CDC line coding: 115200 bps (0x0001C200), 1 stop (0), no parity (0), 8 bits (8).
    logic [31:0] line_coding_w0_q;
    logic [23:0] line_coding_w1_q;
    logic        cdc_dtr_q;
    logic        cdc_rts_q;

    wire [15:0] setup_bytes_w = cdc_get_lc ?
                                ((req_length > 16'd7) ? 16'd7 : req_length) :
                                ((req_length > MAX_BYTES) ? MAX_BYTES : req_length);
    wire [15:0] setup_plus3_w = setup_bytes_w + 16'd3;
    wire [9:0]  setup_words_w = setup_plus3_w[11:2];
    wire [15:0] remaining_w   = bytes_q - {4'd0, word_index_q, 2'b00};

    assign req_stall = req_valid && !(supported_in || supported_out);

    assign req_in_valid = active_q && !done_q &&
                          (word_index_q < words_q);
    assign req_in_data  = status_mode_q ? status_q[word_index_q[1:0]*32 +: 32] :
                          mode_cdc_in_q ?
                          ((word_index_q == 10'd0) ? line_coding_w0_q :
                                                     {8'h00, line_coding_w1_q}) :
                          (32'hA5A5_0000 + {22'd0, word_index_q});
    assign req_in_last  = (word_index_q + 10'd1 == words_q);
    assign req_in_be    = !req_in_last ? 4'hF :
                          (remaining_w >= 16'd4) ? 4'hF :
                          (remaining_w == 16'd1) ? 4'h1 :
                          (remaining_w == 16'd2) ? 4'h3 : 4'h7;

    assign cdc_dtr = cdc_dtr_q;
    assign cdc_rts = cdc_rts_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            status_mode_q    <= 1'b0;
            status_q         <= '0;
            active_q         <= 1'b0;
            mode_cdc_in_q    <= 1'b0;
            mode_cdc_out_q   <= 1'b0;
            out_word_idx_q   <= 1'b0;
            bytes_q          <= 16'd0;
            words_q          <= 10'd0;
            word_index_q     <= 10'd0;
            done_q           <= 1'b0;
            line_coding_w0_q <= 32'h0001_C200; // 115200 bps
            line_coding_w1_q <= 24'h08_00_00;  // 8N1
            cdc_dtr_q        <= 1'b0;
            cdc_rts_q        <= 1'b0;
        end else begin
            if (req_setup) begin
                // Snapshot all four words together even if EP0 is stalled.
                status_mode_q <= status_in;
                if (status_in) status_q <= stream_status;
                active_q       <= supported_in && (setup_bytes_w != 16'd0);
                mode_cdc_in_q  <= cdc_get_lc;
                mode_cdc_out_q <= cdc_set_lc;
                out_word_idx_q <= 1'b0;
                bytes_q        <= setup_bytes_w;
                words_q        <= setup_words_w;
                word_index_q   <= 10'd0;
                done_q         <= 1'b0;
                if (cdc_set_ctrl) begin
                    cdc_dtr_q <= req_value[0];
                    cdc_rts_q <= req_value[1];
                end
            end else begin
                if (req_in_valid && req_in_ready) begin
                    if (req_in_last) begin
                        done_q <= 1'b1;
                    end else begin
                        word_index_q <= word_index_q + 10'd1;
                    end
                end
                if (req_out_valid && mode_cdc_out_q) begin
                    if (!out_word_idx_q) begin
                        line_coding_w0_q <= req_out_data;
                        out_word_idx_q   <= 1'b1;
                    end else begin
                        line_coding_w1_q <= req_out_data[23:0];
                    end
                end
            end
        end
    end

    wire _unused = &{1'b0, req_done, req_value[15:2], req_index,
                     req_out_be, req_out_last};

endmodule

`default_nettype wire
