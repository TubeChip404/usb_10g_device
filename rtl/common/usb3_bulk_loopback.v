//==============================================================================
// Module Name  : usb3_bulk_loopback
// Description  : Synchronous stream FIFO used to bridge Bulk OUT to Bulk IN.
//                Stores {last, keep, data} and preserves byte-enable and packet
//                boundaries. The storage array is intentionally not reset so
//                Vivado infers block RAM.
// Clock Domain : clk (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Latency      : first valid word 1 cycle after input handshake;
//                one word per cycle sustained while ready is high.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_bulk_loopback #(
    parameter integer DATA_WIDTH = 32,
    parameter integer KEEP_WIDTH = 4,
    parameter integer FIFO_DEPTH = 4096
) (
    input  wire                  clk,
    input  wire                  rst,

    // Bulk OUT stream from the USB core (sink side).
    input  wire                  s_axis_tvalid,
    output wire                  s_axis_tready,
    input  wire [DATA_WIDTH-1:0] s_axis_tdata,
    input  wire [KEEP_WIDTH-1:0] s_axis_tkeep,
    input  wire                  s_axis_tlast,

    // Bulk IN stream to the USB core (source side).
    output wire                  m_axis_tvalid,
    input  wire                  m_axis_tready,
    output wire [DATA_WIDTH-1:0] m_axis_tdata,
    output wire [KEEP_WIDTH-1:0] m_axis_tkeep,
    output wire                  m_axis_tlast
);

    localparam integer WORD_WIDTH = DATA_WIDTH + KEEP_WIDTH + 1;
    localparam integer ADDR_WIDTH = (FIFO_DEPTH > 1) ? $clog2(FIFO_DEPTH) : 1;
    localparam integer CNT_WIDTH  = ADDR_WIDTH + 1;
    localparam [CNT_WIDTH-1:0] DEPTH_VALUE = FIFO_DEPTH;

    (* ram_style = "block" *) reg [WORD_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    reg [ADDR_WIDTH-1:0] wr_ptr_r;
    reg [ADDR_WIDTH-1:0] rd_ptr_r;
    reg [CNT_WIDTH-1:0] count_r;
    reg [WORD_WIDTH-1:0] mem_word_r, head_r;
    reg                  head_sel_r;

    // The registered head counts towards FIFO_DEPTH. RAM contains only the
    // tail, so simultaneous RAM reads and writes never use the same address.
    wire [WORD_WIDTH-1:0] s_word_w = {s_axis_tlast, s_axis_tkeep, s_axis_tdata};
    wire [WORD_WIDTH-1:0] out_word_w = head_sel_r ? head_r : mem_word_r;
    wire s_fire_w = s_axis_tvalid && s_axis_tready;
    wire m_fire_w = m_axis_tvalid && m_axis_tready;
    wire bypass_w = !m_axis_tvalid || (m_fire_w && count_r == 1);
    wire mem_we_w = s_fire_w && !bypass_w;
    wire mem_re_w = m_fire_w && count_r > 1;

    assign s_axis_tready  = (count_r != DEPTH_VALUE);
    assign m_axis_tvalid  = (count_r != 0);
    assign {m_axis_tlast, m_axis_tkeep, m_axis_tdata} = out_word_w;

    function [ADDR_WIDTH-1:0] advance;
        input [ADDR_WIDTH-1:0] ptr;
        begin
            advance = (ptr == FIFO_DEPTH-1) ? 0 : ptr + 1'b1;
        end
    endfunction

    // Keep the BRAM read register separate from the bypass mux. No RAM
    // access is needed at all for an unstalled, initially empty stream.
    always @(posedge clk) begin
        if (!rst && mem_we_w) mem[wr_ptr_r] <= s_word_w;
        if (!rst && mem_re_w) mem_word_r <= mem[rd_ptr_r];
    end

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr_r    <= {ADDR_WIDTH{1'b0}};
            rd_ptr_r    <= {ADDR_WIDTH{1'b0}};
            count_r     <= {CNT_WIDTH{1'b0}};
            head_r      <= {WORD_WIDTH{1'b0}};
            head_sel_r  <= 1'b1;
        end else begin
            if (mem_we_w) wr_ptr_r <= advance(wr_ptr_r);
            if (mem_re_w) begin
                rd_ptr_r <= advance(rd_ptr_r);
                head_sel_r <= 1'b0;
            end else if (s_fire_w && bypass_w) begin
                head_r <= s_word_w;
                head_sel_r <= 1'b1;
            end

            // Occupancy tracking. Simultaneous read and write keeps count.
            case ({s_fire_w, m_fire_w})
                2'b10:   count_r <= count_r + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
                2'b01:   count_r <= count_r - {{(CNT_WIDTH-1){1'b0}}, 1'b1};
                default: count_r <= count_r;
            endcase
        end
    end

endmodule

`default_nettype wire
