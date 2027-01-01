//==============================================================================
// Package      : usb3_pkg
// Description  : USB 3.2 Gen1x1 constants used by the hand-written SystemVerilog
//                implementation: symbols, Ordered Sets, framing, link commands,
//                header packet types and link-management subtypes.
//                Words use the core byte order: first symbol on bits [7:0].
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps
package usb3_pkg;

    // Control symbols (K codes, 6.3.5).
    localparam logic [7:0] SYM_SKP = 8'h3C; // K28.1
    localparam logic [7:0] SYM_SDP = 8'h5C; // K28.2
    localparam logic [7:0] SYM_EDB = 8'h7C; // K28.3
    localparam logic [7:0] SYM_SUB = 8'h9C; // K28.4
    localparam logic [7:0] SYM_COM = 8'hBC; // K28.5
    localparam logic [7:0] SYM_RSD = 8'hDC; // K28.6
    localparam logic [7:0] SYM_SHP = 8'hFB; // K27.7
    localparam logic [7:0] SYM_END = 8'hFD; // K29.7
    localparam logic [7:0] SYM_SLC = 8'hFE; // K30.7
    localparam logic [7:0] SYM_EPF = 8'hF7; // K23.7

    localparam logic [7:0] SYM_D0_0  = 8'h00;
    localparam logic [7:0] SYM_D5_2  = 8'h45;
    localparam logic [7:0] SYM_D10_2 = 8'h4A;
    localparam logic [7:0] SYM_D21_5 = 8'hB5;

    // Framing ordered sets (3 K symbols followed by EPF).
    localparam logic [31:0] FRAMING_SHP = {SYM_EPF, SYM_SHP, SYM_SHP, SYM_SHP};
    localparam logic [31:0] FRAMING_SDP = {SYM_EPF, SYM_SDP, SYM_SDP, SYM_SDP};
    localparam logic [31:0] FRAMING_EDB = {SYM_EPF, SYM_EDB, SYM_EDB, SYM_EDB};
    localparam logic [31:0] FRAMING_END = {SYM_EPF, SYM_END, SYM_END, SYM_END};
    localparam logic [31:0] FRAMING_SLC = {SYM_EPF, SYM_SLC, SYM_SLC, SYM_SLC};

    // TSEQ (32 symbols, 8 words).
    localparam logic [31:0] TSEQ_W0 = 32'hC017_FFBC;
    localparam logic [31:0] TSEQ_W1 = 32'h02E7_B214;
    localparam logic [31:0] TSEQ_W2 = 32'h286E_7282;
    localparam logic [31:0] TSEQ_W3 = 32'hBF6D_BEA6;
    localparam logic [31:0] TSEQ_W4 = 32'h4A4A_4A4A;
    localparam logic [31:0] TSEQ_W5 = 32'h4A4A_4A4A;
    localparam logic [31:0] TSEQ_W6 = 32'h4A4A_4A4A;
    localparam logic [31:0] TSEQ_W7 = 32'h4A4A_4A4A;

    // TS1 / TS2 body words. The link-configuration byte is inserted in word 1.
    localparam logic [31:0] TS1_W0     = 32'hBCBC_BCBC;
    localparam logic [31:0] TS1_W1     = 32'h4A4A_0000;
    localparam logic [31:0] TS1_W2     = 32'h4A4A_4A4A;
    localparam logic [31:0] TS1_W3     = 32'h4A4A_4A4A;
    localparam logic [31:0] TS1_INV_W1 = 32'hB5B5_0000;
    localparam logic [31:0] TS1_INV_W2 = 32'hB5B5_B5B5;
    localparam logic [31:0] TS1_INV_W3 = 32'hB5B5_B5B5;
    localparam logic [31:0] TS2_W0     = 32'hBCBC_BCBC;
    localparam logic [31:0] TS2_W1     = 32'h4545_0000;
    localparam logic [31:0] TS2_W2     = 32'h4545_4545;
    localparam logic [31:0] TS2_W3     = 32'h4545_4545;

    // Link Configuration byte (6.4.1.1.2): bit 0 reset, bit 2 loopback,
    // bit 3 disable scrambling.
    localparam logic [7:0] LINK_CFG_DEFAULT = 8'h00;

    // Link Commands (7.2.2.1).
    localparam logic [10:0] LCMD_LGOOD = 11'h000;
    localparam logic [10:0] LCMD_LCRD  = 11'h080;
    localparam logic [10:0] LCMD_LRTY  = 11'h100;
    localparam logic [10:0] LCMD_LBAD  = 11'h180;
    localparam logic [10:0] LCMD_LGO_U = 11'h200;
    localparam logic [10:0] LCMD_LAU   = 11'h280;
    localparam logic [10:0] LCMD_LXU   = 11'h300;
    localparam logic [10:0] LCMD_LPMA  = 11'h380;
    localparam logic [10:0] LCMD_LUP   = 11'h400;

    // Gen 2 (SuperSpeedPlus, 10 Gbps, 128b/132b) constants (USB 3.2 ch. 6 & 7).
    localparam logic [3:0]  GEN2_HDR_DATA     = 4'b0011;
    localparam logic [3:0]  GEN2_HDR_CTRL     = 4'b1100;
    localparam logic [7:0]  GEN2_SYM_SKP      = 8'hCC;
    localparam logic [7:0]  GEN2_SYM_SKPEND   = 8'h33;
    localparam logic [7:0]  GEN2_SYM_SDS      = 8'hE1;
    localparam logic [7:0]  GEN2_SYM_TS1      = 8'h1E;
    localparam logic [7:0]  GEN2_SYM_TS2      = 8'h2D;
    localparam logic [7:0]  GEN2_SYM_TSEQ     = 8'h87;
    localparam logic [7:0]  GEN2_SYM_IDLE     = 8'h5A;

    // Gen 2 framing symbols (scrambled, inside Data Blocks only).
    localparam logic [7:0]  GEN2_SYM_SHP      = 8'h9A;
    localparam logic [7:0]  GEN2_SYM_DPHP     = 8'h95;
    localparam logic [7:0]  GEN2_SYM_SDP      = 8'h96;
    localparam logic [7:0]  GEN2_SYM_EDB      = 8'h69;
    localparam logic [7:0]  GEN2_SYM_END      = 8'h65;
    localparam logic [7:0]  GEN2_SYM_SLC      = 8'h4B;
    localparam logic [7:0]  GEN2_SYM_EPF      = 8'h36;

    // Gen 2 scrambler polynomial & seed (Lane 0).
    localparam logic [22:0] GEN2_LFSR_SEED    = 23'h1DBFBC;
    localparam logic [22:0] GEN2_LFSR_TAPS    = 23'h210125;

    // Gen 2 DC balance override bytes (USB 3.2 6.4.1.2.2).
    localparam logic [7:0]  GEN2_DC_RED_ONE_14  = 8'h20;
    localparam logic [7:0]  GEN2_DC_RED_ONE_15  = 8'h08;
    localparam logic [7:0]  GEN2_DC_RED_ZERO_14 = 8'hDF;
    localparam logic [7:0]  GEN2_DC_RED_ZERO_15 = 8'hF7;

    // Gen 2 fixed Ordered Set 128-bit payloads (Symbol 0 in [7:0]).
    localparam logic [127:0] GEN2_SYNC_PAYLOAD = {8{16'hFF00}};
    localparam logic [127:0] GEN2_SDS_PAYLOAD  = {{12{8'h55}}, {4{GEN2_SYM_SDS}}};
    localparam logic [127:0] GEN2_IDLE_PAYLOAD = {16{GEN2_SYM_IDLE}};

    // SuperSpeedPlus Transfer Type (TT) field in DW1[14:12] (USB 3.2 8.5/8.6).
    localparam logic [2:0]  TT_CONTROL        = 3'b100;
    localparam logic [2:0]  TT_ISOCHRONOUS    = 3'b101;
    localparam logic [2:0]  TT_BULK           = 3'b110;
    localparam logic [2:0]  TT_INTERRUPT      = 3'b111;

    // SSP Polling SCD1 / SCD2 4-bit patterns (LSB first).
    localparam logic [3:0]  SSP_SCD1          = 4'b0010;
    localparam logic [3:0]  SSP_SCD2          = 4'b1101;

    // Header packet types (8.2).
    localparam logic [4:0] TYPE_LMP = 5'h00;
    localparam logic [4:0] TYPE_TP  = 5'h04;
    localparam logic [4:0] TYPE_DP  = 5'h08;
    localparam logic [4:0] TYPE_ITP = 5'h0C;

    // LMP subtypes (8.4).
    localparam logic [3:0] LMP_SUB_SET_LINK_FUNC = 4'd1;
    localparam logic [3:0] LMP_SUB_U2_INACT      = 4'd2;
    localparam logic [3:0] LMP_SUB_PORT_CAP      = 4'd4;
    localparam logic [3:0] LMP_SUB_PORT_CFG      = 4'd5;
    localparam logic [3:0] LMP_SUB_PORT_CFG_RESP = 4'd6;

    // TP subtypes (8.5).
    localparam logic [3:0] TP_SUB_ACK       = 4'h1;
    localparam logic [3:0] TP_SUB_NRDY      = 4'h2;
    localparam logic [3:0] TP_SUB_ERDY      = 4'h3;
    localparam logic [3:0] TP_SUB_STATUS    = 4'h4;
    localparam logic [3:0] TP_SUB_STALL     = 4'h5;
    localparam logic [3:0] TP_SUB_PING      = 4'h7;
    localparam logic [3:0] TP_SUB_PING_RESP = 4'h8;

    // Standard device requests (chapter 9).
    localparam logic [7:0] REQ_GET_STATUS        = 8'h00;
    localparam logic [7:0] REQ_CLEAR_FEATURE     = 8'h01;
    localparam logic [7:0] REQ_SET_FEATURE       = 8'h03;
    localparam logic [7:0] REQ_SET_ADDRESS       = 8'h05;
    localparam logic [7:0] REQ_GET_DESCRIPTOR    = 8'h06;
    localparam logic [7:0] REQ_SET_DESCRIPTOR    = 8'h07;
    localparam logic [7:0] REQ_GET_CONFIGURATION = 8'h08;
    localparam logic [7:0] REQ_SET_CONFIGURATION = 8'h09;
    localparam logic [7:0] REQ_GET_INTERFACE     = 8'h0A;
    localparam logic [7:0] REQ_SET_INTERFACE     = 8'h0B;
    localparam logic [7:0] REQ_VENDOR_IN         = 8'hA0;
    localparam logic [7:0] REQ_VENDOR_OUT        = 8'hA1;

    // Descriptor types.
    localparam logic [7:0] DESC_DEVICE    = 8'h01;
    localparam logic [7:0] DESC_CONFIG    = 8'h02;
    localparam logic [7:0] DESC_STRING    = 8'h03;
    localparam logic [7:0] DESC_INTERFACE = 8'h04;
    localparam logic [7:0] DESC_ENDPOINT  = 8'h05;
    localparam logic [7:0] DESC_BOS       = 8'h0F;
    localparam logic [7:0] DESC_SS_EP_COMP = 8'h30;

    // Device state / buffering.
    localparam int MAX_PACKET_BYTES = 1024;
    localparam int EP0_MAX_PACKET   = 512;
    localparam int LINK_HP_BUFFERS  = 1;
    localparam int GTP_TX_DIV       = 2;
    localparam logic [15:0] VID      = 16'h1D50;
    localparam logic [15:0] PID      = 16'h605A;
    localparam logic [15:0] BCD_DEV  = 16'h0100;

    // Device descriptor length and configuration total length.
    localparam int DEVICE_DESC_LEN  = 18;
    localparam int CONFIG_DESC_LEN  = 44;
    localparam int BOS_DESC_LEN     = 22;

    // -------------------------------------------------------------------------
    // Header field helpers (8.5 / 8.6). The address is inserted by the protocol
    // layer as {dev_addr[6:0], 20'b0, type[4:0]}.
    // -------------------------------------------------------------------------
    function automatic logic [31:0] usb3_tp_dw1 (
        input logic [3:0] subtype,
        input logic [3:0] ept,
        input logic       direction,
        input logic [4:0] nump,
        input logic [4:0] seq,
        input logic       retry
    );
        usb3_tp_dw1 = {6'b000000, seq, nump, 4'b0000, ept, direction,
                       retry, 2'b00, subtype};
    endfunction

    function automatic logic [31:0] usb3_dph_dw1 (
        input logic [4:0]  seq,
        input logic [3:0]  ept,
        input logic        direction,
        input logic [15:0] length,
        input logic        eob,
        input logic        setup
    );
        usb3_dph_dw1 = {length, setup, 3'b000, ept, direction, eob,
                        1'b0, seq};
    endfunction

endpackage
`default_nettype wire
