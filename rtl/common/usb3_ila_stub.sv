//==============================================================================
// ILA debug stubs used by the production build.
// The ILA build replaces this file with usb3_ila_debug.sv and the generated
// ila_sys / ila_rx IP cores.
//==============================================================================
`default_nettype none

module usb3_ila_sys (
    input  wire        clk,
    input  wire [4:0]  ltssm_state,
    input  wire [63:0] dbg_phy,
    input  wire [63:0] dbg_top,
    input  wire [31:0] dbg_stat,
    output wire [31:0] dbg_ctrl
);
    assign dbg_ctrl = 32'd0;
endmodule

module usb3_ila_rx (
    input  wire        clk,
    input  wire [19:0] rx_code,
    input  wire [16:0] rx_flags,
    input  wire [35:0] rx_word
);
endmodule

`default_nettype wire
