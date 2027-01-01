//==============================================================================
// Module Name  : usb3_dpp_fifo
// Description  : Synchronous FIFO for received Data Packet Payloads (DPPs).
//                The Link Layer DPP parser cannot be backpressured, so this
//                FIFO absorbs up to four 1024-byte DPPs while the protocol
//                layer processes the corresponding headers one at a time.
//                Entries are {last, done, ok, bytes[2:0], data[31:0]} for
//                payload words and {0, 1, ok, 0, 0} markers at the end of
//                each DPP.
// Clock Domain : clk (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_dpp_fifo #(
    parameter integer DATA_WIDTH = 34,
    parameter integer FIFO_DEPTH = 2048
) (
    input  wire                  clk,
    input  wire                  rst,

    input  wire                  s_valid,
    input  wire [DATA_WIDTH-1:0] s_data,
    output wire                  s_ready,

    output wire                  m_valid,
    input  wire                  m_ready,
    output wire [DATA_WIDTH-1:0] m_data
);

    localparam integer ADDR_WIDTH = $clog2(FIFO_DEPTH);
    localparam integer CNT_WIDTH  = ADDR_WIDTH + 1;
    localparam [CNT_WIDTH-1:0] DEPTH_VALUE = FIFO_DEPTH;

    (* ram_style = "block" *) reg [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    reg [CNT_WIDTH-1:0] wr_ptr_r;
    reg [CNT_WIDTH-1:0] rd_ptr_r;
    reg [CNT_WIDTH-1:0] count_r;
    reg [DATA_WIDTH-1:0] out_word_r;
    reg                  out_valid_r;

    wire [ADDR_WIDTH-1:0] wr_addr_w;
    wire [ADDR_WIDTH-1:0] rd_addr_w;
    wire [ADDR_WIDTH-1:0] rd_addr_next_w;
    wire                  full_w;
    wire                  empty_w;
    wire                  s_fire_w;
    wire                  m_fire_w;
    wire                  load_next_w;
    wire                  load_head_w;
    wire                  mem_re_w;
    wire [ADDR_WIDTH-1:0] mem_raddr_w;

    assign wr_addr_w      = wr_ptr_r[ADDR_WIDTH-1:0];
    assign rd_addr_w      = rd_ptr_r[ADDR_WIDTH-1:0];
    assign rd_addr_next_w = rd_addr_w + {{(ADDR_WIDTH-1){1'b0}}, 1'b1};
    assign full_w         = (count_r == DEPTH_VALUE);
    assign empty_w        = (count_r == {CNT_WIDTH{1'b0}});
    assign s_ready        = ~full_w;
    assign s_fire_w       = s_valid & s_ready;

    assign m_valid        = out_valid_r;
    assign m_data         = out_word_r;
    assign m_fire_w       = m_valid & m_ready;
    assign load_next_w    = m_fire_w && (count_r > {{(CNT_WIDTH-1){1'b0}}, 1'b1});
    assign load_head_w    = !m_fire_w && !out_valid_r && !empty_w;
    assign mem_re_w       = load_next_w || load_head_w;
    assign mem_raddr_w    = load_next_w ? rd_addr_next_w : rd_addr_w;

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr_r    <= {CNT_WIDTH{1'b0}};
            rd_ptr_r    <= {CNT_WIDTH{1'b0}};
            count_r     <= {CNT_WIDTH{1'b0}};
            out_word_r  <= {DATA_WIDTH{1'b0}};
            out_valid_r <= 1'b0;
        end else begin
            if (s_fire_w) begin
                mem[wr_addr_w] <= s_data;
                wr_ptr_r       <= wr_ptr_r + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
            end

            if (m_fire_w) begin
                rd_ptr_r    <= rd_ptr_r + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
                out_valid_r <= load_next_w;
            end else if (!out_valid_r && !empty_w) begin
                out_valid_r <= 1'b1;
            end

            if (mem_re_w) begin
                out_word_r <= mem[mem_raddr_w];
            end

            case ({s_fire_w, m_fire_w})
                2'b10:   count_r <= count_r + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
                2'b01:   count_r <= count_r - {{(CNT_WIDTH-1){1'b0}}, 1'b1};
                default: count_r <= count_r;
            endcase
        end
    end

endmodule

`default_nettype wire
