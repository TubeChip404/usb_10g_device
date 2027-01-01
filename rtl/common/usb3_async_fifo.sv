//==============================================================================
// Module Name  : usb3_async_fifo
// Description  : Gray-pointer asynchronous FIFO with a registered read port.
//                Crosses between independent link and transceiver clocks,
//                even at equal nominal frequency. The memory is not reset.
// Clock Domain : wr_clk (write), rd_clk (read) - asynchronous.
// Reset Type   : wr_rst / rd_rst, active-high synchronous per clock domain.
// Latency      : rd_data/rd_valid are registered one cycle after a read request.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_async_fifo #(
    parameter int DATA_WIDTH = 36,
    parameter int ADDR_WIDTH = 4
) (
    input  wire                    wr_clk,
    input  wire                    wr_rst,
    input  wire                    wr_en,
    input  wire [DATA_WIDTH-1:0]   wr_data,
    output wire                    wr_full,

    input  wire                    rd_clk,
    input  wire                    rd_rst,
    input  wire                    rd_en,
    output wire [DATA_WIDTH-1:0]   rd_data,
    output wire                    rd_valid,
    output wire                    rd_empty
);
    localparam int DEPTH = 1 << ADDR_WIDTH;
    localparam int PW    = ADDR_WIDTH + 1;

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    logic [PW-1:0] wr_bin_q, wr_gray_q;
    logic [PW-1:0] rd_bin_q, rd_gray_q;
    (* ASYNC_REG = "TRUE" *) logic [PW-1:0] rd_gray_w1_q, rd_gray_w2_q;
    (* ASYNC_REG = "TRUE" *) logic [PW-1:0] wr_gray_r1_q, wr_gray_r2_q;

    logic [PW-1:0] wr_bin_n, wr_gray_n;
    logic          wr_fire;
    logic          rd_fire;
    logic [DATA_WIDTH-1:0] rd_data_q;
    logic          rd_valid_q;

    function automatic logic [PW-1:0] bin2gray(input logic [PW-1:0] b);
        bin2gray = (b >> 1) ^ b;
    endfunction

    // Write-domain next pointers.
    assign wr_fire   = wr_en & ~wr_full;
    assign wr_bin_n  = wr_bin_q + 1'b1;
    assign wr_gray_n = bin2gray(wr_bin_n);
    assign wr_full   = (wr_gray_q == {~rd_gray_w2_q[PW-1:PW-2],
                                       rd_gray_w2_q[PW-3:0]});

    // Read-domain empty flag.
    assign rd_empty = (rd_gray_q == wr_gray_r2_q);
    assign rd_fire  = rd_en & ~rd_empty;

    assign rd_data  = rd_data_q;
    assign rd_valid = rd_valid_q;

    // Write pointer, memory and synchronizer.
    always_ff @(posedge wr_clk) begin
        if (wr_rst) begin
            wr_bin_q  <= '0;
            wr_gray_q <= '0;
            rd_gray_w1_q <= '0;
            rd_gray_w2_q <= '0;
        end else begin
            if (wr_fire) begin
                mem[wr_bin_q[ADDR_WIDTH-1:0]] <= wr_data;
                wr_bin_q  <= wr_bin_n;
                wr_gray_q <= wr_gray_n;
            end
            rd_gray_w1_q <= rd_gray_q;
            rd_gray_w2_q <= rd_gray_w1_q;
        end
    end

    // Read pointer, registered read data and synchronizer.
    always_ff @(posedge rd_clk) begin
        if (rd_rst) begin
            rd_bin_q  <= '0;
            rd_gray_q <= '0;
            rd_data_q <= '0;
            rd_valid_q <= 1'b0;
            wr_gray_r1_q <= '0;
            wr_gray_r2_q <= '0;
        end else begin
            if (rd_fire) begin
                rd_data_q <= mem[rd_bin_q[ADDR_WIDTH-1:0]];
                rd_valid_q <= 1'b1;
                rd_bin_q  <= rd_bin_q + 1'b1;
                rd_gray_q <= bin2gray(rd_bin_q + 1'b1);
            end else begin
                rd_valid_q <= 1'b0;
            end
            wr_gray_r1_q <= wr_gray_q;
            wr_gray_r2_q <= wr_gray_r1_q;
        end
    end

endmodule

`default_nettype wire
