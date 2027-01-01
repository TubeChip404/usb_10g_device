//==============================================================================
// Module Name  : usb3_reset_sync
// Description  : Reset synchronizer: asynchronous assertion when the PLL is not
//                locked, synchronous release on clk125.
// Clock Domain : clk (125 MHz).
// Reset Type   : active-high; optional fully synchronous output for RAM controls.
// Latency      : 2 clk edges after pll_locked rises, 4 with SYNC_OUTPUT.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_reset_sync #(
    parameter SYNC_OUTPUT = 1'b0
) (
    input  wire clk,
    input  wire pll_locked,
    output wire rst
);

    (* ASYNC_REG = "TRUE" *) reg rst_meta_r;
    (* ASYNC_REG = "TRUE" *) reg rst_sync_r;

    always @(posedge clk or negedge pll_locked) begin
        if (!pll_locked) begin
            rst_meta_r <= 1'b1;
            rst_sync_r <= 1'b1;
        end else begin
            // Shift a 0 through the two synchronizer stages.
            rst_meta_r <= 1'b0;
            rst_sync_r <= rst_meta_r;
        end
    end

    generate
        if (SYNC_OUTPUT) begin : g_sync_output
            // The asynchronous pair above captures loss of lock even with the
            // clock stopped. Synchronize assertion as well as release before
            // driving BRAM enables; neither output stage has an async control.
            (* ASYNC_REG = "TRUE" *) reg [1:0] local_rst = 2'b11;
            always @(posedge clk) local_rst <= {local_rst[0], rst_sync_r};
            assign rst = local_rst[1];
        end else begin : g_async_output
            assign rst = rst_sync_r;
        end
    endgenerate

endmodule

`default_nettype wire
