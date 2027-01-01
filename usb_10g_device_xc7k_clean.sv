// Auto-generated single-file clean RTL for usb_10g_device (Kintex-7 AX7325).
// Source: rtl/ (run scripts/make_clean.py after editing rtl/).
// Do not edit this generated file directly.

// ===== rtl/common/usb3_pkg.sv =====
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

// ===== rtl/common/usb3_8b10b_pkg.sv =====
//==============================================================================
// Package      : usb3_8b10b_pkg
// Description  : USB3 Gen1 8b/10b lookup functions (USB 3.2 6.3.1).
//                The tables are generated from the standard 5b/6b, 3b/4b and
//                running-disparity rules, not from a synthesized netlist.
//                Code bit order matches the fabric 8b/10b code path used by
//                the transceiver wrapper (LSB-first serialisation order).
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps
package usb3_8b10b_pkg;

  // Return {rd_out, code[9:0]} for one 8b/10b symbol.
  // key = {k, d[7:0], rd_in}
  function automatic logic [10:0] enc_lut(
      input logic [7:0] d,
      input logic       k,
      input logic       rd_in
  );
    logic [9:0] key;
    begin
      key = {k, d, rd_in};
      case (key)
        10'h000: enc_lut = 11'h0B9;
        10'h001: enc_lut = 11'h746;
        10'h002: enc_lut = 11'h0AE;
        10'h003: enc_lut = 11'h751;
        10'h004: enc_lut = 11'h0AD;
        10'h005: enc_lut = 11'h752;
        10'h006: enc_lut = 11'h763;
        10'h007: enc_lut = 11'h0A3;
        10'h008: enc_lut = 11'h0AB;
        10'h009: enc_lut = 11'h754;
        10'h00A: enc_lut = 11'h765;
        10'h00B: enc_lut = 11'h0A5;
        10'h00C: enc_lut = 11'h766;
        10'h00D: enc_lut = 11'h0A6;
        10'h00E: enc_lut = 11'h747;
        10'h00F: enc_lut = 11'h0B8;
        10'h010: enc_lut = 11'h0A7;
        10'h011: enc_lut = 11'h758;
        10'h012: enc_lut = 11'h769;
        10'h013: enc_lut = 11'h0A9;
        10'h014: enc_lut = 11'h76A;
        10'h015: enc_lut = 11'h0AA;
        10'h016: enc_lut = 11'h74B;
        10'h017: enc_lut = 11'h08B;
        10'h018: enc_lut = 11'h76C;
        10'h019: enc_lut = 11'h0AC;
        10'h01A: enc_lut = 11'h74D;
        10'h01B: enc_lut = 11'h08D;
        10'h01C: enc_lut = 11'h74E;
        10'h01D: enc_lut = 11'h08E;
        10'h01E: enc_lut = 11'h0BA;
        10'h01F: enc_lut = 11'h745;
        10'h020: enc_lut = 11'h0B6;
        10'h021: enc_lut = 11'h749;
        10'h022: enc_lut = 11'h771;
        10'h023: enc_lut = 11'h0B1;
        10'h024: enc_lut = 11'h772;
        10'h025: enc_lut = 11'h0B2;
        10'h026: enc_lut = 11'h753;
        10'h027: enc_lut = 11'h093;
        10'h028: enc_lut = 11'h774;
        10'h029: enc_lut = 11'h0B4;
        10'h02A: enc_lut = 11'h755;
        10'h02B: enc_lut = 11'h095;
        10'h02C: enc_lut = 11'h756;
        10'h02D: enc_lut = 11'h096;
        10'h02E: enc_lut = 11'h097;
        10'h02F: enc_lut = 11'h768;
        10'h030: enc_lut = 11'h0B3;
        10'h031: enc_lut = 11'h74C;
        10'h032: enc_lut = 11'h759;
        10'h033: enc_lut = 11'h099;
        10'h034: enc_lut = 11'h75A;
        10'h035: enc_lut = 11'h09A;
        10'h036: enc_lut = 11'h09B;
        10'h037: enc_lut = 11'h764;
        10'h038: enc_lut = 11'h75C;
        10'h039: enc_lut = 11'h09C;
        10'h03A: enc_lut = 11'h09D;
        10'h03B: enc_lut = 11'h762;
        10'h03C: enc_lut = 11'h09E;
        10'h03D: enc_lut = 11'h761;
        10'h03E: enc_lut = 11'h0B5;
        10'h03F: enc_lut = 11'h74A;
        10'h040: enc_lut = 11'h679;
        10'h041: enc_lut = 11'h246;
        10'h042: enc_lut = 11'h66E;
        10'h043: enc_lut = 11'h251;
        10'h044: enc_lut = 11'h66D;
        10'h045: enc_lut = 11'h252;
        10'h046: enc_lut = 11'h263;
        10'h047: enc_lut = 11'h663;
        10'h048: enc_lut = 11'h66B;
        10'h049: enc_lut = 11'h254;
        10'h04A: enc_lut = 11'h265;
        10'h04B: enc_lut = 11'h665;
        10'h04C: enc_lut = 11'h266;
        10'h04D: enc_lut = 11'h666;
        10'h04E: enc_lut = 11'h247;
        10'h04F: enc_lut = 11'h678;
        10'h050: enc_lut = 11'h667;
        10'h051: enc_lut = 11'h258;
        10'h052: enc_lut = 11'h269;
        10'h053: enc_lut = 11'h669;
        10'h054: enc_lut = 11'h26A;
        10'h055: enc_lut = 11'h66A;
        10'h056: enc_lut = 11'h24B;
        10'h057: enc_lut = 11'h64B;
        10'h058: enc_lut = 11'h26C;
        10'h059: enc_lut = 11'h66C;
        10'h05A: enc_lut = 11'h24D;
        10'h05B: enc_lut = 11'h64D;
        10'h05C: enc_lut = 11'h24E;
        10'h05D: enc_lut = 11'h64E;
        10'h05E: enc_lut = 11'h67A;
        10'h05F: enc_lut = 11'h245;
        10'h060: enc_lut = 11'h676;
        10'h061: enc_lut = 11'h249;
        10'h062: enc_lut = 11'h271;
        10'h063: enc_lut = 11'h671;
        10'h064: enc_lut = 11'h272;
        10'h065: enc_lut = 11'h672;
        10'h066: enc_lut = 11'h253;
        10'h067: enc_lut = 11'h653;
        10'h068: enc_lut = 11'h274;
        10'h069: enc_lut = 11'h674;
        10'h06A: enc_lut = 11'h255;
        10'h06B: enc_lut = 11'h655;
        10'h06C: enc_lut = 11'h256;
        10'h06D: enc_lut = 11'h656;
        10'h06E: enc_lut = 11'h657;
        10'h06F: enc_lut = 11'h268;
        10'h070: enc_lut = 11'h673;
        10'h071: enc_lut = 11'h24C;
        10'h072: enc_lut = 11'h259;
        10'h073: enc_lut = 11'h659;
        10'h074: enc_lut = 11'h25A;
        10'h075: enc_lut = 11'h65A;
        10'h076: enc_lut = 11'h65B;
        10'h077: enc_lut = 11'h264;
        10'h078: enc_lut = 11'h25C;
        10'h079: enc_lut = 11'h65C;
        10'h07A: enc_lut = 11'h65D;
        10'h07B: enc_lut = 11'h262;
        10'h07C: enc_lut = 11'h65E;
        10'h07D: enc_lut = 11'h261;
        10'h07E: enc_lut = 11'h675;
        10'h07F: enc_lut = 11'h24A;
        10'h080: enc_lut = 11'h6B9;
        10'h081: enc_lut = 11'h286;
        10'h082: enc_lut = 11'h6AE;
        10'h083: enc_lut = 11'h291;
        10'h084: enc_lut = 11'h6AD;
        10'h085: enc_lut = 11'h292;
        10'h086: enc_lut = 11'h2A3;
        10'h087: enc_lut = 11'h6A3;
        10'h088: enc_lut = 11'h6AB;
        10'h089: enc_lut = 11'h294;
        10'h08A: enc_lut = 11'h2A5;
        10'h08B: enc_lut = 11'h6A5;
        10'h08C: enc_lut = 11'h2A6;
        10'h08D: enc_lut = 11'h6A6;
        10'h08E: enc_lut = 11'h287;
        10'h08F: enc_lut = 11'h6B8;
        10'h090: enc_lut = 11'h6A7;
        10'h091: enc_lut = 11'h298;
        10'h092: enc_lut = 11'h2A9;
        10'h093: enc_lut = 11'h6A9;
        10'h094: enc_lut = 11'h2AA;
        10'h095: enc_lut = 11'h6AA;
        10'h096: enc_lut = 11'h28B;
        10'h097: enc_lut = 11'h68B;
        10'h098: enc_lut = 11'h2AC;
        10'h099: enc_lut = 11'h6AC;
        10'h09A: enc_lut = 11'h28D;
        10'h09B: enc_lut = 11'h68D;
        10'h09C: enc_lut = 11'h28E;
        10'h09D: enc_lut = 11'h68E;
        10'h09E: enc_lut = 11'h6BA;
        10'h09F: enc_lut = 11'h285;
        10'h0A0: enc_lut = 11'h6B6;
        10'h0A1: enc_lut = 11'h289;
        10'h0A2: enc_lut = 11'h2B1;
        10'h0A3: enc_lut = 11'h6B1;
        10'h0A4: enc_lut = 11'h2B2;
        10'h0A5: enc_lut = 11'h6B2;
        10'h0A6: enc_lut = 11'h293;
        10'h0A7: enc_lut = 11'h693;
        10'h0A8: enc_lut = 11'h2B4;
        10'h0A9: enc_lut = 11'h6B4;
        10'h0AA: enc_lut = 11'h295;
        10'h0AB: enc_lut = 11'h695;
        10'h0AC: enc_lut = 11'h296;
        10'h0AD: enc_lut = 11'h696;
        10'h0AE: enc_lut = 11'h697;
        10'h0AF: enc_lut = 11'h2A8;
        10'h0B0: enc_lut = 11'h6B3;
        10'h0B1: enc_lut = 11'h28C;
        10'h0B2: enc_lut = 11'h299;
        10'h0B3: enc_lut = 11'h699;
        10'h0B4: enc_lut = 11'h29A;
        10'h0B5: enc_lut = 11'h69A;
        10'h0B6: enc_lut = 11'h69B;
        10'h0B7: enc_lut = 11'h2A4;
        10'h0B8: enc_lut = 11'h29C;
        10'h0B9: enc_lut = 11'h69C;
        10'h0BA: enc_lut = 11'h69D;
        10'h0BB: enc_lut = 11'h2A2;
        10'h0BC: enc_lut = 11'h69E;
        10'h0BD: enc_lut = 11'h2A1;
        10'h0BE: enc_lut = 11'h6B5;
        10'h0BF: enc_lut = 11'h28A;
        10'h0C0: enc_lut = 11'h739;
        10'h0C1: enc_lut = 11'h0C6;
        10'h0C2: enc_lut = 11'h72E;
        10'h0C3: enc_lut = 11'h0D1;
        10'h0C4: enc_lut = 11'h72D;
        10'h0C5: enc_lut = 11'h0D2;
        10'h0C6: enc_lut = 11'h0E3;
        10'h0C7: enc_lut = 11'h723;
        10'h0C8: enc_lut = 11'h72B;
        10'h0C9: enc_lut = 11'h0D4;
        10'h0CA: enc_lut = 11'h0E5;
        10'h0CB: enc_lut = 11'h725;
        10'h0CC: enc_lut = 11'h0E6;
        10'h0CD: enc_lut = 11'h726;
        10'h0CE: enc_lut = 11'h0C7;
        10'h0CF: enc_lut = 11'h738;
        10'h0D0: enc_lut = 11'h727;
        10'h0D1: enc_lut = 11'h0D8;
        10'h0D2: enc_lut = 11'h0E9;
        10'h0D3: enc_lut = 11'h729;
        10'h0D4: enc_lut = 11'h0EA;
        10'h0D5: enc_lut = 11'h72A;
        10'h0D6: enc_lut = 11'h0CB;
        10'h0D7: enc_lut = 11'h70B;
        10'h0D8: enc_lut = 11'h0EC;
        10'h0D9: enc_lut = 11'h72C;
        10'h0DA: enc_lut = 11'h0CD;
        10'h0DB: enc_lut = 11'h70D;
        10'h0DC: enc_lut = 11'h0CE;
        10'h0DD: enc_lut = 11'h70E;
        10'h0DE: enc_lut = 11'h73A;
        10'h0DF: enc_lut = 11'h0C5;
        10'h0E0: enc_lut = 11'h736;
        10'h0E1: enc_lut = 11'h0C9;
        10'h0E2: enc_lut = 11'h0F1;
        10'h0E3: enc_lut = 11'h731;
        10'h0E4: enc_lut = 11'h0F2;
        10'h0E5: enc_lut = 11'h732;
        10'h0E6: enc_lut = 11'h0D3;
        10'h0E7: enc_lut = 11'h713;
        10'h0E8: enc_lut = 11'h0F4;
        10'h0E9: enc_lut = 11'h734;
        10'h0EA: enc_lut = 11'h0D5;
        10'h0EB: enc_lut = 11'h715;
        10'h0EC: enc_lut = 11'h0D6;
        10'h0ED: enc_lut = 11'h716;
        10'h0EE: enc_lut = 11'h717;
        10'h0EF: enc_lut = 11'h0E8;
        10'h0F0: enc_lut = 11'h733;
        10'h0F1: enc_lut = 11'h0CC;
        10'h0F2: enc_lut = 11'h0D9;
        10'h0F3: enc_lut = 11'h719;
        10'h0F4: enc_lut = 11'h0DA;
        10'h0F5: enc_lut = 11'h71A;
        10'h0F6: enc_lut = 11'h71B;
        10'h0F7: enc_lut = 11'h0E4;
        10'h0F8: enc_lut = 11'h0DC;
        10'h0F9: enc_lut = 11'h71C;
        10'h0FA: enc_lut = 11'h71D;
        10'h0FB: enc_lut = 11'h0E2;
        10'h0FC: enc_lut = 11'h71E;
        10'h0FD: enc_lut = 11'h0E1;
        10'h0FE: enc_lut = 11'h735;
        10'h0FF: enc_lut = 11'h0CA;
        10'h100: enc_lut = 11'h139;
        10'h101: enc_lut = 11'h6C6;
        10'h102: enc_lut = 11'h12E;
        10'h103: enc_lut = 11'h6D1;
        10'h104: enc_lut = 11'h12D;
        10'h105: enc_lut = 11'h6D2;
        10'h106: enc_lut = 11'h6E3;
        10'h107: enc_lut = 11'h123;
        10'h108: enc_lut = 11'h12B;
        10'h109: enc_lut = 11'h6D4;
        10'h10A: enc_lut = 11'h6E5;
        10'h10B: enc_lut = 11'h125;
        10'h10C: enc_lut = 11'h6E6;
        10'h10D: enc_lut = 11'h126;
        10'h10E: enc_lut = 11'h6C7;
        10'h10F: enc_lut = 11'h138;
        10'h110: enc_lut = 11'h127;
        10'h111: enc_lut = 11'h6D8;
        10'h112: enc_lut = 11'h6E9;
        10'h113: enc_lut = 11'h129;
        10'h114: enc_lut = 11'h6EA;
        10'h115: enc_lut = 11'h12A;
        10'h116: enc_lut = 11'h6CB;
        10'h117: enc_lut = 11'h10B;
        10'h118: enc_lut = 11'h6EC;
        10'h119: enc_lut = 11'h12C;
        10'h11A: enc_lut = 11'h6CD;
        10'h11B: enc_lut = 11'h10D;
        10'h11C: enc_lut = 11'h6CE;
        10'h11D: enc_lut = 11'h10E;
        10'h11E: enc_lut = 11'h13A;
        10'h11F: enc_lut = 11'h6C5;
        10'h120: enc_lut = 11'h136;
        10'h121: enc_lut = 11'h6C9;
        10'h122: enc_lut = 11'h6F1;
        10'h123: enc_lut = 11'h131;
        10'h124: enc_lut = 11'h6F2;
        10'h125: enc_lut = 11'h132;
        10'h126: enc_lut = 11'h6D3;
        10'h127: enc_lut = 11'h113;
        10'h128: enc_lut = 11'h6F4;
        10'h129: enc_lut = 11'h134;
        10'h12A: enc_lut = 11'h6D5;
        10'h12B: enc_lut = 11'h115;
        10'h12C: enc_lut = 11'h6D6;
        10'h12D: enc_lut = 11'h116;
        10'h12E: enc_lut = 11'h117;
        10'h12F: enc_lut = 11'h6E8;
        10'h130: enc_lut = 11'h133;
        10'h131: enc_lut = 11'h6CC;
        10'h132: enc_lut = 11'h6D9;
        10'h133: enc_lut = 11'h119;
        10'h134: enc_lut = 11'h6DA;
        10'h135: enc_lut = 11'h11A;
        10'h136: enc_lut = 11'h11B;
        10'h137: enc_lut = 11'h6E4;
        10'h138: enc_lut = 11'h6DC;
        10'h139: enc_lut = 11'h11C;
        10'h13A: enc_lut = 11'h11D;
        10'h13B: enc_lut = 11'h6E2;
        10'h13C: enc_lut = 11'h11E;
        10'h13D: enc_lut = 11'h6E1;
        10'h13E: enc_lut = 11'h135;
        10'h13F: enc_lut = 11'h6CA;
        10'h140: enc_lut = 11'h579;
        10'h141: enc_lut = 11'h146;
        10'h142: enc_lut = 11'h56E;
        10'h143: enc_lut = 11'h151;
        10'h144: enc_lut = 11'h56D;
        10'h145: enc_lut = 11'h152;
        10'h146: enc_lut = 11'h163;
        10'h147: enc_lut = 11'h563;
        10'h148: enc_lut = 11'h56B;
        10'h149: enc_lut = 11'h154;
        10'h14A: enc_lut = 11'h165;
        10'h14B: enc_lut = 11'h565;
        10'h14C: enc_lut = 11'h166;
        10'h14D: enc_lut = 11'h566;
        10'h14E: enc_lut = 11'h147;
        10'h14F: enc_lut = 11'h578;
        10'h150: enc_lut = 11'h567;
        10'h151: enc_lut = 11'h158;
        10'h152: enc_lut = 11'h169;
        10'h153: enc_lut = 11'h569;
        10'h154: enc_lut = 11'h16A;
        10'h155: enc_lut = 11'h56A;
        10'h156: enc_lut = 11'h14B;
        10'h157: enc_lut = 11'h54B;
        10'h158: enc_lut = 11'h16C;
        10'h159: enc_lut = 11'h56C;
        10'h15A: enc_lut = 11'h14D;
        10'h15B: enc_lut = 11'h54D;
        10'h15C: enc_lut = 11'h14E;
        10'h15D: enc_lut = 11'h54E;
        10'h15E: enc_lut = 11'h57A;
        10'h15F: enc_lut = 11'h145;
        10'h160: enc_lut = 11'h576;
        10'h161: enc_lut = 11'h149;
        10'h162: enc_lut = 11'h171;
        10'h163: enc_lut = 11'h571;
        10'h164: enc_lut = 11'h172;
        10'h165: enc_lut = 11'h572;
        10'h166: enc_lut = 11'h153;
        10'h167: enc_lut = 11'h553;
        10'h168: enc_lut = 11'h174;
        10'h169: enc_lut = 11'h574;
        10'h16A: enc_lut = 11'h155;
        10'h16B: enc_lut = 11'h555;
        10'h16C: enc_lut = 11'h156;
        10'h16D: enc_lut = 11'h556;
        10'h16E: enc_lut = 11'h557;
        10'h16F: enc_lut = 11'h168;
        10'h170: enc_lut = 11'h573;
        10'h171: enc_lut = 11'h14C;
        10'h172: enc_lut = 11'h159;
        10'h173: enc_lut = 11'h559;
        10'h174: enc_lut = 11'h15A;
        10'h175: enc_lut = 11'h55A;
        10'h176: enc_lut = 11'h55B;
        10'h177: enc_lut = 11'h164;
        10'h178: enc_lut = 11'h15C;
        10'h179: enc_lut = 11'h55C;
        10'h17A: enc_lut = 11'h55D;
        10'h17B: enc_lut = 11'h162;
        10'h17C: enc_lut = 11'h55E;
        10'h17D: enc_lut = 11'h161;
        10'h17E: enc_lut = 11'h575;
        10'h17F: enc_lut = 11'h14A;
        10'h180: enc_lut = 11'h5B9;
        10'h181: enc_lut = 11'h186;
        10'h182: enc_lut = 11'h5AE;
        10'h183: enc_lut = 11'h191;
        10'h184: enc_lut = 11'h5AD;
        10'h185: enc_lut = 11'h192;
        10'h186: enc_lut = 11'h1A3;
        10'h187: enc_lut = 11'h5A3;
        10'h188: enc_lut = 11'h5AB;
        10'h189: enc_lut = 11'h194;
        10'h18A: enc_lut = 11'h1A5;
        10'h18B: enc_lut = 11'h5A5;
        10'h18C: enc_lut = 11'h1A6;
        10'h18D: enc_lut = 11'h5A6;
        10'h18E: enc_lut = 11'h187;
        10'h18F: enc_lut = 11'h5B8;
        10'h190: enc_lut = 11'h5A7;
        10'h191: enc_lut = 11'h198;
        10'h192: enc_lut = 11'h1A9;
        10'h193: enc_lut = 11'h5A9;
        10'h194: enc_lut = 11'h1AA;
        10'h195: enc_lut = 11'h5AA;
        10'h196: enc_lut = 11'h18B;
        10'h197: enc_lut = 11'h58B;
        10'h198: enc_lut = 11'h1AC;
        10'h199: enc_lut = 11'h5AC;
        10'h19A: enc_lut = 11'h18D;
        10'h19B: enc_lut = 11'h58D;
        10'h19C: enc_lut = 11'h18E;
        10'h19D: enc_lut = 11'h58E;
        10'h19E: enc_lut = 11'h5BA;
        10'h19F: enc_lut = 11'h185;
        10'h1A0: enc_lut = 11'h5B6;
        10'h1A1: enc_lut = 11'h189;
        10'h1A2: enc_lut = 11'h1B1;
        10'h1A3: enc_lut = 11'h5B1;
        10'h1A4: enc_lut = 11'h1B2;
        10'h1A5: enc_lut = 11'h5B2;
        10'h1A6: enc_lut = 11'h193;
        10'h1A7: enc_lut = 11'h593;
        10'h1A8: enc_lut = 11'h1B4;
        10'h1A9: enc_lut = 11'h5B4;
        10'h1AA: enc_lut = 11'h195;
        10'h1AB: enc_lut = 11'h595;
        10'h1AC: enc_lut = 11'h196;
        10'h1AD: enc_lut = 11'h596;
        10'h1AE: enc_lut = 11'h597;
        10'h1AF: enc_lut = 11'h1A8;
        10'h1B0: enc_lut = 11'h5B3;
        10'h1B1: enc_lut = 11'h18C;
        10'h1B2: enc_lut = 11'h199;
        10'h1B3: enc_lut = 11'h599;
        10'h1B4: enc_lut = 11'h19A;
        10'h1B5: enc_lut = 11'h59A;
        10'h1B6: enc_lut = 11'h59B;
        10'h1B7: enc_lut = 11'h1A4;
        10'h1B8: enc_lut = 11'h19C;
        10'h1B9: enc_lut = 11'h59C;
        10'h1BA: enc_lut = 11'h59D;
        10'h1BB: enc_lut = 11'h1A2;
        10'h1BC: enc_lut = 11'h59E;
        10'h1BD: enc_lut = 11'h1A1;
        10'h1BE: enc_lut = 11'h5B5;
        10'h1BF: enc_lut = 11'h18A;
        10'h1C0: enc_lut = 11'h239;
        10'h1C1: enc_lut = 11'h5C6;
        10'h1C2: enc_lut = 11'h22E;
        10'h1C3: enc_lut = 11'h5D1;
        10'h1C4: enc_lut = 11'h22D;
        10'h1C5: enc_lut = 11'h5D2;
        10'h1C6: enc_lut = 11'h5E3;
        10'h1C7: enc_lut = 11'h223;
        10'h1C8: enc_lut = 11'h22B;
        10'h1C9: enc_lut = 11'h5D4;
        10'h1CA: enc_lut = 11'h5E5;
        10'h1CB: enc_lut = 11'h225;
        10'h1CC: enc_lut = 11'h5E6;
        10'h1CD: enc_lut = 11'h226;
        10'h1CE: enc_lut = 11'h5C7;
        10'h1CF: enc_lut = 11'h238;
        10'h1D0: enc_lut = 11'h227;
        10'h1D1: enc_lut = 11'h5D8;
        10'h1D2: enc_lut = 11'h5E9;
        10'h1D3: enc_lut = 11'h229;
        10'h1D4: enc_lut = 11'h5EA;
        10'h1D5: enc_lut = 11'h22A;
        10'h1D6: enc_lut = 11'h5CB;
        10'h1D7: enc_lut = 11'h04B;
        10'h1D8: enc_lut = 11'h5EC;
        10'h1D9: enc_lut = 11'h22C;
        10'h1DA: enc_lut = 11'h5CD;
        10'h1DB: enc_lut = 11'h04D;
        10'h1DC: enc_lut = 11'h5CE;
        10'h1DD: enc_lut = 11'h04E;
        10'h1DE: enc_lut = 11'h23A;
        10'h1DF: enc_lut = 11'h5C5;
        10'h1E0: enc_lut = 11'h236;
        10'h1E1: enc_lut = 11'h5C9;
        10'h1E2: enc_lut = 11'h7B1;
        10'h1E3: enc_lut = 11'h231;
        10'h1E4: enc_lut = 11'h7B2;
        10'h1E5: enc_lut = 11'h232;
        10'h1E6: enc_lut = 11'h5D3;
        10'h1E7: enc_lut = 11'h213;
        10'h1E8: enc_lut = 11'h7B4;
        10'h1E9: enc_lut = 11'h234;
        10'h1EA: enc_lut = 11'h5D5;
        10'h1EB: enc_lut = 11'h215;
        10'h1EC: enc_lut = 11'h5D6;
        10'h1ED: enc_lut = 11'h216;
        10'h1EE: enc_lut = 11'h217;
        10'h1EF: enc_lut = 11'h5E8;
        10'h1F0: enc_lut = 11'h233;
        10'h1F1: enc_lut = 11'h5CC;
        10'h1F2: enc_lut = 11'h5D9;
        10'h1F3: enc_lut = 11'h219;
        10'h1F4: enc_lut = 11'h5DA;
        10'h1F5: enc_lut = 11'h21A;
        10'h1F6: enc_lut = 11'h21B;
        10'h1F7: enc_lut = 11'h5E4;
        10'h1F8: enc_lut = 11'h5DC;
        10'h1F9: enc_lut = 11'h21C;
        10'h1FA: enc_lut = 11'h21D;
        10'h1FB: enc_lut = 11'h5E2;
        10'h1FC: enc_lut = 11'h21E;
        10'h1FD: enc_lut = 11'h5E1;
        10'h1FE: enc_lut = 11'h235;
        10'h1FF: enc_lut = 11'h5CA;
        10'h200: enc_lut = 11'h0B9;
        10'h201: enc_lut = 11'h746;
        10'h202: enc_lut = 11'h0AE;
        10'h203: enc_lut = 11'h751;
        10'h204: enc_lut = 11'h0AD;
        10'h205: enc_lut = 11'h752;
        10'h206: enc_lut = 11'h763;
        10'h207: enc_lut = 11'h0A3;
        10'h208: enc_lut = 11'h0AB;
        10'h209: enc_lut = 11'h754;
        10'h20A: enc_lut = 11'h765;
        10'h20B: enc_lut = 11'h0A5;
        10'h20C: enc_lut = 11'h766;
        10'h20D: enc_lut = 11'h0A6;
        10'h20E: enc_lut = 11'h747;
        10'h20F: enc_lut = 11'h0B8;
        10'h210: enc_lut = 11'h0A7;
        10'h211: enc_lut = 11'h758;
        10'h212: enc_lut = 11'h769;
        10'h213: enc_lut = 11'h0A9;
        10'h214: enc_lut = 11'h76A;
        10'h215: enc_lut = 11'h0AA;
        10'h216: enc_lut = 11'h74B;
        10'h217: enc_lut = 11'h08B;
        10'h218: enc_lut = 11'h76C;
        10'h219: enc_lut = 11'h0AC;
        10'h21A: enc_lut = 11'h74D;
        10'h21B: enc_lut = 11'h08D;
        10'h21C: enc_lut = 11'h74E;
        10'h21D: enc_lut = 11'h08E;
        10'h21E: enc_lut = 11'h0BA;
        10'h21F: enc_lut = 11'h745;
        10'h220: enc_lut = 11'h0B6;
        10'h221: enc_lut = 11'h749;
        10'h222: enc_lut = 11'h771;
        10'h223: enc_lut = 11'h0B1;
        10'h224: enc_lut = 11'h772;
        10'h225: enc_lut = 11'h0B2;
        10'h226: enc_lut = 11'h753;
        10'h227: enc_lut = 11'h093;
        10'h228: enc_lut = 11'h774;
        10'h229: enc_lut = 11'h0B4;
        10'h22A: enc_lut = 11'h755;
        10'h22B: enc_lut = 11'h095;
        10'h22C: enc_lut = 11'h756;
        10'h22D: enc_lut = 11'h096;
        10'h22E: enc_lut = 11'h097;
        10'h22F: enc_lut = 11'h768;
        10'h230: enc_lut = 11'h0B3;
        10'h231: enc_lut = 11'h74C;
        10'h232: enc_lut = 11'h759;
        10'h233: enc_lut = 11'h099;
        10'h234: enc_lut = 11'h75A;
        10'h235: enc_lut = 11'h09A;
        10'h236: enc_lut = 11'h09B;
        10'h237: enc_lut = 11'h764;
        10'h238: enc_lut = 11'h0BC;
        10'h239: enc_lut = 11'h743;
        10'h23A: enc_lut = 11'h09D;
        10'h23B: enc_lut = 11'h762;
        10'h23C: enc_lut = 11'h09E;
        10'h23D: enc_lut = 11'h761;
        10'h23E: enc_lut = 11'h0B5;
        10'h23F: enc_lut = 11'h74A;
        10'h240: enc_lut = 11'h679;
        10'h241: enc_lut = 11'h186;
        10'h242: enc_lut = 11'h66E;
        10'h243: enc_lut = 11'h191;
        10'h244: enc_lut = 11'h66D;
        10'h245: enc_lut = 11'h192;
        10'h246: enc_lut = 11'h1A3;
        10'h247: enc_lut = 11'h663;
        10'h248: enc_lut = 11'h66B;
        10'h249: enc_lut = 11'h194;
        10'h24A: enc_lut = 11'h1A5;
        10'h24B: enc_lut = 11'h665;
        10'h24C: enc_lut = 11'h1A6;
        10'h24D: enc_lut = 11'h666;
        10'h24E: enc_lut = 11'h187;
        10'h24F: enc_lut = 11'h678;
        10'h250: enc_lut = 11'h667;
        10'h251: enc_lut = 11'h198;
        10'h252: enc_lut = 11'h1A9;
        10'h253: enc_lut = 11'h669;
        10'h254: enc_lut = 11'h1AA;
        10'h255: enc_lut = 11'h66A;
        10'h256: enc_lut = 11'h18B;
        10'h257: enc_lut = 11'h64B;
        10'h258: enc_lut = 11'h1AC;
        10'h259: enc_lut = 11'h66C;
        10'h25A: enc_lut = 11'h18D;
        10'h25B: enc_lut = 11'h64D;
        10'h25C: enc_lut = 11'h18E;
        10'h25D: enc_lut = 11'h64E;
        10'h25E: enc_lut = 11'h67A;
        10'h25F: enc_lut = 11'h185;
        10'h260: enc_lut = 11'h676;
        10'h261: enc_lut = 11'h189;
        10'h262: enc_lut = 11'h1B1;
        10'h263: enc_lut = 11'h671;
        10'h264: enc_lut = 11'h1B2;
        10'h265: enc_lut = 11'h672;
        10'h266: enc_lut = 11'h193;
        10'h267: enc_lut = 11'h653;
        10'h268: enc_lut = 11'h1B4;
        10'h269: enc_lut = 11'h674;
        10'h26A: enc_lut = 11'h195;
        10'h26B: enc_lut = 11'h655;
        10'h26C: enc_lut = 11'h196;
        10'h26D: enc_lut = 11'h656;
        10'h26E: enc_lut = 11'h657;
        10'h26F: enc_lut = 11'h1A8;
        10'h270: enc_lut = 11'h673;
        10'h271: enc_lut = 11'h18C;
        10'h272: enc_lut = 11'h199;
        10'h273: enc_lut = 11'h659;
        10'h274: enc_lut = 11'h19A;
        10'h275: enc_lut = 11'h65A;
        10'h276: enc_lut = 11'h65B;
        10'h277: enc_lut = 11'h1A4;
        10'h278: enc_lut = 11'h67C;
        10'h279: enc_lut = 11'h183;
        10'h27A: enc_lut = 11'h65D;
        10'h27B: enc_lut = 11'h1A2;
        10'h27C: enc_lut = 11'h65E;
        10'h27D: enc_lut = 11'h1A1;
        10'h27E: enc_lut = 11'h675;
        10'h27F: enc_lut = 11'h18A;
        10'h280: enc_lut = 11'h6B9;
        10'h281: enc_lut = 11'h146;
        10'h282: enc_lut = 11'h6AE;
        10'h283: enc_lut = 11'h151;
        10'h284: enc_lut = 11'h6AD;
        10'h285: enc_lut = 11'h152;
        10'h286: enc_lut = 11'h163;
        10'h287: enc_lut = 11'h6A3;
        10'h288: enc_lut = 11'h6AB;
        10'h289: enc_lut = 11'h154;
        10'h28A: enc_lut = 11'h165;
        10'h28B: enc_lut = 11'h6A5;
        10'h28C: enc_lut = 11'h166;
        10'h28D: enc_lut = 11'h6A6;
        10'h28E: enc_lut = 11'h147;
        10'h28F: enc_lut = 11'h6B8;
        10'h290: enc_lut = 11'h6A7;
        10'h291: enc_lut = 11'h158;
        10'h292: enc_lut = 11'h169;
        10'h293: enc_lut = 11'h6A9;
        10'h294: enc_lut = 11'h16A;
        10'h295: enc_lut = 11'h6AA;
        10'h296: enc_lut = 11'h14B;
        10'h297: enc_lut = 11'h68B;
        10'h298: enc_lut = 11'h16C;
        10'h299: enc_lut = 11'h6AC;
        10'h29A: enc_lut = 11'h14D;
        10'h29B: enc_lut = 11'h68D;
        10'h29C: enc_lut = 11'h14E;
        10'h29D: enc_lut = 11'h68E;
        10'h29E: enc_lut = 11'h6BA;
        10'h29F: enc_lut = 11'h145;
        10'h2A0: enc_lut = 11'h6B6;
        10'h2A1: enc_lut = 11'h149;
        10'h2A2: enc_lut = 11'h171;
        10'h2A3: enc_lut = 11'h6B1;
        10'h2A4: enc_lut = 11'h172;
        10'h2A5: enc_lut = 11'h6B2;
        10'h2A6: enc_lut = 11'h153;
        10'h2A7: enc_lut = 11'h693;
        10'h2A8: enc_lut = 11'h174;
        10'h2A9: enc_lut = 11'h6B4;
        10'h2AA: enc_lut = 11'h155;
        10'h2AB: enc_lut = 11'h695;
        10'h2AC: enc_lut = 11'h156;
        10'h2AD: enc_lut = 11'h696;
        10'h2AE: enc_lut = 11'h697;
        10'h2AF: enc_lut = 11'h168;
        10'h2B0: enc_lut = 11'h6B3;
        10'h2B1: enc_lut = 11'h14C;
        10'h2B2: enc_lut = 11'h159;
        10'h2B3: enc_lut = 11'h699;
        10'h2B4: enc_lut = 11'h15A;
        10'h2B5: enc_lut = 11'h69A;
        10'h2B6: enc_lut = 11'h69B;
        10'h2B7: enc_lut = 11'h164;
        10'h2B8: enc_lut = 11'h6BC;
        10'h2B9: enc_lut = 11'h143;
        10'h2BA: enc_lut = 11'h69D;
        10'h2BB: enc_lut = 11'h162;
        10'h2BC: enc_lut = 11'h69E;
        10'h2BD: enc_lut = 11'h161;
        10'h2BE: enc_lut = 11'h6B5;
        10'h2BF: enc_lut = 11'h14A;
        10'h2C0: enc_lut = 11'h739;
        10'h2C1: enc_lut = 11'h0C6;
        10'h2C2: enc_lut = 11'h72E;
        10'h2C3: enc_lut = 11'h0D1;
        10'h2C4: enc_lut = 11'h72D;
        10'h2C5: enc_lut = 11'h0D2;
        10'h2C6: enc_lut = 11'h0E3;
        10'h2C7: enc_lut = 11'h723;
        10'h2C8: enc_lut = 11'h72B;
        10'h2C9: enc_lut = 11'h0D4;
        10'h2CA: enc_lut = 11'h0E5;
        10'h2CB: enc_lut = 11'h725;
        10'h2CC: enc_lut = 11'h0E6;
        10'h2CD: enc_lut = 11'h726;
        10'h2CE: enc_lut = 11'h0C7;
        10'h2CF: enc_lut = 11'h738;
        10'h2D0: enc_lut = 11'h727;
        10'h2D1: enc_lut = 11'h0D8;
        10'h2D2: enc_lut = 11'h0E9;
        10'h2D3: enc_lut = 11'h729;
        10'h2D4: enc_lut = 11'h0EA;
        10'h2D5: enc_lut = 11'h72A;
        10'h2D6: enc_lut = 11'h0CB;
        10'h2D7: enc_lut = 11'h70B;
        10'h2D8: enc_lut = 11'h0EC;
        10'h2D9: enc_lut = 11'h72C;
        10'h2DA: enc_lut = 11'h0CD;
        10'h2DB: enc_lut = 11'h70D;
        10'h2DC: enc_lut = 11'h0CE;
        10'h2DD: enc_lut = 11'h70E;
        10'h2DE: enc_lut = 11'h73A;
        10'h2DF: enc_lut = 11'h0C5;
        10'h2E0: enc_lut = 11'h736;
        10'h2E1: enc_lut = 11'h0C9;
        10'h2E2: enc_lut = 11'h0F1;
        10'h2E3: enc_lut = 11'h731;
        10'h2E4: enc_lut = 11'h0F2;
        10'h2E5: enc_lut = 11'h732;
        10'h2E6: enc_lut = 11'h0D3;
        10'h2E7: enc_lut = 11'h713;
        10'h2E8: enc_lut = 11'h0F4;
        10'h2E9: enc_lut = 11'h734;
        10'h2EA: enc_lut = 11'h0D5;
        10'h2EB: enc_lut = 11'h715;
        10'h2EC: enc_lut = 11'h0D6;
        10'h2ED: enc_lut = 11'h716;
        10'h2EE: enc_lut = 11'h717;
        10'h2EF: enc_lut = 11'h0E8;
        10'h2F0: enc_lut = 11'h733;
        10'h2F1: enc_lut = 11'h0CC;
        10'h2F2: enc_lut = 11'h0D9;
        10'h2F3: enc_lut = 11'h719;
        10'h2F4: enc_lut = 11'h0DA;
        10'h2F5: enc_lut = 11'h71A;
        10'h2F6: enc_lut = 11'h71B;
        10'h2F7: enc_lut = 11'h0E4;
        10'h2F8: enc_lut = 11'h73C;
        10'h2F9: enc_lut = 11'h0C3;
        10'h2FA: enc_lut = 11'h71D;
        10'h2FB: enc_lut = 11'h0E2;
        10'h2FC: enc_lut = 11'h71E;
        10'h2FD: enc_lut = 11'h0E1;
        10'h2FE: enc_lut = 11'h735;
        10'h2FF: enc_lut = 11'h0CA;
        10'h300: enc_lut = 11'h139;
        10'h301: enc_lut = 11'h6C6;
        10'h302: enc_lut = 11'h12E;
        10'h303: enc_lut = 11'h6D1;
        10'h304: enc_lut = 11'h12D;
        10'h305: enc_lut = 11'h6D2;
        10'h306: enc_lut = 11'h6E3;
        10'h307: enc_lut = 11'h123;
        10'h308: enc_lut = 11'h12B;
        10'h309: enc_lut = 11'h6D4;
        10'h30A: enc_lut = 11'h6E5;
        10'h30B: enc_lut = 11'h125;
        10'h30C: enc_lut = 11'h6E6;
        10'h30D: enc_lut = 11'h126;
        10'h30E: enc_lut = 11'h6C7;
        10'h30F: enc_lut = 11'h138;
        10'h310: enc_lut = 11'h127;
        10'h311: enc_lut = 11'h6D8;
        10'h312: enc_lut = 11'h6E9;
        10'h313: enc_lut = 11'h129;
        10'h314: enc_lut = 11'h6EA;
        10'h315: enc_lut = 11'h12A;
        10'h316: enc_lut = 11'h6CB;
        10'h317: enc_lut = 11'h10B;
        10'h318: enc_lut = 11'h6EC;
        10'h319: enc_lut = 11'h12C;
        10'h31A: enc_lut = 11'h6CD;
        10'h31B: enc_lut = 11'h10D;
        10'h31C: enc_lut = 11'h6CE;
        10'h31D: enc_lut = 11'h10E;
        10'h31E: enc_lut = 11'h13A;
        10'h31F: enc_lut = 11'h6C5;
        10'h320: enc_lut = 11'h136;
        10'h321: enc_lut = 11'h6C9;
        10'h322: enc_lut = 11'h6F1;
        10'h323: enc_lut = 11'h131;
        10'h324: enc_lut = 11'h6F2;
        10'h325: enc_lut = 11'h132;
        10'h326: enc_lut = 11'h6D3;
        10'h327: enc_lut = 11'h113;
        10'h328: enc_lut = 11'h6F4;
        10'h329: enc_lut = 11'h134;
        10'h32A: enc_lut = 11'h6D5;
        10'h32B: enc_lut = 11'h115;
        10'h32C: enc_lut = 11'h6D6;
        10'h32D: enc_lut = 11'h116;
        10'h32E: enc_lut = 11'h117;
        10'h32F: enc_lut = 11'h6E8;
        10'h330: enc_lut = 11'h133;
        10'h331: enc_lut = 11'h6CC;
        10'h332: enc_lut = 11'h6D9;
        10'h333: enc_lut = 11'h119;
        10'h334: enc_lut = 11'h6DA;
        10'h335: enc_lut = 11'h11A;
        10'h336: enc_lut = 11'h11B;
        10'h337: enc_lut = 11'h6E4;
        10'h338: enc_lut = 11'h13C;
        10'h339: enc_lut = 11'h6C3;
        10'h33A: enc_lut = 11'h11D;
        10'h33B: enc_lut = 11'h6E2;
        10'h33C: enc_lut = 11'h11E;
        10'h33D: enc_lut = 11'h6E1;
        10'h33E: enc_lut = 11'h135;
        10'h33F: enc_lut = 11'h6CA;
        10'h340: enc_lut = 11'h579;
        10'h341: enc_lut = 11'h286;
        10'h342: enc_lut = 11'h56E;
        10'h343: enc_lut = 11'h291;
        10'h344: enc_lut = 11'h56D;
        10'h345: enc_lut = 11'h292;
        10'h346: enc_lut = 11'h2A3;
        10'h347: enc_lut = 11'h563;
        10'h348: enc_lut = 11'h56B;
        10'h349: enc_lut = 11'h294;
        10'h34A: enc_lut = 11'h2A5;
        10'h34B: enc_lut = 11'h565;
        10'h34C: enc_lut = 11'h2A6;
        10'h34D: enc_lut = 11'h566;
        10'h34E: enc_lut = 11'h287;
        10'h34F: enc_lut = 11'h578;
        10'h350: enc_lut = 11'h567;
        10'h351: enc_lut = 11'h298;
        10'h352: enc_lut = 11'h2A9;
        10'h353: enc_lut = 11'h569;
        10'h354: enc_lut = 11'h2AA;
        10'h355: enc_lut = 11'h56A;
        10'h356: enc_lut = 11'h28B;
        10'h357: enc_lut = 11'h54B;
        10'h358: enc_lut = 11'h2AC;
        10'h359: enc_lut = 11'h56C;
        10'h35A: enc_lut = 11'h28D;
        10'h35B: enc_lut = 11'h54D;
        10'h35C: enc_lut = 11'h28E;
        10'h35D: enc_lut = 11'h54E;
        10'h35E: enc_lut = 11'h57A;
        10'h35F: enc_lut = 11'h285;
        10'h360: enc_lut = 11'h576;
        10'h361: enc_lut = 11'h289;
        10'h362: enc_lut = 11'h2B1;
        10'h363: enc_lut = 11'h571;
        10'h364: enc_lut = 11'h2B2;
        10'h365: enc_lut = 11'h572;
        10'h366: enc_lut = 11'h293;
        10'h367: enc_lut = 11'h553;
        10'h368: enc_lut = 11'h2B4;
        10'h369: enc_lut = 11'h574;
        10'h36A: enc_lut = 11'h295;
        10'h36B: enc_lut = 11'h555;
        10'h36C: enc_lut = 11'h296;
        10'h36D: enc_lut = 11'h556;
        10'h36E: enc_lut = 11'h557;
        10'h36F: enc_lut = 11'h2A8;
        10'h370: enc_lut = 11'h573;
        10'h371: enc_lut = 11'h28C;
        10'h372: enc_lut = 11'h299;
        10'h373: enc_lut = 11'h559;
        10'h374: enc_lut = 11'h29A;
        10'h375: enc_lut = 11'h55A;
        10'h376: enc_lut = 11'h55B;
        10'h377: enc_lut = 11'h2A4;
        10'h378: enc_lut = 11'h57C;
        10'h379: enc_lut = 11'h283;
        10'h37A: enc_lut = 11'h55D;
        10'h37B: enc_lut = 11'h2A2;
        10'h37C: enc_lut = 11'h55E;
        10'h37D: enc_lut = 11'h2A1;
        10'h37E: enc_lut = 11'h575;
        10'h37F: enc_lut = 11'h28A;
        10'h380: enc_lut = 11'h5B9;
        10'h381: enc_lut = 11'h246;
        10'h382: enc_lut = 11'h5AE;
        10'h383: enc_lut = 11'h251;
        10'h384: enc_lut = 11'h5AD;
        10'h385: enc_lut = 11'h252;
        10'h386: enc_lut = 11'h263;
        10'h387: enc_lut = 11'h5A3;
        10'h388: enc_lut = 11'h5AB;
        10'h389: enc_lut = 11'h254;
        10'h38A: enc_lut = 11'h265;
        10'h38B: enc_lut = 11'h5A5;
        10'h38C: enc_lut = 11'h266;
        10'h38D: enc_lut = 11'h5A6;
        10'h38E: enc_lut = 11'h247;
        10'h38F: enc_lut = 11'h5B8;
        10'h390: enc_lut = 11'h5A7;
        10'h391: enc_lut = 11'h258;
        10'h392: enc_lut = 11'h269;
        10'h393: enc_lut = 11'h5A9;
        10'h394: enc_lut = 11'h26A;
        10'h395: enc_lut = 11'h5AA;
        10'h396: enc_lut = 11'h24B;
        10'h397: enc_lut = 11'h58B;
        10'h398: enc_lut = 11'h26C;
        10'h399: enc_lut = 11'h5AC;
        10'h39A: enc_lut = 11'h24D;
        10'h39B: enc_lut = 11'h58D;
        10'h39C: enc_lut = 11'h24E;
        10'h39D: enc_lut = 11'h58E;
        10'h39E: enc_lut = 11'h5BA;
        10'h39F: enc_lut = 11'h245;
        10'h3A0: enc_lut = 11'h5B6;
        10'h3A1: enc_lut = 11'h249;
        10'h3A2: enc_lut = 11'h271;
        10'h3A3: enc_lut = 11'h5B1;
        10'h3A4: enc_lut = 11'h272;
        10'h3A5: enc_lut = 11'h5B2;
        10'h3A6: enc_lut = 11'h253;
        10'h3A7: enc_lut = 11'h593;
        10'h3A8: enc_lut = 11'h274;
        10'h3A9: enc_lut = 11'h5B4;
        10'h3AA: enc_lut = 11'h255;
        10'h3AB: enc_lut = 11'h595;
        10'h3AC: enc_lut = 11'h256;
        10'h3AD: enc_lut = 11'h596;
        10'h3AE: enc_lut = 11'h597;
        10'h3AF: enc_lut = 11'h268;
        10'h3B0: enc_lut = 11'h5B3;
        10'h3B1: enc_lut = 11'h24C;
        10'h3B2: enc_lut = 11'h259;
        10'h3B3: enc_lut = 11'h599;
        10'h3B4: enc_lut = 11'h25A;
        10'h3B5: enc_lut = 11'h59A;
        10'h3B6: enc_lut = 11'h59B;
        10'h3B7: enc_lut = 11'h264;
        10'h3B8: enc_lut = 11'h5BC;
        10'h3B9: enc_lut = 11'h243;
        10'h3BA: enc_lut = 11'h59D;
        10'h3BB: enc_lut = 11'h262;
        10'h3BC: enc_lut = 11'h59E;
        10'h3BD: enc_lut = 11'h261;
        10'h3BE: enc_lut = 11'h5B5;
        10'h3BF: enc_lut = 11'h24A;
        10'h3C0: enc_lut = 11'h079;
        10'h3C1: enc_lut = 11'h786;
        10'h3C2: enc_lut = 11'h06E;
        10'h3C3: enc_lut = 11'h791;
        10'h3C4: enc_lut = 11'h06D;
        10'h3C5: enc_lut = 11'h792;
        10'h3C6: enc_lut = 11'h7A3;
        10'h3C7: enc_lut = 11'h063;
        10'h3C8: enc_lut = 11'h06B;
        10'h3C9: enc_lut = 11'h794;
        10'h3CA: enc_lut = 11'h7A5;
        10'h3CB: enc_lut = 11'h065;
        10'h3CC: enc_lut = 11'h7A6;
        10'h3CD: enc_lut = 11'h066;
        10'h3CE: enc_lut = 11'h787;
        10'h3CF: enc_lut = 11'h078;
        10'h3D0: enc_lut = 11'h067;
        10'h3D1: enc_lut = 11'h798;
        10'h3D2: enc_lut = 11'h7A9;
        10'h3D3: enc_lut = 11'h069;
        10'h3D4: enc_lut = 11'h7AA;
        10'h3D5: enc_lut = 11'h06A;
        10'h3D6: enc_lut = 11'h78B;
        10'h3D7: enc_lut = 11'h04B;
        10'h3D8: enc_lut = 11'h7AC;
        10'h3D9: enc_lut = 11'h06C;
        10'h3DA: enc_lut = 11'h78D;
        10'h3DB: enc_lut = 11'h04D;
        10'h3DC: enc_lut = 11'h78E;
        10'h3DD: enc_lut = 11'h04E;
        10'h3DE: enc_lut = 11'h07A;
        10'h3DF: enc_lut = 11'h785;
        10'h3E0: enc_lut = 11'h076;
        10'h3E1: enc_lut = 11'h789;
        10'h3E2: enc_lut = 11'h7B1;
        10'h3E3: enc_lut = 11'h071;
        10'h3E4: enc_lut = 11'h7B2;
        10'h3E5: enc_lut = 11'h072;
        10'h3E6: enc_lut = 11'h793;
        10'h3E7: enc_lut = 11'h053;
        10'h3E8: enc_lut = 11'h7B4;
        10'h3E9: enc_lut = 11'h074;
        10'h3EA: enc_lut = 11'h795;
        10'h3EB: enc_lut = 11'h055;
        10'h3EC: enc_lut = 11'h796;
        10'h3ED: enc_lut = 11'h056;
        10'h3EE: enc_lut = 11'h057;
        10'h3EF: enc_lut = 11'h7A8;
        10'h3F0: enc_lut = 11'h073;
        10'h3F1: enc_lut = 11'h78C;
        10'h3F2: enc_lut = 11'h799;
        10'h3F3: enc_lut = 11'h059;
        10'h3F4: enc_lut = 11'h79A;
        10'h3F5: enc_lut = 11'h05A;
        10'h3F6: enc_lut = 11'h05B;
        10'h3F7: enc_lut = 11'h7A4;
        10'h3F8: enc_lut = 11'h07C;
        10'h3F9: enc_lut = 11'h783;
        10'h3FA: enc_lut = 11'h05D;
        10'h3FB: enc_lut = 11'h7A2;
        10'h3FC: enc_lut = 11'h05E;
        10'h3FD: enc_lut = 11'h7A1;
        10'h3FE: enc_lut = 11'h075;
        10'h3FF: enc_lut = 11'h78A;
        default: enc_lut = 11'h000;
      endcase
    end
  endfunction

  // Return {d[7:0], k, valid_rd0, valid_rd1, rd_out_rd0, rd_out_rd1}.
  function automatic logic [12:0] dec_lut(input logic [9:0] code);
    begin
      case (code)
        10'h000: dec_lut = 13'h1390;
        10'h001: dec_lut = 13'h1390;
        10'h002: dec_lut = 13'h1390;
        10'h003: dec_lut = 13'h1390;
        10'h004: dec_lut = 13'h1390;
        10'h005: dec_lut = 13'h1390;
        10'h006: dec_lut = 13'h1390;
        10'h007: dec_lut = 13'h1390;
        10'h008: dec_lut = 13'h1390;
        10'h009: dec_lut = 13'h1390;
        10'h00A: dec_lut = 13'h1390;
        10'h00B: dec_lut = 13'h1390;
        10'h00C: dec_lut = 13'h1390;
        10'h00D: dec_lut = 13'h1390;
        10'h00E: dec_lut = 13'h1390;
        10'h00F: dec_lut = 13'h1390;
        10'h010: dec_lut = 13'h1390;
        10'h011: dec_lut = 13'h1390;
        10'h012: dec_lut = 13'h1390;
        10'h013: dec_lut = 13'h1390;
        10'h014: dec_lut = 13'h1390;
        10'h015: dec_lut = 13'h1390;
        10'h016: dec_lut = 13'h1390;
        10'h017: dec_lut = 13'h1390;
        10'h018: dec_lut = 13'h1390;
        10'h019: dec_lut = 13'h1390;
        10'h01A: dec_lut = 13'h1390;
        10'h01B: dec_lut = 13'h1390;
        10'h01C: dec_lut = 13'h1390;
        10'h01D: dec_lut = 13'h1390;
        10'h01E: dec_lut = 13'h1390;
        10'h01F: dec_lut = 13'h1390;
        10'h020: dec_lut = 13'h1390;
        10'h021: dec_lut = 13'h1390;
        10'h022: dec_lut = 13'h1390;
        10'h023: dec_lut = 13'h1390;
        10'h024: dec_lut = 13'h1390;
        10'h025: dec_lut = 13'h1390;
        10'h026: dec_lut = 13'h1390;
        10'h027: dec_lut = 13'h1390;
        10'h028: dec_lut = 13'h1390;
        10'h029: dec_lut = 13'h1390;
        10'h02A: dec_lut = 13'h1390;
        10'h02B: dec_lut = 13'h1390;
        10'h02C: dec_lut = 13'h1390;
        10'h02D: dec_lut = 13'h1390;
        10'h02E: dec_lut = 13'h1390;
        10'h02F: dec_lut = 13'h1390;
        10'h030: dec_lut = 13'h1390;
        10'h031: dec_lut = 13'h1390;
        10'h032: dec_lut = 13'h1390;
        10'h033: dec_lut = 13'h1390;
        10'h034: dec_lut = 13'h1390;
        10'h035: dec_lut = 13'h1390;
        10'h036: dec_lut = 13'h1390;
        10'h037: dec_lut = 13'h1390;
        10'h038: dec_lut = 13'h1390;
        10'h039: dec_lut = 13'h1390;
        10'h03A: dec_lut = 13'h1390;
        10'h03B: dec_lut = 13'h1390;
        10'h03C: dec_lut = 13'h1390;
        10'h03D: dec_lut = 13'h1390;
        10'h03E: dec_lut = 13'h1390;
        10'h03F: dec_lut = 13'h1390;
        10'h040: dec_lut = 13'h1390;
        10'h041: dec_lut = 13'h1390;
        10'h042: dec_lut = 13'h1390;
        10'h043: dec_lut = 13'h1390;
        10'h044: dec_lut = 13'h1390;
        10'h045: dec_lut = 13'h1390;
        10'h046: dec_lut = 13'h1390;
        10'h047: dec_lut = 13'h1390;
        10'h048: dec_lut = 13'h1390;
        10'h049: dec_lut = 13'h1390;
        10'h04A: dec_lut = 13'h1390;
        10'h04B: dec_lut = 13'h1D64;
        10'h04C: dec_lut = 13'h1390;
        10'h04D: dec_lut = 13'h1DA4;
        10'h04E: dec_lut = 13'h1DC4;
        10'h04F: dec_lut = 13'h1390;
        10'h050: dec_lut = 13'h1390;
        10'h051: dec_lut = 13'h1390;
        10'h052: dec_lut = 13'h1390;
        10'h053: dec_lut = 13'h1390;
        10'h054: dec_lut = 13'h1390;
        10'h055: dec_lut = 13'h1390;
        10'h056: dec_lut = 13'h1390;
        10'h057: dec_lut = 13'h1EF8;
        10'h058: dec_lut = 13'h1390;
        10'h059: dec_lut = 13'h1390;
        10'h05A: dec_lut = 13'h1390;
        10'h05B: dec_lut = 13'h1F78;
        10'h05C: dec_lut = 13'h1390;
        10'h05D: dec_lut = 13'h1FB8;
        10'h05E: dec_lut = 13'h1FD8;
        10'h05F: dec_lut = 13'h1390;
        10'h060: dec_lut = 13'h1390;
        10'h061: dec_lut = 13'h1390;
        10'h062: dec_lut = 13'h1390;
        10'h063: dec_lut = 13'h1390;
        10'h064: dec_lut = 13'h1390;
        10'h065: dec_lut = 13'h1390;
        10'h066: dec_lut = 13'h1390;
        10'h067: dec_lut = 13'h1390;
        10'h068: dec_lut = 13'h1390;
        10'h069: dec_lut = 13'h1390;
        10'h06A: dec_lut = 13'h1390;
        10'h06B: dec_lut = 13'h1390;
        10'h06C: dec_lut = 13'h1390;
        10'h06D: dec_lut = 13'h1390;
        10'h06E: dec_lut = 13'h1390;
        10'h06F: dec_lut = 13'h1390;
        10'h070: dec_lut = 13'h1390;
        10'h071: dec_lut = 13'h1390;
        10'h072: dec_lut = 13'h1390;
        10'h073: dec_lut = 13'h1390;
        10'h074: dec_lut = 13'h1390;
        10'h075: dec_lut = 13'h1390;
        10'h076: dec_lut = 13'h1390;
        10'h077: dec_lut = 13'h1390;
        10'h078: dec_lut = 13'h1390;
        10'h079: dec_lut = 13'h1390;
        10'h07A: dec_lut = 13'h1390;
        10'h07B: dec_lut = 13'h1390;
        10'h07C: dec_lut = 13'h1F98;
        10'h07D: dec_lut = 13'h1390;
        10'h07E: dec_lut = 13'h1390;
        10'h07F: dec_lut = 13'h1390;
        10'h080: dec_lut = 13'h1390;
        10'h081: dec_lut = 13'h1390;
        10'h082: dec_lut = 13'h1390;
        10'h083: dec_lut = 13'h1390;
        10'h084: dec_lut = 13'h1390;
        10'h085: dec_lut = 13'h1390;
        10'h086: dec_lut = 13'h1390;
        10'h087: dec_lut = 13'h1390;
        10'h088: dec_lut = 13'h1390;
        10'h089: dec_lut = 13'h1390;
        10'h08A: dec_lut = 13'h1390;
        10'h08B: dec_lut = 13'h0164;
        10'h08C: dec_lut = 13'h1390;
        10'h08D: dec_lut = 13'h01A4;
        10'h08E: dec_lut = 13'h01C4;
        10'h08F: dec_lut = 13'h1390;
        10'h090: dec_lut = 13'h1390;
        10'h091: dec_lut = 13'h1390;
        10'h092: dec_lut = 13'h1390;
        10'h093: dec_lut = 13'h0264;
        10'h094: dec_lut = 13'h1390;
        10'h095: dec_lut = 13'h02A4;
        10'h096: dec_lut = 13'h02C4;
        10'h097: dec_lut = 13'h02E8;
        10'h098: dec_lut = 13'h1390;
        10'h099: dec_lut = 13'h0324;
        10'h09A: dec_lut = 13'h0344;
        10'h09B: dec_lut = 13'h0368;
        10'h09C: dec_lut = 13'h0384;
        10'h09D: dec_lut = 13'h03A8;
        10'h09E: dec_lut = 13'h03C8;
        10'h09F: dec_lut = 13'h1390;
        10'h0A0: dec_lut = 13'h1390;
        10'h0A1: dec_lut = 13'h1390;
        10'h0A2: dec_lut = 13'h1390;
        10'h0A3: dec_lut = 13'h0064;
        10'h0A4: dec_lut = 13'h1390;
        10'h0A5: dec_lut = 13'h00A4;
        10'h0A6: dec_lut = 13'h00C4;
        10'h0A7: dec_lut = 13'h0108;
        10'h0A8: dec_lut = 13'h1390;
        10'h0A9: dec_lut = 13'h0124;
        10'h0AA: dec_lut = 13'h0144;
        10'h0AB: dec_lut = 13'h0088;
        10'h0AC: dec_lut = 13'h0184;
        10'h0AD: dec_lut = 13'h0048;
        10'h0AE: dec_lut = 13'h0028;
        10'h0AF: dec_lut = 13'h1390;
        10'h0B0: dec_lut = 13'h1390;
        10'h0B1: dec_lut = 13'h0224;
        10'h0B2: dec_lut = 13'h0244;
        10'h0B3: dec_lut = 13'h0308;
        10'h0B4: dec_lut = 13'h0284;
        10'h0B5: dec_lut = 13'h03E8;
        10'h0B6: dec_lut = 13'h0208;
        10'h0B7: dec_lut = 13'h1390;
        10'h0B8: dec_lut = 13'h00E4;
        10'h0B9: dec_lut = 13'h0008;
        10'h0BA: dec_lut = 13'h01E8;
        10'h0BB: dec_lut = 13'h1390;
        10'h0BC: dec_lut = 13'h0398;
        10'h0BD: dec_lut = 13'h1390;
        10'h0BE: dec_lut = 13'h1390;
        10'h0BF: dec_lut = 13'h1390;
        10'h0C0: dec_lut = 13'h1390;
        10'h0C1: dec_lut = 13'h1390;
        10'h0C2: dec_lut = 13'h1390;
        10'h0C3: dec_lut = 13'h0F94;
        10'h0C4: dec_lut = 13'h1390;
        10'h0C5: dec_lut = 13'h0DE4;
        10'h0C6: dec_lut = 13'h0C04;
        10'h0C7: dec_lut = 13'h0CE8;
        10'h0C8: dec_lut = 13'h1390;
        10'h0C9: dec_lut = 13'h0E04;
        10'h0CA: dec_lut = 13'h0FE4;
        10'h0CB: dec_lut = 13'h0D68;
        10'h0CC: dec_lut = 13'h0F04;
        10'h0CD: dec_lut = 13'h0DA8;
        10'h0CE: dec_lut = 13'h0DC8;
        10'h0CF: dec_lut = 13'h1390;
        10'h0D0: dec_lut = 13'h1390;
        10'h0D1: dec_lut = 13'h0C24;
        10'h0D2: dec_lut = 13'h0C44;
        10'h0D3: dec_lut = 13'h0E68;
        10'h0D4: dec_lut = 13'h0C84;
        10'h0D5: dec_lut = 13'h0EA8;
        10'h0D6: dec_lut = 13'h0EC8;
        10'h0D7: dec_lut = 13'h1390;
        10'h0D8: dec_lut = 13'h0D04;
        10'h0D9: dec_lut = 13'h0F28;
        10'h0DA: dec_lut = 13'h0F48;
        10'h0DB: dec_lut = 13'h1390;
        10'h0DC: dec_lut = 13'h0F88;
        10'h0DD: dec_lut = 13'h1390;
        10'h0DE: dec_lut = 13'h1390;
        10'h0DF: dec_lut = 13'h1390;
        10'h0E0: dec_lut = 13'h1390;
        10'h0E1: dec_lut = 13'h0FC4;
        10'h0E2: dec_lut = 13'h0FA4;
        10'h0E3: dec_lut = 13'h0C68;
        10'h0E4: dec_lut = 13'h0F64;
        10'h0E5: dec_lut = 13'h0CA8;
        10'h0E6: dec_lut = 13'h0CC8;
        10'h0E7: dec_lut = 13'h1390;
        10'h0E8: dec_lut = 13'h0EE4;
        10'h0E9: dec_lut = 13'h0D28;
        10'h0EA: dec_lut = 13'h0D48;
        10'h0EB: dec_lut = 13'h1390;
        10'h0EC: dec_lut = 13'h0D88;
        10'h0ED: dec_lut = 13'h1390;
        10'h0EE: dec_lut = 13'h1390;
        10'h0EF: dec_lut = 13'h1390;
        10'h0F0: dec_lut = 13'h1390;
        10'h0F1: dec_lut = 13'h0E28;
        10'h0F2: dec_lut = 13'h0E48;
        10'h0F3: dec_lut = 13'h1390;
        10'h0F4: dec_lut = 13'h0E88;
        10'h0F5: dec_lut = 13'h1390;
        10'h0F6: dec_lut = 13'h1390;
        10'h0F7: dec_lut = 13'h1390;
        10'h0F8: dec_lut = 13'h1390;
        10'h0F9: dec_lut = 13'h1390;
        10'h0FA: dec_lut = 13'h1390;
        10'h0FB: dec_lut = 13'h1390;
        10'h0FC: dec_lut = 13'h1390;
        10'h0FD: dec_lut = 13'h1390;
        10'h0FE: dec_lut = 13'h1390;
        10'h0FF: dec_lut = 13'h1390;
        10'h100: dec_lut = 13'h1390;
        10'h101: dec_lut = 13'h1390;
        10'h102: dec_lut = 13'h1390;
        10'h103: dec_lut = 13'h1390;
        10'h104: dec_lut = 13'h1390;
        10'h105: dec_lut = 13'h1390;
        10'h106: dec_lut = 13'h1390;
        10'h107: dec_lut = 13'h1390;
        10'h108: dec_lut = 13'h1390;
        10'h109: dec_lut = 13'h1390;
        10'h10A: dec_lut = 13'h1390;
        10'h10B: dec_lut = 13'h1164;
        10'h10C: dec_lut = 13'h1390;
        10'h10D: dec_lut = 13'h11A4;
        10'h10E: dec_lut = 13'h11C4;
        10'h10F: dec_lut = 13'h1390;
        10'h110: dec_lut = 13'h1390;
        10'h111: dec_lut = 13'h1390;
        10'h112: dec_lut = 13'h1390;
        10'h113: dec_lut = 13'h1264;
        10'h114: dec_lut = 13'h1390;
        10'h115: dec_lut = 13'h12A4;
        10'h116: dec_lut = 13'h12C4;
        10'h117: dec_lut = 13'h12E8;
        10'h118: dec_lut = 13'h1390;
        10'h119: dec_lut = 13'h1324;
        10'h11A: dec_lut = 13'h1344;
        10'h11B: dec_lut = 13'h1368;
        10'h11C: dec_lut = 13'h1384;
        10'h11D: dec_lut = 13'h13A8;
        10'h11E: dec_lut = 13'h13C8;
        10'h11F: dec_lut = 13'h1390;
        10'h120: dec_lut = 13'h1390;
        10'h121: dec_lut = 13'h1390;
        10'h122: dec_lut = 13'h1390;
        10'h123: dec_lut = 13'h1064;
        10'h124: dec_lut = 13'h1390;
        10'h125: dec_lut = 13'h10A4;
        10'h126: dec_lut = 13'h10C4;
        10'h127: dec_lut = 13'h1108;
        10'h128: dec_lut = 13'h1390;
        10'h129: dec_lut = 13'h1124;
        10'h12A: dec_lut = 13'h1144;
        10'h12B: dec_lut = 13'h1088;
        10'h12C: dec_lut = 13'h1184;
        10'h12D: dec_lut = 13'h1048;
        10'h12E: dec_lut = 13'h1028;
        10'h12F: dec_lut = 13'h1390;
        10'h130: dec_lut = 13'h1390;
        10'h131: dec_lut = 13'h1224;
        10'h132: dec_lut = 13'h1244;
        10'h133: dec_lut = 13'h1308;
        10'h134: dec_lut = 13'h1284;
        10'h135: dec_lut = 13'h13E8;
        10'h136: dec_lut = 13'h1208;
        10'h137: dec_lut = 13'h1390;
        10'h138: dec_lut = 13'h10E4;
        10'h139: dec_lut = 13'h1008;
        10'h13A: dec_lut = 13'h11E8;
        10'h13B: dec_lut = 13'h1390;
        10'h13C: dec_lut = 13'h1398;
        10'h13D: dec_lut = 13'h1390;
        10'h13E: dec_lut = 13'h1390;
        10'h13F: dec_lut = 13'h1390;
        10'h140: dec_lut = 13'h1390;
        10'h141: dec_lut = 13'h1390;
        10'h142: dec_lut = 13'h1390;
        10'h143: dec_lut = 13'h0B94;
        10'h144: dec_lut = 13'h1390;
        10'h145: dec_lut = 13'h15E4;
        10'h146: dec_lut = 13'h1404;
        10'h147: dec_lut = 13'h14E8;
        10'h148: dec_lut = 13'h1390;
        10'h149: dec_lut = 13'h1604;
        10'h14A: dec_lut = 13'h17E4;
        10'h14B: dec_lut = 13'h156D;
        10'h14C: dec_lut = 13'h1704;
        10'h14D: dec_lut = 13'h15AD;
        10'h14E: dec_lut = 13'h15CD;
        10'h14F: dec_lut = 13'h1390;
        10'h150: dec_lut = 13'h1390;
        10'h151: dec_lut = 13'h1424;
        10'h152: dec_lut = 13'h1444;
        10'h153: dec_lut = 13'h166D;
        10'h154: dec_lut = 13'h1484;
        10'h155: dec_lut = 13'h16AD;
        10'h156: dec_lut = 13'h16CD;
        10'h157: dec_lut = 13'h16EA;
        10'h158: dec_lut = 13'h1504;
        10'h159: dec_lut = 13'h172D;
        10'h15A: dec_lut = 13'h174D;
        10'h15B: dec_lut = 13'h176A;
        10'h15C: dec_lut = 13'h178D;
        10'h15D: dec_lut = 13'h17AA;
        10'h15E: dec_lut = 13'h17CA;
        10'h15F: dec_lut = 13'h1390;
        10'h160: dec_lut = 13'h1390;
        10'h161: dec_lut = 13'h17C4;
        10'h162: dec_lut = 13'h17A4;
        10'h163: dec_lut = 13'h146D;
        10'h164: dec_lut = 13'h1764;
        10'h165: dec_lut = 13'h14AD;
        10'h166: dec_lut = 13'h14CD;
        10'h167: dec_lut = 13'h150A;
        10'h168: dec_lut = 13'h16E4;
        10'h169: dec_lut = 13'h152D;
        10'h16A: dec_lut = 13'h154D;
        10'h16B: dec_lut = 13'h148A;
        10'h16C: dec_lut = 13'h158D;
        10'h16D: dec_lut = 13'h144A;
        10'h16E: dec_lut = 13'h142A;
        10'h16F: dec_lut = 13'h1390;
        10'h170: dec_lut = 13'h1390;
        10'h171: dec_lut = 13'h162D;
        10'h172: dec_lut = 13'h164D;
        10'h173: dec_lut = 13'h170A;
        10'h174: dec_lut = 13'h168D;
        10'h175: dec_lut = 13'h17EA;
        10'h176: dec_lut = 13'h160A;
        10'h177: dec_lut = 13'h1390;
        10'h178: dec_lut = 13'h14E5;
        10'h179: dec_lut = 13'h140A;
        10'h17A: dec_lut = 13'h15EA;
        10'h17B: dec_lut = 13'h1390;
        10'h17C: dec_lut = 13'h179A;
        10'h17D: dec_lut = 13'h1390;
        10'h17E: dec_lut = 13'h1390;
        10'h17F: dec_lut = 13'h1390;
        10'h180: dec_lut = 13'h1390;
        10'h181: dec_lut = 13'h1390;
        10'h182: dec_lut = 13'h1390;
        10'h183: dec_lut = 13'h0794;
        10'h184: dec_lut = 13'h1390;
        10'h185: dec_lut = 13'h19E4;
        10'h186: dec_lut = 13'h1804;
        10'h187: dec_lut = 13'h18E8;
        10'h188: dec_lut = 13'h1390;
        10'h189: dec_lut = 13'h1A04;
        10'h18A: dec_lut = 13'h1BE4;
        10'h18B: dec_lut = 13'h196D;
        10'h18C: dec_lut = 13'h1B04;
        10'h18D: dec_lut = 13'h19AD;
        10'h18E: dec_lut = 13'h19CD;
        10'h18F: dec_lut = 13'h1390;
        10'h190: dec_lut = 13'h1390;
        10'h191: dec_lut = 13'h1824;
        10'h192: dec_lut = 13'h1844;
        10'h193: dec_lut = 13'h1A6D;
        10'h194: dec_lut = 13'h1884;
        10'h195: dec_lut = 13'h1AAD;
        10'h196: dec_lut = 13'h1ACD;
        10'h197: dec_lut = 13'h1AEA;
        10'h198: dec_lut = 13'h1904;
        10'h199: dec_lut = 13'h1B2D;
        10'h19A: dec_lut = 13'h1B4D;
        10'h19B: dec_lut = 13'h1B6A;
        10'h19C: dec_lut = 13'h1B8D;
        10'h19D: dec_lut = 13'h1BAA;
        10'h19E: dec_lut = 13'h1BCA;
        10'h19F: dec_lut = 13'h1390;
        10'h1A0: dec_lut = 13'h1390;
        10'h1A1: dec_lut = 13'h1BC4;
        10'h1A2: dec_lut = 13'h1BA4;
        10'h1A3: dec_lut = 13'h186D;
        10'h1A4: dec_lut = 13'h1B64;
        10'h1A5: dec_lut = 13'h18AD;
        10'h1A6: dec_lut = 13'h18CD;
        10'h1A7: dec_lut = 13'h190A;
        10'h1A8: dec_lut = 13'h1AE4;
        10'h1A9: dec_lut = 13'h192D;
        10'h1AA: dec_lut = 13'h194D;
        10'h1AB: dec_lut = 13'h188A;
        10'h1AC: dec_lut = 13'h198D;
        10'h1AD: dec_lut = 13'h184A;
        10'h1AE: dec_lut = 13'h182A;
        10'h1AF: dec_lut = 13'h1390;
        10'h1B0: dec_lut = 13'h1390;
        10'h1B1: dec_lut = 13'h1A2D;
        10'h1B2: dec_lut = 13'h1A4D;
        10'h1B3: dec_lut = 13'h1B0A;
        10'h1B4: dec_lut = 13'h1A8D;
        10'h1B5: dec_lut = 13'h1BEA;
        10'h1B6: dec_lut = 13'h1A0A;
        10'h1B7: dec_lut = 13'h1390;
        10'h1B8: dec_lut = 13'h18E5;
        10'h1B9: dec_lut = 13'h180A;
        10'h1BA: dec_lut = 13'h19EA;
        10'h1BB: dec_lut = 13'h1390;
        10'h1BC: dec_lut = 13'h1B9A;
        10'h1BD: dec_lut = 13'h1390;
        10'h1BE: dec_lut = 13'h1390;
        10'h1BF: dec_lut = 13'h1390;
        10'h1C0: dec_lut = 13'h1390;
        10'h1C1: dec_lut = 13'h1390;
        10'h1C2: dec_lut = 13'h1390;
        10'h1C3: dec_lut = 13'h1390;
        10'h1C4: dec_lut = 13'h1390;
        10'h1C5: dec_lut = 13'h1DE5;
        10'h1C6: dec_lut = 13'h1C05;
        10'h1C7: dec_lut = 13'h1CEA;
        10'h1C8: dec_lut = 13'h1390;
        10'h1C9: dec_lut = 13'h1E05;
        10'h1CA: dec_lut = 13'h1FE5;
        10'h1CB: dec_lut = 13'h1D6A;
        10'h1CC: dec_lut = 13'h1F05;
        10'h1CD: dec_lut = 13'h1DAA;
        10'h1CE: dec_lut = 13'h1DCA;
        10'h1CF: dec_lut = 13'h1390;
        10'h1D0: dec_lut = 13'h1390;
        10'h1D1: dec_lut = 13'h1C25;
        10'h1D2: dec_lut = 13'h1C45;
        10'h1D3: dec_lut = 13'h1E6A;
        10'h1D4: dec_lut = 13'h1C85;
        10'h1D5: dec_lut = 13'h1EAA;
        10'h1D6: dec_lut = 13'h1ECA;
        10'h1D7: dec_lut = 13'h1390;
        10'h1D8: dec_lut = 13'h1D05;
        10'h1D9: dec_lut = 13'h1F2A;
        10'h1DA: dec_lut = 13'h1F4A;
        10'h1DB: dec_lut = 13'h1390;
        10'h1DC: dec_lut = 13'h1F8A;
        10'h1DD: dec_lut = 13'h1390;
        10'h1DE: dec_lut = 13'h1390;
        10'h1DF: dec_lut = 13'h1390;
        10'h1E0: dec_lut = 13'h1390;
        10'h1E1: dec_lut = 13'h1FC5;
        10'h1E2: dec_lut = 13'h1FA5;
        10'h1E3: dec_lut = 13'h1C6A;
        10'h1E4: dec_lut = 13'h1F65;
        10'h1E5: dec_lut = 13'h1CAA;
        10'h1E6: dec_lut = 13'h1CCA;
        10'h1E7: dec_lut = 13'h1390;
        10'h1E8: dec_lut = 13'h1EE5;
        10'h1E9: dec_lut = 13'h1D2A;
        10'h1EA: dec_lut = 13'h1D4A;
        10'h1EB: dec_lut = 13'h1390;
        10'h1EC: dec_lut = 13'h1D8A;
        10'h1ED: dec_lut = 13'h1390;
        10'h1EE: dec_lut = 13'h1390;
        10'h1EF: dec_lut = 13'h1390;
        10'h1F0: dec_lut = 13'h1390;
        10'h1F1: dec_lut = 13'h1390;
        10'h1F2: dec_lut = 13'h1390;
        10'h1F3: dec_lut = 13'h1390;
        10'h1F4: dec_lut = 13'h1390;
        10'h1F5: dec_lut = 13'h1390;
        10'h1F6: dec_lut = 13'h1390;
        10'h1F7: dec_lut = 13'h1390;
        10'h1F8: dec_lut = 13'h1390;
        10'h1F9: dec_lut = 13'h1390;
        10'h1FA: dec_lut = 13'h1390;
        10'h1FB: dec_lut = 13'h1390;
        10'h1FC: dec_lut = 13'h1390;
        10'h1FD: dec_lut = 13'h1390;
        10'h1FE: dec_lut = 13'h1390;
        10'h1FF: dec_lut = 13'h1390;
        10'h200: dec_lut = 13'h1390;
        10'h201: dec_lut = 13'h1390;
        10'h202: dec_lut = 13'h1390;
        10'h203: dec_lut = 13'h1390;
        10'h204: dec_lut = 13'h1390;
        10'h205: dec_lut = 13'h1390;
        10'h206: dec_lut = 13'h1390;
        10'h207: dec_lut = 13'h1390;
        10'h208: dec_lut = 13'h1390;
        10'h209: dec_lut = 13'h1390;
        10'h20A: dec_lut = 13'h1390;
        10'h20B: dec_lut = 13'h1390;
        10'h20C: dec_lut = 13'h1390;
        10'h20D: dec_lut = 13'h1390;
        10'h20E: dec_lut = 13'h1390;
        10'h20F: dec_lut = 13'h1390;
        10'h210: dec_lut = 13'h1390;
        10'h211: dec_lut = 13'h1390;
        10'h212: dec_lut = 13'h1390;
        10'h213: dec_lut = 13'h1E64;
        10'h214: dec_lut = 13'h1390;
        10'h215: dec_lut = 13'h1EA4;
        10'h216: dec_lut = 13'h1EC4;
        10'h217: dec_lut = 13'h1EE8;
        10'h218: dec_lut = 13'h1390;
        10'h219: dec_lut = 13'h1F24;
        10'h21A: dec_lut = 13'h1F44;
        10'h21B: dec_lut = 13'h1F68;
        10'h21C: dec_lut = 13'h1F84;
        10'h21D: dec_lut = 13'h1FA8;
        10'h21E: dec_lut = 13'h1FC8;
        10'h21F: dec_lut = 13'h1390;
        10'h220: dec_lut = 13'h1390;
        10'h221: dec_lut = 13'h1390;
        10'h222: dec_lut = 13'h1390;
        10'h223: dec_lut = 13'h1C64;
        10'h224: dec_lut = 13'h1390;
        10'h225: dec_lut = 13'h1CA4;
        10'h226: dec_lut = 13'h1CC4;
        10'h227: dec_lut = 13'h1D08;
        10'h228: dec_lut = 13'h1390;
        10'h229: dec_lut = 13'h1D24;
        10'h22A: dec_lut = 13'h1D44;
        10'h22B: dec_lut = 13'h1C88;
        10'h22C: dec_lut = 13'h1D84;
        10'h22D: dec_lut = 13'h1C48;
        10'h22E: dec_lut = 13'h1C28;
        10'h22F: dec_lut = 13'h1390;
        10'h230: dec_lut = 13'h1390;
        10'h231: dec_lut = 13'h1E24;
        10'h232: dec_lut = 13'h1E44;
        10'h233: dec_lut = 13'h1F08;
        10'h234: dec_lut = 13'h1E84;
        10'h235: dec_lut = 13'h1FE8;
        10'h236: dec_lut = 13'h1E08;
        10'h237: dec_lut = 13'h1390;
        10'h238: dec_lut = 13'h1CE4;
        10'h239: dec_lut = 13'h1C08;
        10'h23A: dec_lut = 13'h1DE8;
        10'h23B: dec_lut = 13'h1390;
        10'h23C: dec_lut = 13'h1390;
        10'h23D: dec_lut = 13'h1390;
        10'h23E: dec_lut = 13'h1390;
        10'h23F: dec_lut = 13'h1390;
        10'h240: dec_lut = 13'h1390;
        10'h241: dec_lut = 13'h1390;
        10'h242: dec_lut = 13'h1390;
        10'h243: dec_lut = 13'h1B94;
        10'h244: dec_lut = 13'h1390;
        10'h245: dec_lut = 13'h05E4;
        10'h246: dec_lut = 13'h0404;
        10'h247: dec_lut = 13'h04E8;
        10'h248: dec_lut = 13'h1390;
        10'h249: dec_lut = 13'h0604;
        10'h24A: dec_lut = 13'h07E4;
        10'h24B: dec_lut = 13'h056D;
        10'h24C: dec_lut = 13'h0704;
        10'h24D: dec_lut = 13'h05AD;
        10'h24E: dec_lut = 13'h05CD;
        10'h24F: dec_lut = 13'h1390;
        10'h250: dec_lut = 13'h1390;
        10'h251: dec_lut = 13'h0424;
        10'h252: dec_lut = 13'h0444;
        10'h253: dec_lut = 13'h066D;
        10'h254: dec_lut = 13'h0484;
        10'h255: dec_lut = 13'h06AD;
        10'h256: dec_lut = 13'h06CD;
        10'h257: dec_lut = 13'h06EA;
        10'h258: dec_lut = 13'h0504;
        10'h259: dec_lut = 13'h072D;
        10'h25A: dec_lut = 13'h074D;
        10'h25B: dec_lut = 13'h076A;
        10'h25C: dec_lut = 13'h078D;
        10'h25D: dec_lut = 13'h07AA;
        10'h25E: dec_lut = 13'h07CA;
        10'h25F: dec_lut = 13'h1390;
        10'h260: dec_lut = 13'h1390;
        10'h261: dec_lut = 13'h07C4;
        10'h262: dec_lut = 13'h07A4;
        10'h263: dec_lut = 13'h046D;
        10'h264: dec_lut = 13'h0764;
        10'h265: dec_lut = 13'h04AD;
        10'h266: dec_lut = 13'h04CD;
        10'h267: dec_lut = 13'h050A;
        10'h268: dec_lut = 13'h06E4;
        10'h269: dec_lut = 13'h052D;
        10'h26A: dec_lut = 13'h054D;
        10'h26B: dec_lut = 13'h048A;
        10'h26C: dec_lut = 13'h058D;
        10'h26D: dec_lut = 13'h044A;
        10'h26E: dec_lut = 13'h042A;
        10'h26F: dec_lut = 13'h1390;
        10'h270: dec_lut = 13'h1390;
        10'h271: dec_lut = 13'h062D;
        10'h272: dec_lut = 13'h064D;
        10'h273: dec_lut = 13'h070A;
        10'h274: dec_lut = 13'h068D;
        10'h275: dec_lut = 13'h07EA;
        10'h276: dec_lut = 13'h060A;
        10'h277: dec_lut = 13'h1390;
        10'h278: dec_lut = 13'h04E5;
        10'h279: dec_lut = 13'h040A;
        10'h27A: dec_lut = 13'h05EA;
        10'h27B: dec_lut = 13'h1390;
        10'h27C: dec_lut = 13'h079A;
        10'h27D: dec_lut = 13'h1390;
        10'h27E: dec_lut = 13'h1390;
        10'h27F: dec_lut = 13'h1390;
        10'h280: dec_lut = 13'h1390;
        10'h281: dec_lut = 13'h1390;
        10'h282: dec_lut = 13'h1390;
        10'h283: dec_lut = 13'h1794;
        10'h284: dec_lut = 13'h1390;
        10'h285: dec_lut = 13'h09E4;
        10'h286: dec_lut = 13'h0804;
        10'h287: dec_lut = 13'h08E8;
        10'h288: dec_lut = 13'h1390;
        10'h289: dec_lut = 13'h0A04;
        10'h28A: dec_lut = 13'h0BE4;
        10'h28B: dec_lut = 13'h096D;
        10'h28C: dec_lut = 13'h0B04;
        10'h28D: dec_lut = 13'h09AD;
        10'h28E: dec_lut = 13'h09CD;
        10'h28F: dec_lut = 13'h1390;
        10'h290: dec_lut = 13'h1390;
        10'h291: dec_lut = 13'h0824;
        10'h292: dec_lut = 13'h0844;
        10'h293: dec_lut = 13'h0A6D;
        10'h294: dec_lut = 13'h0884;
        10'h295: dec_lut = 13'h0AAD;
        10'h296: dec_lut = 13'h0ACD;
        10'h297: dec_lut = 13'h0AEA;
        10'h298: dec_lut = 13'h0904;
        10'h299: dec_lut = 13'h0B2D;
        10'h29A: dec_lut = 13'h0B4D;
        10'h29B: dec_lut = 13'h0B6A;
        10'h29C: dec_lut = 13'h0B8D;
        10'h29D: dec_lut = 13'h0BAA;
        10'h29E: dec_lut = 13'h0BCA;
        10'h29F: dec_lut = 13'h1390;
        10'h2A0: dec_lut = 13'h1390;
        10'h2A1: dec_lut = 13'h0BC4;
        10'h2A2: dec_lut = 13'h0BA4;
        10'h2A3: dec_lut = 13'h086D;
        10'h2A4: dec_lut = 13'h0B64;
        10'h2A5: dec_lut = 13'h08AD;
        10'h2A6: dec_lut = 13'h08CD;
        10'h2A7: dec_lut = 13'h090A;
        10'h2A8: dec_lut = 13'h0AE4;
        10'h2A9: dec_lut = 13'h092D;
        10'h2AA: dec_lut = 13'h094D;
        10'h2AB: dec_lut = 13'h088A;
        10'h2AC: dec_lut = 13'h098D;
        10'h2AD: dec_lut = 13'h084A;
        10'h2AE: dec_lut = 13'h082A;
        10'h2AF: dec_lut = 13'h1390;
        10'h2B0: dec_lut = 13'h1390;
        10'h2B1: dec_lut = 13'h0A2D;
        10'h2B2: dec_lut = 13'h0A4D;
        10'h2B3: dec_lut = 13'h0B0A;
        10'h2B4: dec_lut = 13'h0A8D;
        10'h2B5: dec_lut = 13'h0BEA;
        10'h2B6: dec_lut = 13'h0A0A;
        10'h2B7: dec_lut = 13'h1390;
        10'h2B8: dec_lut = 13'h08E5;
        10'h2B9: dec_lut = 13'h080A;
        10'h2BA: dec_lut = 13'h09EA;
        10'h2BB: dec_lut = 13'h1390;
        10'h2BC: dec_lut = 13'h0B9A;
        10'h2BD: dec_lut = 13'h1390;
        10'h2BE: dec_lut = 13'h1390;
        10'h2BF: dec_lut = 13'h1390;
        10'h2C0: dec_lut = 13'h1390;
        10'h2C1: dec_lut = 13'h1390;
        10'h2C2: dec_lut = 13'h1390;
        10'h2C3: dec_lut = 13'h1395;
        10'h2C4: dec_lut = 13'h1390;
        10'h2C5: dec_lut = 13'h11E5;
        10'h2C6: dec_lut = 13'h1005;
        10'h2C7: dec_lut = 13'h10EA;
        10'h2C8: dec_lut = 13'h1390;
        10'h2C9: dec_lut = 13'h1205;
        10'h2CA: dec_lut = 13'h13E5;
        10'h2CB: dec_lut = 13'h116A;
        10'h2CC: dec_lut = 13'h1305;
        10'h2CD: dec_lut = 13'h11AA;
        10'h2CE: dec_lut = 13'h11CA;
        10'h2CF: dec_lut = 13'h1390;
        10'h2D0: dec_lut = 13'h1390;
        10'h2D1: dec_lut = 13'h1025;
        10'h2D2: dec_lut = 13'h1045;
        10'h2D3: dec_lut = 13'h126A;
        10'h2D4: dec_lut = 13'h1085;
        10'h2D5: dec_lut = 13'h12AA;
        10'h2D6: dec_lut = 13'h12CA;
        10'h2D7: dec_lut = 13'h1390;
        10'h2D8: dec_lut = 13'h1105;
        10'h2D9: dec_lut = 13'h132A;
        10'h2DA: dec_lut = 13'h134A;
        10'h2DB: dec_lut = 13'h1390;
        10'h2DC: dec_lut = 13'h138A;
        10'h2DD: dec_lut = 13'h1390;
        10'h2DE: dec_lut = 13'h1390;
        10'h2DF: dec_lut = 13'h1390;
        10'h2E0: dec_lut = 13'h1390;
        10'h2E1: dec_lut = 13'h13C5;
        10'h2E2: dec_lut = 13'h13A5;
        10'h2E3: dec_lut = 13'h106A;
        10'h2E4: dec_lut = 13'h1365;
        10'h2E5: dec_lut = 13'h10AA;
        10'h2E6: dec_lut = 13'h10CA;
        10'h2E7: dec_lut = 13'h1390;
        10'h2E8: dec_lut = 13'h12E5;
        10'h2E9: dec_lut = 13'h112A;
        10'h2EA: dec_lut = 13'h114A;
        10'h2EB: dec_lut = 13'h1390;
        10'h2EC: dec_lut = 13'h118A;
        10'h2ED: dec_lut = 13'h1390;
        10'h2EE: dec_lut = 13'h1390;
        10'h2EF: dec_lut = 13'h1390;
        10'h2F0: dec_lut = 13'h1390;
        10'h2F1: dec_lut = 13'h122A;
        10'h2F2: dec_lut = 13'h124A;
        10'h2F3: dec_lut = 13'h1390;
        10'h2F4: dec_lut = 13'h128A;
        10'h2F5: dec_lut = 13'h1390;
        10'h2F6: dec_lut = 13'h1390;
        10'h2F7: dec_lut = 13'h1390;
        10'h2F8: dec_lut = 13'h1390;
        10'h2F9: dec_lut = 13'h1390;
        10'h2FA: dec_lut = 13'h1390;
        10'h2FB: dec_lut = 13'h1390;
        10'h2FC: dec_lut = 13'h1390;
        10'h2FD: dec_lut = 13'h1390;
        10'h2FE: dec_lut = 13'h1390;
        10'h2FF: dec_lut = 13'h1390;
        10'h300: dec_lut = 13'h1390;
        10'h301: dec_lut = 13'h1390;
        10'h302: dec_lut = 13'h1390;
        10'h303: dec_lut = 13'h1390;
        10'h304: dec_lut = 13'h1390;
        10'h305: dec_lut = 13'h1390;
        10'h306: dec_lut = 13'h1390;
        10'h307: dec_lut = 13'h1390;
        10'h308: dec_lut = 13'h1390;
        10'h309: dec_lut = 13'h1390;
        10'h30A: dec_lut = 13'h1390;
        10'h30B: dec_lut = 13'h0D65;
        10'h30C: dec_lut = 13'h1390;
        10'h30D: dec_lut = 13'h0DA5;
        10'h30E: dec_lut = 13'h0DC5;
        10'h30F: dec_lut = 13'h1390;
        10'h310: dec_lut = 13'h1390;
        10'h311: dec_lut = 13'h1390;
        10'h312: dec_lut = 13'h1390;
        10'h313: dec_lut = 13'h0E65;
        10'h314: dec_lut = 13'h1390;
        10'h315: dec_lut = 13'h0EA5;
        10'h316: dec_lut = 13'h0EC5;
        10'h317: dec_lut = 13'h0EEA;
        10'h318: dec_lut = 13'h1390;
        10'h319: dec_lut = 13'h0F25;
        10'h31A: dec_lut = 13'h0F45;
        10'h31B: dec_lut = 13'h0F6A;
        10'h31C: dec_lut = 13'h0F85;
        10'h31D: dec_lut = 13'h0FAA;
        10'h31E: dec_lut = 13'h0FCA;
        10'h31F: dec_lut = 13'h1390;
        10'h320: dec_lut = 13'h1390;
        10'h321: dec_lut = 13'h1390;
        10'h322: dec_lut = 13'h1390;
        10'h323: dec_lut = 13'h0C65;
        10'h324: dec_lut = 13'h1390;
        10'h325: dec_lut = 13'h0CA5;
        10'h326: dec_lut = 13'h0CC5;
        10'h327: dec_lut = 13'h0D0A;
        10'h328: dec_lut = 13'h1390;
        10'h329: dec_lut = 13'h0D25;
        10'h32A: dec_lut = 13'h0D45;
        10'h32B: dec_lut = 13'h0C8A;
        10'h32C: dec_lut = 13'h0D85;
        10'h32D: dec_lut = 13'h0C4A;
        10'h32E: dec_lut = 13'h0C2A;
        10'h32F: dec_lut = 13'h1390;
        10'h330: dec_lut = 13'h1390;
        10'h331: dec_lut = 13'h0E25;
        10'h332: dec_lut = 13'h0E45;
        10'h333: dec_lut = 13'h0F0A;
        10'h334: dec_lut = 13'h0E85;
        10'h335: dec_lut = 13'h0FEA;
        10'h336: dec_lut = 13'h0E0A;
        10'h337: dec_lut = 13'h1390;
        10'h338: dec_lut = 13'h0CE5;
        10'h339: dec_lut = 13'h0C0A;
        10'h33A: dec_lut = 13'h0DEA;
        10'h33B: dec_lut = 13'h1390;
        10'h33C: dec_lut = 13'h0F9A;
        10'h33D: dec_lut = 13'h1390;
        10'h33E: dec_lut = 13'h1390;
        10'h33F: dec_lut = 13'h1390;
        10'h340: dec_lut = 13'h1390;
        10'h341: dec_lut = 13'h1390;
        10'h342: dec_lut = 13'h1390;
        10'h343: dec_lut = 13'h0395;
        10'h344: dec_lut = 13'h1390;
        10'h345: dec_lut = 13'h01E5;
        10'h346: dec_lut = 13'h0005;
        10'h347: dec_lut = 13'h00EA;
        10'h348: dec_lut = 13'h1390;
        10'h349: dec_lut = 13'h0205;
        10'h34A: dec_lut = 13'h03E5;
        10'h34B: dec_lut = 13'h016A;
        10'h34C: dec_lut = 13'h0305;
        10'h34D: dec_lut = 13'h01AA;
        10'h34E: dec_lut = 13'h01CA;
        10'h34F: dec_lut = 13'h1390;
        10'h350: dec_lut = 13'h1390;
        10'h351: dec_lut = 13'h0025;
        10'h352: dec_lut = 13'h0045;
        10'h353: dec_lut = 13'h026A;
        10'h354: dec_lut = 13'h0085;
        10'h355: dec_lut = 13'h02AA;
        10'h356: dec_lut = 13'h02CA;
        10'h357: dec_lut = 13'h1390;
        10'h358: dec_lut = 13'h0105;
        10'h359: dec_lut = 13'h032A;
        10'h35A: dec_lut = 13'h034A;
        10'h35B: dec_lut = 13'h1390;
        10'h35C: dec_lut = 13'h038A;
        10'h35D: dec_lut = 13'h1390;
        10'h35E: dec_lut = 13'h1390;
        10'h35F: dec_lut = 13'h1390;
        10'h360: dec_lut = 13'h1390;
        10'h361: dec_lut = 13'h03C5;
        10'h362: dec_lut = 13'h03A5;
        10'h363: dec_lut = 13'h006A;
        10'h364: dec_lut = 13'h0365;
        10'h365: dec_lut = 13'h00AA;
        10'h366: dec_lut = 13'h00CA;
        10'h367: dec_lut = 13'h1390;
        10'h368: dec_lut = 13'h02E5;
        10'h369: dec_lut = 13'h012A;
        10'h36A: dec_lut = 13'h014A;
        10'h36B: dec_lut = 13'h1390;
        10'h36C: dec_lut = 13'h018A;
        10'h36D: dec_lut = 13'h1390;
        10'h36E: dec_lut = 13'h1390;
        10'h36F: dec_lut = 13'h1390;
        10'h370: dec_lut = 13'h1390;
        10'h371: dec_lut = 13'h022A;
        10'h372: dec_lut = 13'h024A;
        10'h373: dec_lut = 13'h1390;
        10'h374: dec_lut = 13'h028A;
        10'h375: dec_lut = 13'h1390;
        10'h376: dec_lut = 13'h1390;
        10'h377: dec_lut = 13'h1390;
        10'h378: dec_lut = 13'h1390;
        10'h379: dec_lut = 13'h1390;
        10'h37A: dec_lut = 13'h1390;
        10'h37B: dec_lut = 13'h1390;
        10'h37C: dec_lut = 13'h1390;
        10'h37D: dec_lut = 13'h1390;
        10'h37E: dec_lut = 13'h1390;
        10'h37F: dec_lut = 13'h1390;
        10'h380: dec_lut = 13'h1390;
        10'h381: dec_lut = 13'h1390;
        10'h382: dec_lut = 13'h1390;
        10'h383: dec_lut = 13'h1F95;
        10'h384: dec_lut = 13'h1390;
        10'h385: dec_lut = 13'h1390;
        10'h386: dec_lut = 13'h1390;
        10'h387: dec_lut = 13'h1390;
        10'h388: dec_lut = 13'h1390;
        10'h389: dec_lut = 13'h1390;
        10'h38A: dec_lut = 13'h1390;
        10'h38B: dec_lut = 13'h1390;
        10'h38C: dec_lut = 13'h1390;
        10'h38D: dec_lut = 13'h1390;
        10'h38E: dec_lut = 13'h1390;
        10'h38F: dec_lut = 13'h1390;
        10'h390: dec_lut = 13'h1390;
        10'h391: dec_lut = 13'h1390;
        10'h392: dec_lut = 13'h1390;
        10'h393: dec_lut = 13'h1390;
        10'h394: dec_lut = 13'h1390;
        10'h395: dec_lut = 13'h1390;
        10'h396: dec_lut = 13'h1390;
        10'h397: dec_lut = 13'h1390;
        10'h398: dec_lut = 13'h1390;
        10'h399: dec_lut = 13'h1390;
        10'h39A: dec_lut = 13'h1390;
        10'h39B: dec_lut = 13'h1390;
        10'h39C: dec_lut = 13'h1390;
        10'h39D: dec_lut = 13'h1390;
        10'h39E: dec_lut = 13'h1390;
        10'h39F: dec_lut = 13'h1390;
        10'h3A0: dec_lut = 13'h1390;
        10'h3A1: dec_lut = 13'h1FD5;
        10'h3A2: dec_lut = 13'h1FB5;
        10'h3A3: dec_lut = 13'h1390;
        10'h3A4: dec_lut = 13'h1F75;
        10'h3A5: dec_lut = 13'h1390;
        10'h3A6: dec_lut = 13'h1390;
        10'h3A7: dec_lut = 13'h1390;
        10'h3A8: dec_lut = 13'h1EF5;
        10'h3A9: dec_lut = 13'h1390;
        10'h3AA: dec_lut = 13'h1390;
        10'h3AB: dec_lut = 13'h1390;
        10'h3AC: dec_lut = 13'h1390;
        10'h3AD: dec_lut = 13'h1390;
        10'h3AE: dec_lut = 13'h1390;
        10'h3AF: dec_lut = 13'h1390;
        10'h3B0: dec_lut = 13'h1390;
        10'h3B1: dec_lut = 13'h1E2A;
        10'h3B2: dec_lut = 13'h1E4A;
        10'h3B3: dec_lut = 13'h1390;
        10'h3B4: dec_lut = 13'h1E8A;
        10'h3B5: dec_lut = 13'h1390;
        10'h3B6: dec_lut = 13'h1390;
        10'h3B7: dec_lut = 13'h1390;
        10'h3B8: dec_lut = 13'h1390;
        10'h3B9: dec_lut = 13'h1390;
        10'h3BA: dec_lut = 13'h1390;
        10'h3BB: dec_lut = 13'h1390;
        10'h3BC: dec_lut = 13'h1390;
        10'h3BD: dec_lut = 13'h1390;
        10'h3BE: dec_lut = 13'h1390;
        10'h3BF: dec_lut = 13'h1390;
        10'h3C0: dec_lut = 13'h1390;
        10'h3C1: dec_lut = 13'h1390;
        10'h3C2: dec_lut = 13'h1390;
        10'h3C3: dec_lut = 13'h1390;
        10'h3C4: dec_lut = 13'h1390;
        10'h3C5: dec_lut = 13'h1390;
        10'h3C6: dec_lut = 13'h1390;
        10'h3C7: dec_lut = 13'h1390;
        10'h3C8: dec_lut = 13'h1390;
        10'h3C9: dec_lut = 13'h1390;
        10'h3CA: dec_lut = 13'h1390;
        10'h3CB: dec_lut = 13'h1390;
        10'h3CC: dec_lut = 13'h1390;
        10'h3CD: dec_lut = 13'h1390;
        10'h3CE: dec_lut = 13'h1390;
        10'h3CF: dec_lut = 13'h1390;
        10'h3D0: dec_lut = 13'h1390;
        10'h3D1: dec_lut = 13'h1390;
        10'h3D2: dec_lut = 13'h1390;
        10'h3D3: dec_lut = 13'h1390;
        10'h3D4: dec_lut = 13'h1390;
        10'h3D5: dec_lut = 13'h1390;
        10'h3D6: dec_lut = 13'h1390;
        10'h3D7: dec_lut = 13'h1390;
        10'h3D8: dec_lut = 13'h1390;
        10'h3D9: dec_lut = 13'h1390;
        10'h3DA: dec_lut = 13'h1390;
        10'h3DB: dec_lut = 13'h1390;
        10'h3DC: dec_lut = 13'h1390;
        10'h3DD: dec_lut = 13'h1390;
        10'h3DE: dec_lut = 13'h1390;
        10'h3DF: dec_lut = 13'h1390;
        10'h3E0: dec_lut = 13'h1390;
        10'h3E1: dec_lut = 13'h1390;
        10'h3E2: dec_lut = 13'h1390;
        10'h3E3: dec_lut = 13'h1390;
        10'h3E4: dec_lut = 13'h1390;
        10'h3E5: dec_lut = 13'h1390;
        10'h3E6: dec_lut = 13'h1390;
        10'h3E7: dec_lut = 13'h1390;
        10'h3E8: dec_lut = 13'h1390;
        10'h3E9: dec_lut = 13'h1390;
        10'h3EA: dec_lut = 13'h1390;
        10'h3EB: dec_lut = 13'h1390;
        10'h3EC: dec_lut = 13'h1390;
        10'h3ED: dec_lut = 13'h1390;
        10'h3EE: dec_lut = 13'h1390;
        10'h3EF: dec_lut = 13'h1390;
        10'h3F0: dec_lut = 13'h1390;
        10'h3F1: dec_lut = 13'h1390;
        10'h3F2: dec_lut = 13'h1390;
        10'h3F3: dec_lut = 13'h1390;
        10'h3F4: dec_lut = 13'h1390;
        10'h3F5: dec_lut = 13'h1390;
        10'h3F6: dec_lut = 13'h1390;
        10'h3F7: dec_lut = 13'h1390;
        10'h3F8: dec_lut = 13'h1390;
        10'h3F9: dec_lut = 13'h1390;
        10'h3FA: dec_lut = 13'h1390;
        10'h3FB: dec_lut = 13'h1390;
        10'h3FC: dec_lut = 13'h1390;
        10'h3FD: dec_lut = 13'h1390;
        10'h3FE: dec_lut = 13'h1390;
        10'h3FF: dec_lut = 13'h1390;
        default: dec_lut = 13'h13C0; // invalid -> SUB, K28.4
      endcase
    end
  endfunction

endpackage
`default_nettype wire

// ===== rtl/common/usb3_crc_pkg.sv =====
//==============================================================================
// Package      : usb3_crc_pkg
// Description  : USB 3.2 Gen1 CRC-5, CRC-16 and CRC-32 functions.
//                Equations are generated from the serial LSB-first bit rules
//                (CRC-5 x^5+x^2+1, CRC-16 x^16+x^12+x^3+x+1, CRC-32
//                0x04C11DB7). The final value is the inverted, bit-reversed
//                remainder, as required by USB 3.2 7.2.1/7.2.2.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps
package usb3_crc_pkg;

  function automatic logic [4:0] crc5_11(input logic [10:0] data);
    logic [15:0] bits;
    logic [4:0] ns;
    begin
      bits = {data, 5'b11111};
      ns[0] = bits[0] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[9] ^ bits[10] ^ bits[12] ^ bits[15];
      ns[1] = bits[0] ^ bits[1] ^ bits[4] ^ bits[5] ^ bits[8] ^ bits[9] ^ bits[11] ^ bits[14];
      ns[2] = bits[0] ^ bits[1] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[12] ^ bits[13] ^ bits[15];
      ns[3] = bits[1] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[11] ^ bits[12] ^ bits[14];
      ns[4] = bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[10] ^ bits[11] ^ bits[13];
      crc5_11 = {~ns[0], ~ns[1], ~ns[2], ~ns[3], ~ns[4]};
    end
  endfunction

  function automatic logic [15:0] crc16_word(input logic [15:0] state, input logic [31:0] data);
    logic [47:0] bits;
    logic [15:0] ns;
    begin
      bits = {data, state};
      ns[0] = bits[4] ^ bits[5] ^ bits[7] ^ bits[10] ^ bits[12] ^ bits[13] ^ bits[15] ^ bits[16] ^ bits[18] ^ bits[19] ^ bits[21] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[39] ^ bits[43] ^ bits[47];
      ns[1] = bits[0] ^ bits[4] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[10] ^ bits[11] ^ bits[12] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[27] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[35] ^ bits[38] ^ bits[39] ^ bits[42] ^ bits[43] ^ bits[46] ^ bits[47];
      ns[2] = bits[0] ^ bits[1] ^ bits[5] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[13] ^ bits[15] ^ bits[16] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[26] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[37] ^ bits[38] ^ bits[41] ^ bits[42] ^ bits[45] ^ bits[46];
      ns[3] = bits[0] ^ bits[1] ^ bits[2] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[43] ^ bits[44] ^ bits[45] ^ bits[47];
      ns[4] = bits[0] ^ bits[1] ^ bits[2] ^ bits[3] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[10] ^ bits[15] ^ bits[16] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[42] ^ bits[43] ^ bits[44] ^ bits[46];
      ns[5] = bits[0] ^ bits[1] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[10] ^ bits[11] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[41] ^ bits[42] ^ bits[43] ^ bits[45];
      ns[6] = bits[0] ^ bits[1] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[10] ^ bits[11] ^ bits[12] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[38] ^ bits[40] ^ bits[41] ^ bits[42] ^ bits[44];
      ns[7] = bits[0] ^ bits[1] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[8] ^ bits[9] ^ bits[10] ^ bits[11] ^ bits[12] ^ bits[13] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[43];
      ns[8] = bits[0] ^ bits[1] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[9] ^ bits[10] ^ bits[11] ^ bits[12] ^ bits[13] ^ bits[14] ^ bits[17] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[42];
      ns[9] = bits[0] ^ bits[1] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[10] ^ bits[11] ^ bits[12] ^ bits[13] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[41];
      ns[10] = bits[1] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[13] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[38] ^ bits[40];
      ns[11] = bits[0] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[10] ^ bits[12] ^ bits[13] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[18] ^ bits[19] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[39];
      ns[12] = bits[0] ^ bits[1] ^ bits[3] ^ bits[6] ^ bits[8] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[14] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[23] ^ bits[25] ^ bits[28] ^ bits[30] ^ bits[31] ^ bits[36] ^ bits[38] ^ bits[39] ^ bits[43] ^ bits[47];
      ns[13] = bits[1] ^ bits[2] ^ bits[4] ^ bits[7] ^ bits[9] ^ bits[10] ^ bits[12] ^ bits[13] ^ bits[15] ^ bits[16] ^ bits[18] ^ bits[19] ^ bits[21] ^ bits[22] ^ bits[24] ^ bits[27] ^ bits[29] ^ bits[30] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[42] ^ bits[46];
      ns[14] = bits[2] ^ bits[3] ^ bits[5] ^ bits[8] ^ bits[10] ^ bits[11] ^ bits[13] ^ bits[14] ^ bits[17] ^ bits[18] ^ bits[20] ^ bits[21] ^ bits[23] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[41] ^ bits[45];
      ns[15] = bits[3] ^ bits[4] ^ bits[6] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[40] ^ bits[44];
      crc16_word = ns;
    end
  endfunction

  function automatic logic [15:0] crc16_value(input logic [15:0] state);
    begin
      crc16_value = {~state[0], ~state[1], ~state[2], ~state[3],
                     ~state[4], ~state[5], ~state[6], ~state[7],
                     ~state[8], ~state[9], ~state[10], ~state[11],
                     ~state[12], ~state[13], ~state[14], ~state[15]};
    end
  endfunction

  function automatic logic [31:0] crc32_1byte(input logic [31:0] state, input logic [31:0] data);
    logic [63:0] bits;
    logic [31:0] ns;
    begin
      bits = {data, state};
      ns[0] = bits[24] ^ bits[30] ^ bits[33] ^ bits[39];
      ns[1] = bits[24] ^ bits[25] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[38] ^ bits[39];
      ns[2] = bits[24] ^ bits[25] ^ bits[26] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[37] ^ bits[38] ^ bits[39];
      ns[3] = bits[25] ^ bits[26] ^ bits[27] ^ bits[31] ^ bits[32] ^ bits[36] ^ bits[37] ^ bits[38];
      ns[4] = bits[24] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[30] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[39];
      ns[5] = bits[24] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[39];
      ns[6] = bits[25] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[38];
      ns[7] = bits[24] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[39];
      ns[8] = bits[0] ^ bits[24] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[39];
      ns[9] = bits[1] ^ bits[25] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[38];
      ns[10] = bits[2] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[39];
      ns[11] = bits[3] ^ bits[24] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[39];
      ns[12] = bits[4] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[39];
      ns[13] = bits[5] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[38];
      ns[14] = bits[6] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[37];
      ns[15] = bits[7] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[36];
      ns[16] = bits[8] ^ bits[24] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[39];
      ns[17] = bits[9] ^ bits[25] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[38];
      ns[18] = bits[10] ^ bits[26] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[37];
      ns[19] = bits[11] ^ bits[27] ^ bits[31] ^ bits[32] ^ bits[36];
      ns[20] = bits[12] ^ bits[28] ^ bits[35];
      ns[21] = bits[13] ^ bits[29] ^ bits[34];
      ns[22] = bits[14] ^ bits[24] ^ bits[39];
      ns[23] = bits[15] ^ bits[24] ^ bits[25] ^ bits[30] ^ bits[33] ^ bits[38] ^ bits[39];
      ns[24] = bits[16] ^ bits[25] ^ bits[26] ^ bits[31] ^ bits[32] ^ bits[37] ^ bits[38];
      ns[25] = bits[17] ^ bits[26] ^ bits[27] ^ bits[36] ^ bits[37];
      ns[26] = bits[18] ^ bits[24] ^ bits[27] ^ bits[28] ^ bits[30] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[39];
      ns[27] = bits[19] ^ bits[25] ^ bits[28] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[38];
      ns[28] = bits[20] ^ bits[26] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[37];
      ns[29] = bits[21] ^ bits[27] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[36];
      ns[30] = bits[22] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35];
      ns[31] = bits[23] ^ bits[29] ^ bits[34];
      crc32_1byte = ns;
    end
  endfunction

  // CRC-32: four chained one-byte steps. The original reference uses
  // parallel 2/3/4-byte equation tables; this compact form avoids very large
  // function-call combinations in xsim while giving the same result. It can be
  // pipelined if the device timing requires it.
  function automatic logic [31:0] crc32_2byte(input logic [31:0] state, input logic [31:0] data);
    logic [63:0] bits;
    logic [31:0] ns;
    begin
      bits = {data, state};
      ns[0] = bits[16] ^ bits[22] ^ bits[25] ^ bits[26] ^ bits[28] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[41] ^ bits[47];
      ns[1] = bits[16] ^ bits[17] ^ bits[22] ^ bits[23] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[40] ^ bits[41] ^ bits[46] ^ bits[47];
      ns[2] = bits[16] ^ bits[17] ^ bits[18] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[45] ^ bits[46] ^ bits[47];
      ns[3] = bits[17] ^ bits[18] ^ bits[19] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[44] ^ bits[45] ^ bits[46];
      ns[4] = bits[16] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[24] ^ bits[27] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35] ^ bits[36] ^ bits[39] ^ bits[41] ^ bits[43] ^ bits[44] ^ bits[45] ^ bits[47];
      ns[5] = bits[16] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[26] ^ bits[29] ^ bits[34] ^ bits[37] ^ bits[40] ^ bits[41] ^ bits[42] ^ bits[43] ^ bits[44] ^ bits[46] ^ bits[47];
      ns[6] = bits[17] ^ bits[18] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[27] ^ bits[30] ^ bits[33] ^ bits[36] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[42] ^ bits[43] ^ bits[45] ^ bits[46];
      ns[7] = bits[16] ^ bits[18] ^ bits[19] ^ bits[21] ^ bits[23] ^ bits[24] ^ bits[26] ^ bits[31] ^ bits[32] ^ bits[37] ^ bits[39] ^ bits[40] ^ bits[42] ^ bits[44] ^ bits[45] ^ bits[47];
      ns[8] = bits[16] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[39] ^ bits[43] ^ bits[44] ^ bits[46] ^ bits[47];
      ns[9] = bits[17] ^ bits[18] ^ bits[20] ^ bits[21] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[42] ^ bits[43] ^ bits[45] ^ bits[46];
      ns[10] = bits[16] ^ bits[18] ^ bits[19] ^ bits[21] ^ bits[25] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[38] ^ bits[42] ^ bits[44] ^ bits[45] ^ bits[47];
      ns[11] = bits[16] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[25] ^ bits[28] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[35] ^ bits[38] ^ bits[43] ^ bits[44] ^ bits[46] ^ bits[47];
      ns[12] = bits[16] ^ bits[17] ^ bits[18] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[25] ^ bits[28] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[38] ^ bits[41] ^ bits[42] ^ bits[43] ^ bits[45] ^ bits[46] ^ bits[47];
      ns[13] = bits[17] ^ bits[18] ^ bits[19] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[26] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[37] ^ bits[40] ^ bits[41] ^ bits[42] ^ bits[44] ^ bits[45] ^ bits[46];
      ns[14] = bits[18] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[27] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[36] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[43] ^ bits[44] ^ bits[45];
      ns[15] = bits[19] ^ bits[20] ^ bits[21] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[42] ^ bits[43] ^ bits[44];
      ns[16] = bits[0] ^ bits[16] ^ bits[20] ^ bits[21] ^ bits[24] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[39] ^ bits[42] ^ bits[43] ^ bits[47];
      ns[17] = bits[1] ^ bits[17] ^ bits[21] ^ bits[22] ^ bits[25] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[38] ^ bits[41] ^ bits[42] ^ bits[46];
      ns[18] = bits[2] ^ bits[18] ^ bits[22] ^ bits[23] ^ bits[26] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[37] ^ bits[40] ^ bits[41] ^ bits[45];
      ns[19] = bits[3] ^ bits[19] ^ bits[23] ^ bits[24] ^ bits[27] ^ bits[31] ^ bits[32] ^ bits[36] ^ bits[39] ^ bits[40] ^ bits[44];
      ns[20] = bits[4] ^ bits[20] ^ bits[24] ^ bits[25] ^ bits[28] ^ bits[35] ^ bits[38] ^ bits[39] ^ bits[43];
      ns[21] = bits[5] ^ bits[21] ^ bits[25] ^ bits[26] ^ bits[29] ^ bits[34] ^ bits[37] ^ bits[38] ^ bits[42];
      ns[22] = bits[6] ^ bits[16] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[30] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[47];
      ns[23] = bits[7] ^ bits[16] ^ bits[17] ^ bits[22] ^ bits[25] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[38] ^ bits[41] ^ bits[46] ^ bits[47];
      ns[24] = bits[8] ^ bits[17] ^ bits[18] ^ bits[23] ^ bits[26] ^ bits[30] ^ bits[33] ^ bits[37] ^ bits[40] ^ bits[45] ^ bits[46];
      ns[25] = bits[9] ^ bits[18] ^ bits[19] ^ bits[24] ^ bits[27] ^ bits[31] ^ bits[32] ^ bits[36] ^ bits[39] ^ bits[44] ^ bits[45];
      ns[26] = bits[10] ^ bits[16] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[26] ^ bits[37] ^ bits[41] ^ bits[43] ^ bits[44] ^ bits[47];
      ns[27] = bits[11] ^ bits[17] ^ bits[20] ^ bits[21] ^ bits[23] ^ bits[27] ^ bits[36] ^ bits[40] ^ bits[42] ^ bits[43] ^ bits[46];
      ns[28] = bits[12] ^ bits[18] ^ bits[21] ^ bits[22] ^ bits[24] ^ bits[28] ^ bits[35] ^ bits[39] ^ bits[41] ^ bits[42] ^ bits[45];
      ns[29] = bits[13] ^ bits[19] ^ bits[22] ^ bits[23] ^ bits[25] ^ bits[29] ^ bits[34] ^ bits[38] ^ bits[40] ^ bits[41] ^ bits[44];
      ns[30] = bits[14] ^ bits[20] ^ bits[23] ^ bits[24] ^ bits[26] ^ bits[30] ^ bits[33] ^ bits[37] ^ bits[39] ^ bits[40] ^ bits[43];
      ns[31] = bits[15] ^ bits[21] ^ bits[24] ^ bits[25] ^ bits[27] ^ bits[31] ^ bits[32] ^ bits[36] ^ bits[38] ^ bits[39] ^ bits[42];
      crc32_2byte = ns;
    end
  endfunction


  function automatic logic [31:0] crc32_3byte(input logic [31:0] state, input logic [31:0] data);
    logic [63:0] bits;
    logic [31:0] ns;
    begin
      bits = {data, state};
      ns[0] = bits[8] ^ bits[14] ^ bits[17] ^ bits[18] ^ bits[20] ^ bits[24] ^ bits[39] ^ bits[43] ^ bits[45] ^ bits[46] ^ bits[49] ^ bits[55];
      ns[1] = bits[8] ^ bits[9] ^ bits[14] ^ bits[15] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[24] ^ bits[25] ^ bits[38] ^ bits[39] ^ bits[42] ^ bits[43] ^ bits[44] ^ bits[46] ^ bits[48] ^ bits[49] ^ bits[54] ^ bits[55];
      ns[2] = bits[8] ^ bits[9] ^ bits[10] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[21] ^ bits[22] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[41] ^ bits[42] ^ bits[46] ^ bits[47] ^ bits[48] ^ bits[49] ^ bits[53] ^ bits[54] ^ bits[55];
      ns[3] = bits[9] ^ bits[10] ^ bits[11] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[18] ^ bits[22] ^ bits[23] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[36] ^ bits[37] ^ bits[38] ^ bits[40] ^ bits[41] ^ bits[45] ^ bits[46] ^ bits[47] ^ bits[48] ^ bits[52] ^ bits[53] ^ bits[54];
      ns[4] = bits[8] ^ bits[10] ^ bits[11] ^ bits[12] ^ bits[14] ^ bits[16] ^ bits[19] ^ bits[20] ^ bits[23] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[40] ^ bits[43] ^ bits[44] ^ bits[47] ^ bits[49] ^ bits[51] ^ bits[52] ^ bits[53] ^ bits[55];
      ns[5] = bits[8] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[13] ^ bits[14] ^ bits[15] ^ bits[18] ^ bits[21] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[42] ^ bits[45] ^ bits[48] ^ bits[49] ^ bits[50] ^ bits[51] ^ bits[52] ^ bits[54] ^ bits[55];
      ns[6] = bits[9] ^ bits[10] ^ bits[12] ^ bits[13] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[19] ^ bits[22] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[41] ^ bits[44] ^ bits[47] ^ bits[48] ^ bits[49] ^ bits[50] ^ bits[51] ^ bits[53] ^ bits[54];
      ns[7] = bits[8] ^ bits[10] ^ bits[11] ^ bits[13] ^ bits[15] ^ bits[16] ^ bits[18] ^ bits[23] ^ bits[24] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[39] ^ bits[40] ^ bits[45] ^ bits[47] ^ bits[48] ^ bits[50] ^ bits[52] ^ bits[53] ^ bits[55];
      ns[8] = bits[8] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[16] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[25] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[38] ^ bits[43] ^ bits[44] ^ bits[45] ^ bits[47] ^ bits[51] ^ bits[52] ^ bits[54] ^ bits[55];
      ns[9] = bits[9] ^ bits[10] ^ bits[12] ^ bits[13] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[26] ^ bits[31] ^ bits[32] ^ bits[37] ^ bits[42] ^ bits[43] ^ bits[44] ^ bits[46] ^ bits[50] ^ bits[51] ^ bits[53] ^ bits[54];
      ns[10] = bits[8] ^ bits[10] ^ bits[11] ^ bits[13] ^ bits[17] ^ bits[21] ^ bits[22] ^ bits[24] ^ bits[27] ^ bits[36] ^ bits[39] ^ bits[41] ^ bits[42] ^ bits[46] ^ bits[50] ^ bits[52] ^ bits[53] ^ bits[55];
      ns[11] = bits[8] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[17] ^ bits[20] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[28] ^ bits[35] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[43] ^ bits[46] ^ bits[51] ^ bits[52] ^ bits[54] ^ bits[55];
      ns[12] = bits[8] ^ bits[9] ^ bits[10] ^ bits[12] ^ bits[13] ^ bits[14] ^ bits[17] ^ bits[20] ^ bits[21] ^ bits[23] ^ bits[25] ^ bits[26] ^ bits[29] ^ bits[34] ^ bits[37] ^ bits[38] ^ bits[40] ^ bits[42] ^ bits[43] ^ bits[46] ^ bits[49] ^ bits[50] ^ bits[51] ^ bits[53] ^ bits[54] ^ bits[55];
      ns[13] = bits[9] ^ bits[10] ^ bits[11] ^ bits[13] ^ bits[14] ^ bits[15] ^ bits[18] ^ bits[21] ^ bits[22] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[30] ^ bits[33] ^ bits[36] ^ bits[37] ^ bits[39] ^ bits[41] ^ bits[42] ^ bits[45] ^ bits[48] ^ bits[49] ^ bits[50] ^ bits[52] ^ bits[53] ^ bits[54];
      ns[14] = bits[10] ^ bits[11] ^ bits[12] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[19] ^ bits[22] ^ bits[23] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[40] ^ bits[41] ^ bits[44] ^ bits[47] ^ bits[48] ^ bits[49] ^ bits[51] ^ bits[52] ^ bits[53];
      ns[15] = bits[11] ^ bits[12] ^ bits[13] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[20] ^ bits[23] ^ bits[24] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[39] ^ bits[40] ^ bits[43] ^ bits[46] ^ bits[47] ^ bits[48] ^ bits[50] ^ bits[51] ^ bits[52];
      ns[16] = bits[8] ^ bits[12] ^ bits[13] ^ bits[16] ^ bits[20] ^ bits[21] ^ bits[25] ^ bits[27] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[36] ^ bits[38] ^ bits[42] ^ bits[43] ^ bits[47] ^ bits[50] ^ bits[51] ^ bits[55];
      ns[17] = bits[9] ^ bits[13] ^ bits[14] ^ bits[17] ^ bits[21] ^ bits[22] ^ bits[26] ^ bits[28] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[35] ^ bits[37] ^ bits[41] ^ bits[42] ^ bits[46] ^ bits[49] ^ bits[50] ^ bits[54];
      ns[18] = bits[10] ^ bits[14] ^ bits[15] ^ bits[18] ^ bits[22] ^ bits[23] ^ bits[27] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[36] ^ bits[40] ^ bits[41] ^ bits[45] ^ bits[48] ^ bits[49] ^ bits[53];
      ns[19] = bits[11] ^ bits[15] ^ bits[16] ^ bits[19] ^ bits[23] ^ bits[24] ^ bits[28] ^ bits[30] ^ bits[33] ^ bits[35] ^ bits[39] ^ bits[40] ^ bits[44] ^ bits[47] ^ bits[48] ^ bits[52];
      ns[20] = bits[12] ^ bits[16] ^ bits[17] ^ bits[20] ^ bits[24] ^ bits[25] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[38] ^ bits[39] ^ bits[43] ^ bits[46] ^ bits[47] ^ bits[51];
      ns[21] = bits[13] ^ bits[17] ^ bits[18] ^ bits[21] ^ bits[25] ^ bits[26] ^ bits[30] ^ bits[33] ^ bits[37] ^ bits[38] ^ bits[42] ^ bits[45] ^ bits[46] ^ bits[50];
      ns[22] = bits[8] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[31] ^ bits[32] ^ bits[36] ^ bits[37] ^ bits[39] ^ bits[41] ^ bits[43] ^ bits[44] ^ bits[46] ^ bits[55];
      ns[23] = bits[8] ^ bits[9] ^ bits[14] ^ bits[17] ^ bits[21] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[42] ^ bits[46] ^ bits[49] ^ bits[54] ^ bits[55];
      ns[24] = bits[0] ^ bits[9] ^ bits[10] ^ bits[15] ^ bits[18] ^ bits[22] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[41] ^ bits[45] ^ bits[48] ^ bits[53] ^ bits[54];
      ns[25] = bits[1] ^ bits[10] ^ bits[11] ^ bits[16] ^ bits[19] ^ bits[23] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[38] ^ bits[40] ^ bits[44] ^ bits[47] ^ bits[52] ^ bits[53];
      ns[26] = bits[2] ^ bits[8] ^ bits[11] ^ bits[12] ^ bits[14] ^ bits[18] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[45] ^ bits[49] ^ bits[51] ^ bits[52] ^ bits[55];
      ns[27] = bits[3] ^ bits[9] ^ bits[12] ^ bits[13] ^ bits[15] ^ bits[19] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[44] ^ bits[48] ^ bits[50] ^ bits[51] ^ bits[54];
      ns[28] = bits[4] ^ bits[10] ^ bits[13] ^ bits[14] ^ bits[16] ^ bits[20] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[43] ^ bits[47] ^ bits[49] ^ bits[50] ^ bits[53];
      ns[29] = bits[5] ^ bits[11] ^ bits[14] ^ bits[15] ^ bits[17] ^ bits[21] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[42] ^ bits[46] ^ bits[48] ^ bits[49] ^ bits[52];
      ns[30] = bits[6] ^ bits[12] ^ bits[15] ^ bits[16] ^ bits[18] ^ bits[22] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[41] ^ bits[45] ^ bits[47] ^ bits[48] ^ bits[51];
      ns[31] = bits[7] ^ bits[13] ^ bits[16] ^ bits[17] ^ bits[19] ^ bits[23] ^ bits[31] ^ bits[32] ^ bits[40] ^ bits[44] ^ bits[46] ^ bits[47] ^ bits[50];
      crc32_3byte = ns;
    end
  endfunction


  function automatic logic [31:0] crc32_4byte(input logic [31:0] state, input logic [31:0] data);
    logic [63:0] bits;
    logic [31:0] ns;
    begin
      bits = {data, state};
      ns[0] = bits[0] ^ bits[6] ^ bits[9] ^ bits[10] ^ bits[12] ^ bits[16] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[47] ^ bits[51] ^ bits[53] ^ bits[54] ^ bits[57] ^ bits[63];
      ns[1] = bits[0] ^ bits[1] ^ bits[6] ^ bits[7] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[13] ^ bits[16] ^ bits[17] ^ bits[24] ^ bits[27] ^ bits[28] ^ bits[35] ^ bits[36] ^ bits[39] ^ bits[46] ^ bits[47] ^ bits[50] ^ bits[51] ^ bits[52] ^ bits[54] ^ bits[56] ^ bits[57] ^ bits[62] ^ bits[63];
      ns[2] = bits[0] ^ bits[1] ^ bits[2] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[13] ^ bits[14] ^ bits[16] ^ bits[17] ^ bits[18] ^ bits[24] ^ bits[26] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[37] ^ bits[39] ^ bits[45] ^ bits[46] ^ bits[47] ^ bits[49] ^ bits[50] ^ bits[54] ^ bits[55] ^ bits[56] ^ bits[57] ^ bits[61] ^ bits[62] ^ bits[63];
      ns[3] = bits[1] ^ bits[2] ^ bits[3] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[10] ^ bits[14] ^ bits[15] ^ bits[17] ^ bits[18] ^ bits[19] ^ bits[25] ^ bits[27] ^ bits[31] ^ bits[32] ^ bits[36] ^ bits[38] ^ bits[44] ^ bits[45] ^ bits[46] ^ bits[48] ^ bits[49] ^ bits[53] ^ bits[54] ^ bits[55] ^ bits[56] ^ bits[60] ^ bits[61] ^ bits[62];
      ns[4] = bits[0] ^ bits[2] ^ bits[3] ^ bits[4] ^ bits[6] ^ bits[8] ^ bits[11] ^ bits[12] ^ bits[15] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[24] ^ bits[25] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[38] ^ bits[39] ^ bits[43] ^ bits[44] ^ bits[45] ^ bits[48] ^ bits[51] ^ bits[52] ^ bits[55] ^ bits[57] ^ bits[59] ^ bits[60] ^ bits[61] ^ bits[63];
      ns[5] = bits[0] ^ bits[1] ^ bits[3] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[10] ^ bits[13] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[24] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[39] ^ bits[42] ^ bits[43] ^ bits[44] ^ bits[50] ^ bits[53] ^ bits[56] ^ bits[57] ^ bits[58] ^ bits[59] ^ bits[60] ^ bits[62] ^ bits[63];
      ns[6] = bits[1] ^ bits[2] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[11] ^ bits[14] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[25] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[38] ^ bits[41] ^ bits[42] ^ bits[43] ^ bits[49] ^ bits[52] ^ bits[55] ^ bits[56] ^ bits[57] ^ bits[58] ^ bits[59] ^ bits[61] ^ bits[62];
      ns[7] = bits[0] ^ bits[2] ^ bits[3] ^ bits[5] ^ bits[7] ^ bits[8] ^ bits[10] ^ bits[15] ^ bits[16] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[28] ^ bits[29] ^ bits[34] ^ bits[35] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[42] ^ bits[47] ^ bits[48] ^ bits[53] ^ bits[55] ^ bits[56] ^ bits[58] ^ bits[60] ^ bits[61] ^ bits[63];
      ns[8] = bits[0] ^ bits[1] ^ bits[3] ^ bits[4] ^ bits[8] ^ bits[10] ^ bits[11] ^ bits[12] ^ bits[17] ^ bits[22] ^ bits[23] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35] ^ bits[40] ^ bits[41] ^ bits[46] ^ bits[51] ^ bits[52] ^ bits[53] ^ bits[55] ^ bits[59] ^ bits[60] ^ bits[62] ^ bits[63];
      ns[9] = bits[1] ^ bits[2] ^ bits[4] ^ bits[5] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[13] ^ bits[18] ^ bits[23] ^ bits[24] ^ bits[29] ^ bits[34] ^ bits[39] ^ bits[40] ^ bits[45] ^ bits[50] ^ bits[51] ^ bits[52] ^ bits[54] ^ bits[58] ^ bits[59] ^ bits[61] ^ bits[62];
      ns[10] = bits[0] ^ bits[2] ^ bits[3] ^ bits[5] ^ bits[9] ^ bits[13] ^ bits[14] ^ bits[16] ^ bits[19] ^ bits[26] ^ bits[28] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[37] ^ bits[44] ^ bits[47] ^ bits[49] ^ bits[50] ^ bits[54] ^ bits[58] ^ bits[60] ^ bits[61] ^ bits[63];
      ns[11] = bits[0] ^ bits[1] ^ bits[3] ^ bits[4] ^ bits[9] ^ bits[12] ^ bits[14] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[20] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[43] ^ bits[46] ^ bits[47] ^ bits[48] ^ bits[49] ^ bits[51] ^ bits[54] ^ bits[59] ^ bits[60] ^ bits[62] ^ bits[63];
      ns[12] = bits[0] ^ bits[1] ^ bits[2] ^ bits[4] ^ bits[5] ^ bits[6] ^ bits[9] ^ bits[12] ^ bits[13] ^ bits[15] ^ bits[17] ^ bits[18] ^ bits[21] ^ bits[24] ^ bits[27] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[36] ^ bits[39] ^ bits[42] ^ bits[45] ^ bits[46] ^ bits[48] ^ bits[50] ^ bits[51] ^ bits[54] ^ bits[57] ^ bits[58] ^ bits[59] ^ bits[61] ^ bits[62] ^ bits[63];
      ns[13] = bits[1] ^ bits[2] ^ bits[3] ^ bits[5] ^ bits[6] ^ bits[7] ^ bits[10] ^ bits[13] ^ bits[14] ^ bits[16] ^ bits[18] ^ bits[19] ^ bits[22] ^ bits[25] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35] ^ bits[38] ^ bits[41] ^ bits[44] ^ bits[45] ^ bits[47] ^ bits[49] ^ bits[50] ^ bits[53] ^ bits[56] ^ bits[57] ^ bits[58] ^ bits[60] ^ bits[61] ^ bits[62];
      ns[14] = bits[2] ^ bits[3] ^ bits[4] ^ bits[6] ^ bits[7] ^ bits[8] ^ bits[11] ^ bits[14] ^ bits[15] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[23] ^ bits[26] ^ bits[29] ^ bits[34] ^ bits[37] ^ bits[40] ^ bits[43] ^ bits[44] ^ bits[46] ^ bits[48] ^ bits[49] ^ bits[52] ^ bits[55] ^ bits[56] ^ bits[57] ^ bits[59] ^ bits[60] ^ bits[61];
      ns[15] = bits[3] ^ bits[4] ^ bits[5] ^ bits[7] ^ bits[8] ^ bits[9] ^ bits[12] ^ bits[15] ^ bits[16] ^ bits[18] ^ bits[20] ^ bits[21] ^ bits[24] ^ bits[27] ^ bits[30] ^ bits[33] ^ bits[36] ^ bits[39] ^ bits[42] ^ bits[43] ^ bits[45] ^ bits[47] ^ bits[48] ^ bits[51] ^ bits[54] ^ bits[55] ^ bits[56] ^ bits[58] ^ bits[59] ^ bits[60];
      ns[16] = bits[0] ^ bits[4] ^ bits[5] ^ bits[8] ^ bits[12] ^ bits[13] ^ bits[17] ^ bits[19] ^ bits[21] ^ bits[22] ^ bits[24] ^ bits[26] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[37] ^ bits[39] ^ bits[41] ^ bits[42] ^ bits[44] ^ bits[46] ^ bits[50] ^ bits[51] ^ bits[55] ^ bits[58] ^ bits[59] ^ bits[63];
      ns[17] = bits[1] ^ bits[5] ^ bits[6] ^ bits[9] ^ bits[13] ^ bits[14] ^ bits[18] ^ bits[20] ^ bits[22] ^ bits[23] ^ bits[25] ^ bits[27] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[36] ^ bits[38] ^ bits[40] ^ bits[41] ^ bits[43] ^ bits[45] ^ bits[49] ^ bits[50] ^ bits[54] ^ bits[57] ^ bits[58] ^ bits[62];
      ns[18] = bits[2] ^ bits[6] ^ bits[7] ^ bits[10] ^ bits[14] ^ bits[15] ^ bits[19] ^ bits[21] ^ bits[23] ^ bits[24] ^ bits[26] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35] ^ bits[37] ^ bits[39] ^ bits[40] ^ bits[42] ^ bits[44] ^ bits[48] ^ bits[49] ^ bits[53] ^ bits[56] ^ bits[57] ^ bits[61];
      ns[19] = bits[3] ^ bits[7] ^ bits[8] ^ bits[11] ^ bits[15] ^ bits[16] ^ bits[20] ^ bits[22] ^ bits[24] ^ bits[25] ^ bits[27] ^ bits[29] ^ bits[34] ^ bits[36] ^ bits[38] ^ bits[39] ^ bits[41] ^ bits[43] ^ bits[47] ^ bits[48] ^ bits[52] ^ bits[55] ^ bits[56] ^ bits[60];
      ns[20] = bits[4] ^ bits[8] ^ bits[9] ^ bits[12] ^ bits[16] ^ bits[17] ^ bits[21] ^ bits[23] ^ bits[25] ^ bits[26] ^ bits[28] ^ bits[30] ^ bits[33] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[40] ^ bits[42] ^ bits[46] ^ bits[47] ^ bits[51] ^ bits[54] ^ bits[55] ^ bits[59];
      ns[21] = bits[5] ^ bits[9] ^ bits[10] ^ bits[13] ^ bits[17] ^ bits[18] ^ bits[22] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[39] ^ bits[41] ^ bits[45] ^ bits[46] ^ bits[50] ^ bits[53] ^ bits[54] ^ bits[58];
      ns[22] = bits[0] ^ bits[9] ^ bits[11] ^ bits[12] ^ bits[14] ^ bits[16] ^ bits[18] ^ bits[19] ^ bits[23] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[39] ^ bits[40] ^ bits[44] ^ bits[45] ^ bits[47] ^ bits[49] ^ bits[51] ^ bits[52] ^ bits[54] ^ bits[63];
      ns[23] = bits[0] ^ bits[1] ^ bits[6] ^ bits[9] ^ bits[13] ^ bits[15] ^ bits[16] ^ bits[17] ^ bits[19] ^ bits[20] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[43] ^ bits[44] ^ bits[46] ^ bits[47] ^ bits[48] ^ bits[50] ^ bits[54] ^ bits[57] ^ bits[62] ^ bits[63];
      ns[24] = bits[1] ^ bits[2] ^ bits[7] ^ bits[10] ^ bits[14] ^ bits[16] ^ bits[17] ^ bits[18] ^ bits[20] ^ bits[21] ^ bits[27] ^ bits[28] ^ bits[30] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[42] ^ bits[43] ^ bits[45] ^ bits[46] ^ bits[47] ^ bits[49] ^ bits[53] ^ bits[56] ^ bits[61] ^ bits[62];
      ns[25] = bits[2] ^ bits[3] ^ bits[8] ^ bits[11] ^ bits[15] ^ bits[17] ^ bits[18] ^ bits[19] ^ bits[21] ^ bits[22] ^ bits[28] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[41] ^ bits[42] ^ bits[44] ^ bits[45] ^ bits[46] ^ bits[48] ^ bits[52] ^ bits[55] ^ bits[60] ^ bits[61];
      ns[26] = bits[0] ^ bits[3] ^ bits[4] ^ bits[6] ^ bits[10] ^ bits[18] ^ bits[19] ^ bits[20] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[28] ^ bits[31] ^ bits[32] ^ bits[35] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[43] ^ bits[44] ^ bits[45] ^ bits[53] ^ bits[57] ^ bits[59] ^ bits[60] ^ bits[63];
      ns[27] = bits[1] ^ bits[4] ^ bits[5] ^ bits[7] ^ bits[11] ^ bits[19] ^ bits[20] ^ bits[21] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[29] ^ bits[34] ^ bits[36] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[42] ^ bits[43] ^ bits[44] ^ bits[52] ^ bits[56] ^ bits[58] ^ bits[59] ^ bits[62];
      ns[28] = bits[2] ^ bits[5] ^ bits[6] ^ bits[8] ^ bits[12] ^ bits[20] ^ bits[21] ^ bits[22] ^ bits[24] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[30] ^ bits[33] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[38] ^ bits[39] ^ bits[41] ^ bits[42] ^ bits[43] ^ bits[51] ^ bits[55] ^ bits[57] ^ bits[58] ^ bits[61];
      ns[29] = bits[3] ^ bits[6] ^ bits[7] ^ bits[9] ^ bits[13] ^ bits[21] ^ bits[22] ^ bits[23] ^ bits[25] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[31] ^ bits[32] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[38] ^ bits[40] ^ bits[41] ^ bits[42] ^ bits[50] ^ bits[54] ^ bits[56] ^ bits[57] ^ bits[60];
      ns[30] = bits[4] ^ bits[7] ^ bits[8] ^ bits[10] ^ bits[14] ^ bits[22] ^ bits[23] ^ bits[24] ^ bits[26] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[37] ^ bits[39] ^ bits[40] ^ bits[41] ^ bits[49] ^ bits[53] ^ bits[55] ^ bits[56] ^ bits[59];
      ns[31] = bits[5] ^ bits[8] ^ bits[9] ^ bits[11] ^ bits[15] ^ bits[23] ^ bits[24] ^ bits[25] ^ bits[27] ^ bits[28] ^ bits[29] ^ bits[30] ^ bits[31] ^ bits[32] ^ bits[33] ^ bits[34] ^ bits[35] ^ bits[36] ^ bits[38] ^ bits[39] ^ bits[40] ^ bits[48] ^ bits[52] ^ bits[54] ^ bits[55] ^ bits[58];
      crc32_4byte = ns;
    end
  endfunction


  function automatic logic [31:0] crc32_value(input logic [31:0] state);
    begin
      crc32_value = {~state[0],  ~state[1],  ~state[2],  ~state[3],
                     ~state[4],  ~state[5],  ~state[6],  ~state[7],
                     ~state[8],  ~state[9],  ~state[10], ~state[11],
                     ~state[12], ~state[13], ~state[14], ~state[15],
                     ~state[16], ~state[17], ~state[18], ~state[19],
                     ~state[20], ~state[21], ~state[22], ~state[23],
                     ~state[24], ~state[25], ~state[26], ~state[27],
                     ~state[28], ~state[29], ~state[30], ~state[31]};
    end
  endfunction

  // Expand the 04C11DB7 recurrence over 64 LSB-first data bits. Each row
  // is a single parity tree, not two cascaded 32-bit CRC updates. The test
  // checks all 96 basis vectors against the existing 4-byte implementation.
  function automatic logic [31:0] crc32_8byte(input logic [31:0] state, input logic [63:0] data);
    logic [95:0] v;
    v = {data, state};
    crc32_8byte[ 0] = ^(v & 96'h826880EFA40DA72DB4E5B025);
    crc32_8byte[ 1] = ^(v & 96'hC35CC098760B74BBDD2ED06E);
    crc32_8byte[ 2] = ^(v & 96'hE3C6E0A39F081D700EB810F9);
    crc32_8byte[ 3] = ^(v & 96'h71E37051CF840EB81D7021F3);
    crc32_8byte[ 4] = ^(v & 96'hBA9938C743CFA0718E05F3C2);
    crc32_8byte[ 5] = ^(v & 96'hDF241C8C05EA7715A8EE57A0);
    crc32_8byte[ 6] = ^(v & 96'h6F920E4602F53B8A51DCAF40);
    crc32_8byte[ 7] = ^(v & 96'hB5A187CCA5773AE8175CEEA5);
    crc32_8byte[ 8] = ^(v & 96'hD8B84309F6B63A599A5C6D6F);
    crc32_8byte[ 9] = ^(v & 96'h6C5C2184FB5B1D2C34B8DADF);
    crc32_8byte[10] = ^(v & 96'hB446902DD9A029BBDD94059B);
    crc32_8byte[11] = ^(v & 96'hD84BC8F948DDB3F00FCDBB12);
    crc32_8byte[12] = ^(v & 96'hEE4D649300637ED5AB7EC600);
    crc32_8byte[13] = ^(v & 96'h7726B2498031BF6A56FD8C01);
    crc32_8byte[14] = ^(v & 96'h3B935924C018DFB5ADFB1803);
    crc32_8byte[15] = ^(v & 96'h1DC9AC92600C6FDA5BF63006);
    crc32_8byte[16] = ^(v & 96'h8C8C56A6940B90C00309D029);
    crc32_8byte[17] = ^(v & 96'h46462B534A05C8600613A052);
    crc32_8byte[18] = ^(v & 96'h232315A9A502E4300C2740A5);
    crc32_8byte[19] = ^(v & 96'h11918AD4D2817218184E814B);
    crc32_8byte[20] = ^(v & 96'h08C8C56A6940B90C309D0296);
    crc32_8byte[21] = ^(v & 96'h046462B534A05C86613A052C);
    crc32_8byte[22] = ^(v & 96'h805AB1B53E5D896E7691BA7C);
    crc32_8byte[23] = ^(v & 96'hC245D8353B23639A59C6C4DC);
    crc32_8byte[24] = ^(v & 96'h6122EC1A9D91B1CDB38D89B9);
    crc32_8byte[25] = ^(v & 96'h3091760D4EC8D8E6671B1372);
    crc32_8byte[26] = ^(v & 96'h9A203BE90369CB5E7AD396C0);
    crc32_8byte[27] = ^(v & 96'h4D101DF481B4E5AFF5A72D81);
    crc32_8byte[28] = ^(v & 96'h26880EFA40DA72D7EB4E5B02);
    crc32_8byte[29] = ^(v & 96'h1344077D206D396BD69CB604);
    crc32_8byte[30] = ^(v & 96'h09A203BE90369CB5AD396C09);
    crc32_8byte[31] = ^(v & 96'h04D101DF481B4E5A5A72D812);
  endfunction

  // 128-bit TX payload: expand the same recurrence as crc32_8byte over
  // 128 LSB-first bits. Each mask selects one parity tree on {data,state}.
  function automatic logic [31:0] crc32_16byte(input logic [31:0] state, input logic [127:0] data);
    logic [159:0] v;
    v = {data, state};
    crc32_16byte[ 0] = ^(v & 160'h826880EFA40DA72D78C17D03F5A36F17E8F6C5AF);
    crc32_16byte[ 1] = ^(v & 160'hC35CC098760B74BBC4A1C3820F72D89C391B4EF0);
    crc32_16byte[ 2] = ^(v & 160'hE3C6E0A39F081D709A919CC2F21A03599AC0584F);
    crc32_16byte[ 3] = ^(v & 160'h71E37051CF840EB84D48CE61790D01AC3580B09E);
    crc32_16byte[ 4] = ^(v & 160'hBA9938C743CFA0715E651A334925EFC183F7A492);
    crc32_16byte[ 5] = ^(v & 160'hDF241C8C05EA7715D7F3F01A513198F7EF198C8A);
    crc32_16byte[ 6] = ^(v & 160'h6F920E4602F53B8AEBF9F80D2898CC7BDE331914);
    crc32_16byte[ 7] = ^(v & 160'hB5A187CCA5773AE80D3D810561EF092A5490F786);
    crc32_16byte[ 8] = ^(v & 160'hD8B84309F6B63A597E5FBD814554EB8241D72AA2);
    crc32_16byte[ 9] = ^(v & 160'h6C5C2184FB5B1D2CBF2FDEC0A2AA75C183AE5545);
    crc32_16byte[10] = ^(v & 160'hB446902DD9A029BB27569263A4F655F7EFAA6F25);
    crc32_16byte[11] = ^(v & 160'hD84BC8F948DDB3F0EB6A343227D845EC37A21BE4);
    crc32_16byte[12] = ^(v & 160'hEE4D649300637ED50D74671AE64F4DE187B2F267);
    crc32_16byte[13] = ^(v & 160'h7726B2498031BF6A86BA338D7327A6F00F65E4CE);
    crc32_16byte[14] = ^(v & 160'h3B935924C018DFB5435D19C6B993D3781ECBC99D);
    crc32_16byte[15] = ^(v & 160'h1DC9AC92600C6FDAA1AE8CE35CC9E9BC3D97933A);
    crc32_16byte[16] = ^(v & 160'h8C8C56A6940B90C028163B725BC79BC993D9E3DA);
    crc32_16byte[17] = ^(v & 160'h46462B534A05C860140B1DB92DE3CDE427B3C7B4);
    crc32_16byte[18] = ^(v & 160'h232315A9A502E4300A058EDC96F1E6F24F678F69);
    crc32_16byte[19] = ^(v & 160'h11918AD4D28172180502C76E4B78F3799ECF1ED2);
    crc32_16byte[20] = ^(v & 160'h08C8C56A6940B90C028163B725BC79BC3D9E3DA4);
    crc32_16byte[21] = ^(v & 160'h046462B534A05C860140B1DB92DE3CDE7B3C7B49);
    crc32_16byte[22] = ^(v & 160'h805AB1B53E5D896E786125EE3CCC71781E8E333C);
    crc32_16byte[23] = ^(v & 160'hC245D8353B23639A44F1EFF4EBC557ABD5EAA3D7);
    crc32_16byte[24] = ^(v & 160'h6122EC1A9D91B1CD2278F7FA75E2ABD5ABD547AE);
    crc32_16byte[25] = ^(v & 160'h3091760D4EC8D8E6913C7BFD3AF155EA57AA8F5C);
    crc32_16byte[26] = ^(v & 160'h9A203BE90369CB5E305F40FD68DBC5E247A3DB16);
    crc32_16byte[27] = ^(v & 160'h4D101DF481B4E5AF182FA07EB46DE2F18F47B62D);
    crc32_16byte[28] = ^(v & 160'h26880EFA40DA72D78C17D03F5A36F1781E8F6C5A);
    crc32_16byte[29] = ^(v & 160'h1344077D206D396BC60BE81FAD1B78BC3D1ED8B5);
    crc32_16byte[30] = ^(v & 160'h09A203BE90369CB5E305F40FD68DBC5E7A3DB16B);
    crc32_16byte[31] = ^(v & 160'h04D101DF481B4E5AF182FA07EB46DE2FF47B62D7);
  endfunction

endpackage
`default_nettype wire

// ===== rtl/common/usb3_8b10b.sv =====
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

// ===== rtl/common/usb3_scrambler.sv =====
//==============================================================================
// Module Name  : usb3_scrambler
// Description  : Gen1 USB3 symbol-level scrambler/descrambler
//                (X^16 + X^5 + X^4 + X^3 + 1). Four symbols are processed per
//                clock. Data symbols are XORed with the LFSR output, K symbols
//                pass through. COM re-seeds the LFSR; SKP holds it; all other
//                symbols advance it by eight serial shifts.
// Clock Domain : clk (125 MHz system link clock).
// Reset Type   : rst/clear, active-high synchronous.
// Latency      : combinational data path; LFSR state updates on ce.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_scrambler #(
    parameter logic [15:0] INIT_STATE = 16'hFFFF
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        clear,
    input  wire        ce,
    input  wire        enable,
    input  wire [31:0] data_in,
    input  wire [3:0]  ctrl_in,
    output wire [31:0] data_out,
    output wire [3:0]  ctrl_out
);
    import usb3_pkg::*;

    logic [15:0] state_q;

    function automatic logic [15:0] lfsr_shift8(input logic [15:0] s);
        logic [15:0] v;
        logic        fb;
        begin
            v = s;
            for (int i = 0; i < 8; i = i + 1) begin
                fb = v[15];
                v  = {v[14:0], 1'b0} ^ (fb ? 16'h0039 : 16'h0000);
            end
            lfsr_shift8 = v;
        end
    endfunction

    function automatic logic [7:0] lfsr_byte(input logic [15:0] s);
        logic [15:0] v;
        logic [7:0]  o;
        logic        fb;
        begin
            v = s;
            o = 8'h00;
            for (int i = 0; i < 8; i = i + 1) begin
                o[i] = v[15];
                fb = v[15];
                v  = {v[14:0], 1'b0} ^ (fb ? 16'h0039 : 16'h0000);
            end
            lfsr_byte = o;
        end
    endfunction

    logic [31:0] next_data_w;
    logic [3:0]  next_ctrl_w;
    logic [15:0] next_state_w;

    always_comb begin
        logic [15:0] st;
        logic [7:0]  din;
        logic [7:0]  mask;
        logic        is_com;
        logic        is_skp;

        st          = state_q;
        next_data_w = 32'h0000_0000;
        next_ctrl_w = ctrl_in;
        for (int i = 0; i < 4; i = i + 1) begin
            din    = data_in[8*i +: 8];
            is_com = ctrl_in[i] && (din == SYM_COM);
            is_skp = ctrl_in[i] && (din == SYM_SKP);

            if (is_com) begin
                st = 16'hFFFF;
            end
            mask = lfsr_byte(st);

            if (ctrl_in[i] || !enable) begin
                next_data_w[8*i +: 8] = din;
            end else begin
                next_data_w[8*i +: 8] = din ^ mask;
            end

            if (!is_com && !is_skp) begin
                st = lfsr_shift8(st);
            end
        end
        next_state_w = st;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q <= INIT_STATE;
        end else if (clear) begin
            state_q <= INIT_STATE;
        end else if (ce) begin
            state_q <= next_state_w;
        end
    end

    assign data_out = next_data_w;
    assign ctrl_out = next_ctrl_w;

endmodule

`default_nettype wire

// ===== rtl/common/usb3_async_fifo.sv =====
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

// ===== rtl/common/usb3_training.sv =====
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

// ===== rtl/common/usb3_lfps.sv =====
//==============================================================================
// Module Name  : usb3_lfps (usb3_lfps_tx and usb3_lfps_rx)
// Description  : USB3 Gen1 LFPS Polling generator and burst detectors.
//                - TX: 1 us LFPS burst every 10 us, approximately 25 MHz square
//                  wave, electrical idle between bursts; exit_active forces a
//                  continuous LFPS burst controlled by the LTSSM.
//                - RX: measures the low-going (non-idle) burst of the filtered
//                  transceiver electrical-idle signal, reports a Polling
//                  burst in 0.6..1.4 us, exposes U1 (>=300 ns) and U2/U3
//                  (>=80 us) exit/wakeup burst levels, and detects Warm Reset
//                  from continuous decode-error activity over 25 ms.
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_lfps_tx #(
    parameter int BURST_CYCLES  = 125,   // 1 us at 125 MHz
    parameter int REPEAT_CYCLES = 1250,  // 10 us at 125 MHz
    parameter int HALF_PERIOD   = 3      // ~20.8 MHz LFPS square wave
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        exit_active,
    input  wire        idle_req,
    output wire        tx_lfps,
    output wire        tx_idle,
    output wire [19:0] tx_pattern,
    output wire [15:0] tx_count
);
    logic [15:0] phase_q;
    logic [3:0]  half_q;
    logic        lfps_clk_q;
    logic [15:0] count_q;
    logic        poll_burst_w, burst_w;

    assign poll_burst_w = enable & (phase_q < BURST_CYCLES);
    assign burst_w      = exit_active | poll_burst_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            phase_q    <= 16'd0;
            half_q     <= 4'd0;
            lfps_clk_q <= 1'b0;
            count_q    <= 16'd0;
        end else if (!enable && !exit_active) begin
            phase_q    <= 16'd0;
            half_q     <= 4'd0;
            lfps_clk_q <= 1'b0;
            count_q    <= 16'd0;
        end else begin
            if (enable) begin
                // Count the start of each polling burst.
                if (phase_q == 16'd0) begin
                    count_q <= count_q + 16'd1;
                end
                if (phase_q == REPEAT_CYCLES - 1) begin
                    phase_q <= 16'd0;
                end else begin
                    phase_q <= phase_q + 16'd1;
                end
            end else begin
                phase_q <= 16'd0;
                count_q <= 16'd0;
            end

            // Free-running LFPS clock, rounded to an integer number of sys cycles.
            // HALF_PERIOD = 3 -> 24 ns high / 24 ns low (48 ns period, ~20.8 MHz).
            if (half_q == (HALF_PERIOD - 1)) begin
                half_q <= 4'd0;
                lfps_clk_q <= ~lfps_clk_q;
            end else begin
                half_q <= half_q + 4'd1;
            end
        end
    end

    assign tx_lfps    = burst_w;
    assign tx_idle    = exit_active ? 1'b0 :
                        enable      ? ~poll_burst_w : idle_req;
    assign tx_pattern = {20{lfps_clk_q}};
    assign tx_count   = count_q;

endmodule


module usb3_lfps_rx #(
    parameter int BURST_MIN = 75,   // 0.6 us at 125 MHz
    parameter int BURST_MAX = 185,  // 1.4 us + 10-cycle idle-filter stretch at 125 MHz
    // USB 3.2 Table 6-31: responder LFPS detection latency t11-t10 starts at
    // 300 ns for U1, U2, and U3 (80 us is the TX burst minimum t13-t11, NOT
    // the RX detect threshold!). Account for the 80 ns idle-filter stretch so
    // a 200 ns Ping.LFPS (<=320 ns stretched) never falsely triggers exit.
    parameter int U1_EXIT_MIN = 55, // 440 ns at 125 MHz
    parameter int U2_EXIT_MIN = 62, // 496 ns at 125 MHz
    parameter int PING_MIN = 5,     // 40 ns at 125 MHz
    parameter int PING_MAX = 25,    // 200 ns at 125 MHz
    parameter int RESET_DETECT_CYCLES = 3125000 // 25 ms at 125 MHz
) (
    input  wire clk,
    input  wire rst,
    input  wire rx_idle,
    input  wire rx_errors,
    output wire rx_polling,
    output wire rx_u1_exit,
    output wire rx_u2_exit,
    output wire rx_ping,
    output wire rx_reset
);
    logic        measure_q;
    logic [15:0] length_q;
    logic        detect_q;
    logic        ping_q;
    logic [23:0] reset_count_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            measure_q <= 1'b0;
            length_q  <= 16'd0;
            detect_q  <= 1'b0;
            ping_q    <= 1'b0;
            reset_count_q <= 24'd0;
        end else begin
            detect_q <= 1'b0;
            ping_q   <= 1'b0;
            if (!rx_idle && rx_errors) begin
                if (reset_count_q != 24'hFF_FFFF)
                    reset_count_q <= reset_count_q + 24'd1;
            end else begin
                reset_count_q <= 24'd0;
            end
            if (!measure_q) begin
                if (!rx_idle) begin
                    // A new active burst starts.
                    measure_q <= 1'b1;
                    length_q  <= 16'd1;
                end
            end else begin
                if (!rx_idle) begin
                    if (length_q != 16'hFFFF) begin
                        length_q <= length_q + 16'd1;
                    end
                end else begin
                    measure_q <= 1'b0;
                    if ((length_q >= BURST_MIN) && (length_q <= BURST_MAX)) begin
                        detect_q <= 1'b1;
                    end
                    if ((length_q >= PING_MIN) && (length_q <= PING_MAX)) begin
                        ping_q <= 1'b1;
                    end
                    length_q <= 16'd0;
                end
            end
        end
    end

    assign rx_polling = detect_q;
    assign rx_ping    = ping_q;
    assign rx_u1_exit = measure_q && (length_q >= U1_EXIT_MIN);
    assign rx_u2_exit = measure_q && (length_q >= U2_EXIT_MIN);
    assign rx_reset   = (reset_count_q >= RESET_DETECT_CYCLES);

endmodule

`default_nettype wire

// ===== rtl/common/usb3_ltssm.sv =====
//==============================================================================
// Module Name  : usb3_ltssm
// Description  : Simplified USB3 Gen1x1 device LTSSM:
//                Polling.LFPS -> Polling.RxEQ -> Polling.Active ->
//                Polling.Configuration -> Polling.Idle -> U0, plus Recovery,
//                U1/U2/U3, LPMA/PM_ENTRY entry, Ux LFPS exit/wakeup
//                handshake, remote wakeup, U2 Inactivity Timeout, Hot Reset,
//                Warm Reset, Loopback, Compliance, eSS.Inactive and automatic
//                retraining. Warm Reset is the only Compliance exit.
//                Loopback/Ux polling exits remain simplified.
//                Training-sequence requests are one-shot start pulses; the TS
//                unit is aborted in states that do not transmit training sets.
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_ltssm #(
    parameter int SYS_CLK_HZ   = 125_000_000,
    parameter int TIMER_SCALE  = 1,
    parameter bit GEN2_CAPABLE = 1'b0
) (
    input  wire        clk,
    input  wire        rst,

    // Transceiver / PIPE training status.
    input  wire [15:0] lfps_tx_count,
    input  wire        lfps_rx_polling,
    input  wire        lfps_rx_u1_exit,
    input  wire        lfps_rx_u2_exit,
    input  wire        rx_idle,
    input  wire        lfps_rx_ping,
    input  wire        lfps_rx_reset,
    input  wire        lfps_tx_burst,
    input  wire        ts_active,
    input  wire        ts_tx_done,
    input  wire        ts_rx_ts1,
    input  wire        ts_rx_ts1_inv,
    input  wire        ts_rx_ts2,
    input  wire [7:0]  ts_rx_ts2_link_cfg,
    input  wire        idle_handshake_done,
    input  wire        phy_ready,
    // SuperSpeedPlus (Gen 2) Polling handshake inputs (tie 0 for Gen 1 only).
    input  wire        ssp_done,
    input  wire        ssp_fallback,
    input  wire        ssp_fail,
    input  wire        ssp_gen2,

    // Link layer.
    input  wire        directed_recovery,
    input  wire        link_activity,
    input  wire        lgo_u1,
    input  wire        lgo_u2,
    input  wire        lgo_u3,
    input  wire        lpma,
    input  wire        tx_pending,
    input  wire [7:0]  u2_timeout,
    input  wire        directed_loopback,
    input  wire        loopback_capable,
    input  wire        remote_wakeup_req,

    // Transmitter control.
    output wire        lfps_tx_polling,
    output wire        lfps_tx_exit,
    output wire        lfps_tx_idle,
    output wire        serdes_rx_align,
    output wire        ts_tx_tseq,
    output wire        ts_abort,
    output wire        ts_start_tseq,
    output wire        ts_start_ts1,
    output wire        ts_start_ts2,
    output wire        ts_tx_ts2_reset,
    output wire        ts_tx_ts2_loopback,
    output wire        ts_tx_ts2_scrambling,
    output wire        idle_handshake,

    // Link interface gating and status.
    output wire        tx_ready,
    output wire        rx_ready,
    output wire        u0,
    output wire        recovery,
    output wire        polling_idle,
    output wire        ess_inactive,
    output wire        hot_reset,
    output wire        loopback,
    output wire        compliance,
    output wire [15:0] compliance_ping_count,
    output wire        u1,
    output wire        u2,
    output wire        u3,
    output wire        rx_polarity,
    output wire        warm_reset,
    output wire        link_reset,
    output wire        ssp_polling,
    output wire        gen2_active,
    output wire        rx_keep,
    output wire [4:0]  state,
    // Allow one bounded re-handshake if the peer is still training.
    input  wire        rec_ts2_retry = 1'b1,
    input  wire        rx_stream_active = 1'b0
);
    localparam logic [4:0] ST_POLL_ENTRY  = 5'd0;
    localparam logic [4:0] ST_POLL_LFPS   = 5'd1;
    localparam logic [4:0] ST_POLL_RXEQ   = 5'd2;
    localparam logic [4:0] ST_POLL_ACTIVE = 5'd3;
    localparam logic [4:0] ST_POLL_CONFIG = 5'd4;
    localparam logic [4:0] ST_POLL_IDLE   = 5'd5;
    localparam logic [4:0] ST_U0          = 5'd6;
    localparam logic [4:0] ST_REC_ACTIVE  = 5'd7;
    localparam logic [4:0] ST_REC_CONFIG  = 5'd8;
    localparam logic [4:0] ST_REC_IDLE    = 5'd9;
    localparam logic [4:0] ST_ESS_INACTIVE = 5'd10;
    localparam logic [4:0] ST_U1          = 5'd11;
    localparam logic [4:0] ST_U2          = 5'd12;
    localparam logic [4:0] ST_U3          = 5'd13;
    localparam logic [4:0] ST_HOT_RESET_ACTIVE = 5'd14;
    localparam logic [4:0] ST_HOT_RESET_EXIT   = 5'd15;
    localparam logic [4:0] ST_LOOPBACK    = 5'd16;
    localparam logic [4:0] ST_COMPLIANCE  = 5'd17;
    localparam logic [4:0] ST_WARM_RESET  = 5'd18;

    localparam logic [1:0] TS_MODE_TSEQ = 2'd0;
    localparam logic [1:0] TS_MODE_TS1  = 2'd1;
    localparam logic [1:0] TS_MODE_TS2  = 2'd2;

    localparam int T_360MS = ((SYS_CLK_HZ / 1000) * 360) / TIMER_SCALE;
    // Divide before multiplying to prevent 32-bit signed integer overflow
    // (e.g. 125_000_000 * 900 or * 256 overflows signed 32-bit int!).
    localparam int T_12MS  = ((SYS_CLK_HZ / 1000) * 12) / TIMER_SCALE;
    localparam int T_6MS   = ((SYS_CLK_HZ / 1000) * 6)  / TIMER_SCALE;
    localparam int T_2MS   = ((SYS_CLK_HZ / 1000) * 2)  / TIMER_SCALE;
    localparam int T_1MS   = (SYS_CLK_HZ / 1000)        / TIMER_SCALE;
    localparam int T_8US_RAW = ((SYS_CLK_HZ / 1000000) * 8) / TIMER_SCALE;
    localparam int T_8US   = (T_8US_RAW < 1) ? 1 : T_8US_RAW;
    localparam int T_10MS  = ((SYS_CLK_HZ / 1000) * 10) / TIMER_SCALE;
    localparam int T_100MS = ((SYS_CLK_HZ / 1000) * 100) / TIMER_SCALE;
    localparam int T_200MS = ((SYS_CLK_HZ / 1000) * 200) / TIMER_SCALE;
    localparam int T_U1_EXIT_RAW = ((SYS_CLK_HZ / 1000000) * 750 / 1000) / TIMER_SCALE;
    localparam int T_U2_EXIT_RAW = ((SYS_CLK_HZ / 1000000) * 100) / TIMER_SCALE;
    localparam int T_U3_WAKE_RAW = (SYS_CLK_HZ / 1000) / TIMER_SCALE;
    localparam int T_U1_RES_RAW  = ((SYS_CLK_HZ / 1000000) * 3) / TIMER_SCALE;
    localparam int T_U1_EXIT = (T_U1_EXIT_RAW < 1) ? 1 : T_U1_EXIT_RAW;
    localparam int T_U2_EXIT = (T_U2_EXIT_RAW < 1) ? 1 : T_U2_EXIT_RAW;
    localparam int T_U3_WAKE = (T_U3_WAKE_RAW < 1) ? 1 : T_U3_WAKE_RAW;
    localparam int T_U1_RES  = (T_U1_RES_RAW  < 1) ? 1 : T_U1_RES_RAW;
    localparam int T_256US_RAW = ((SYS_CLK_HZ / 1000000) * 256) / TIMER_SCALE;
    localparam int T_256US = (T_256US_RAW < 1) ? 1 : T_256US_RAW;
    localparam int T_HR_DELAY_RAW = 256 / TIMER_SCALE;
    localparam int T_HR_DELAY = (T_HR_DELAY_RAW < 16) ? 16 : T_HR_DELAY_RAW;

    logic [4:0]  state_q, state_d;
    logic [31:0] timer_q, timer_d;
    logic        start_req_q, start_req_d;
    logic [1:0]  start_mode_q, start_mode_d;
    logic        lfps_rx_seen_q, lfps_rx_seen_d;
    logic [15:0] lfps_target_q, lfps_target_d;
    logic        rx_ts_seen_q, rx_ts_seen_d;
    logic        rx_ts2_seen_q, rx_ts2_seen_d;
    logic        ts2_after_q, ts2_after_d;
    logic        rec_retried_q;
    logic [2:0] late_ts2_count_q;
    logic        lb_seen_q, lb_seen_d;
    logic        hr_seen_q, hr_seen_d;
    // Each Gen 2 indication represents eight consecutive TS2s. Ignore the
    // expected in-flight tail, then require eight more indications during
    // clocks 128..255 of Idle. Never retry after receiving SDS or on silence.
    wire late_ts2_w = gen2_active && rec_ts2_retry && !rec_retried_q &&
                      state_q == ST_REC_IDLE && timer_q[31:7] == 25'd1 &&
                      !rx_stream_active && ts_rx_ts2 && !ts_rx_ts2_link_cfg[2] &&
                      !ts_rx_ts2_link_cfg[0];
    wire retry_config_w = late_ts2_w && (&late_ts2_count_q);
    logic        wakeup_q, wakeup_d;
    logic        lfps_ok_q, lfps_ok_d;
    logic        hr_rx_clear_q, hr_rx_clear_d;
    logic [1:0]  pm_acc_kind_q, pm_acc_kind_d;
    logic [31:0] pm_timer_q, pm_timer_d;
    logic        hs_active_q, hs_active_d;
    logic [1:0]  hs_mode_q, hs_mode_d;
    logic        hs_init_q, hs_init_d;
    logic        hs_rx_seen_q, hs_rx_seen_d;
    logic        ux_idle_seen_q, ux_idle_seen_d;
    logic [31:0] hs_timer_q, hs_timer_d;
    logic        hs_burst_hit_q;
    logic        hs_to_hit_q;
    logic [31:0] u1_res_timer_q, u1_res_timer_d;
    logic        u3_retry_wait_q, u3_retry_wait_d;
    logic [31:0] u3_retry_timer_q, u3_retry_timer_d;
    logic [31:0] u2_tick_timer_q, u2_tick_timer_d;
    logic [7:0]  u2_cnt_q, u2_cnt_d;
    logic        hr_tx_reset_q, hr_tx_reset_d;
    logic [15:0] hr_cnt_q, hr_cnt_d;
    logic        hr_tx_after_q, hr_tx_after_d;
    logic [15:0] compliance_ping_count_q;
    logic        rx_polarity_q, rx_polarity_d;
    logic        rx_ts1_inv_seen_q, rx_ts1_inv_seen_d;
    logic        wr_seen_q, wr_seen_d;
    logic        lb_pending_q, lb_pending_d;
    logic        loopback_master_q, loopback_master_d;
    wire [31:0] hs_burst_len_w = (hs_mode_q == 2'd1) ? T_U1_EXIT :
                                 (hs_mode_q == 2'd2) ? T_U2_EXIT : T_U3_WAKE;
    wire [31:0] hs_to_len_w    = (hs_mode_q == 2'd3) ? T_10MS : T_2MS;
    wire        hs_success_w   = hs_active_q && hs_rx_seen_q && hs_burst_hit_q;
    wire        hs_timeout_w   = hs_active_q && hs_to_hit_q;

    logic        timeout_raw_w;
    logic        timeout_q;
    wire         timeout_w = timeout_q;
    logic        gen2_latched_q, gen2_latched_d;
    logic        gen2_active_q;

    // Timer limits for the active state.
    always_comb begin
        case (state_q)
            ST_POLL_LFPS:    timeout_raw_w = (timer_q >= T_360MS);
            ST_POLL_RXEQ:    timeout_raw_w = (timer_q >= T_12MS);
            ST_POLL_ACTIVE:  timeout_raw_w = (timer_q >= T_12MS);
            ST_POLL_CONFIG:  timeout_raw_w = (timer_q >= T_12MS);
            ST_POLL_IDLE:    timeout_raw_w = (timer_q >= T_2MS);
            ST_U0:           timeout_raw_w = (timer_q >= T_1MS);
            ST_REC_ACTIVE:   timeout_raw_w = (timer_q >= T_12MS);
            ST_REC_CONFIG:   timeout_raw_w = (timer_q >= T_6MS);
            ST_REC_IDLE:     timeout_raw_w = (timer_q >= T_2MS);
            ST_ESS_INACTIVE: timeout_raw_w = (timer_q >= T_12MS);
            ST_HOT_RESET_ACTIVE: timeout_raw_w = (timer_q >= T_12MS);
            ST_HOT_RESET_EXIT:   timeout_raw_w = (timer_q >= T_2MS);
            ST_WARM_RESET:       timeout_raw_w = (timer_q >= T_200MS);
            default:         timeout_raw_w = 1'b0;
        endcase
    end

    // Training-sequence generator control.
    // Accept a start both when idle and on the final cycle of the previous
    // burst (ts_tx_done) so consecutive TS1/TS2 bursts have no 1-cycle gap.
    // Restrict ts_tx_done chaining to the training states that actually issue
    // back-to-back bursts (breaks false combinational path from U1/U2/U3 FSM).
    wire chain_state_w = (state_q == ST_POLL_RXEQ) |
                         (state_q == ST_POLL_ACTIVE) |
                         (state_q == ST_POLL_CONFIG) |
                         (state_q == ST_REC_ACTIVE) |
                         (state_q == ST_REC_CONFIG) |
                         (state_q == ST_HOT_RESET_ACTIVE);
    wire chain_ts1_w = chain_state_w & ts_tx_done &
                       ((state_q == ST_POLL_RXEQ) |
                        ((state_q == ST_POLL_ACTIVE) & ~(rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2)) |
                        ((state_q == ST_REC_ACTIVE)  & ~(rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2)));
    wire chain_ts2_w = chain_state_w & ts_tx_done &
                       (((state_q == ST_POLL_ACTIVE) & (rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2)) |
                        ((state_q == ST_POLL_CONFIG) & ~ts2_after_q) |
                        ((state_q == ST_REC_ACTIVE)  & (rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2)) |
                         ((state_q == ST_REC_CONFIG)  & ~ts2_after_q) |
                        ((state_q == ST_HOT_RESET_ACTIVE) & ~hr_tx_after_q));
    wire chain_any_w = chain_ts1_w | chain_ts2_w;

    assign ts_start_tseq = start_req_q & ~ts_active & (start_mode_q == TS_MODE_TSEQ);
    assign ts_start_ts1  = (start_req_q & ~ts_active & (start_mode_q == TS_MODE_TS1)) | chain_ts1_w;
    assign ts_start_ts2  = (start_req_q & ~ts_active & (start_mode_q == TS_MODE_TS2)) | chain_ts2_w;

    // Abort a training burst when the LTSSM is not in a training-sequence state.
    assign ts_abort = (state_q == ST_POLL_ENTRY) |
                      (state_q == ST_POLL_LFPS)  |
                      (state_q == ST_POLL_IDLE)  |
                      (state_q == ST_U0)         |
                      (state_q == ST_REC_IDLE)   |
                      (state_q == ST_ESS_INACTIVE) |
                      (state_q == ST_U1) |
                      (state_q == ST_U2) |
                      (state_q == ST_U3) |
                      (state_q == ST_LOOPBACK) |
                      (state_q == ST_COMPLIANCE) |
                      (state_q == ST_WARM_RESET);

    // Next-state, timer and flag logic.
    always_comb begin
        state_d         = state_q;
        timer_d         = (timer_q == 32'hFFFF_FFFF) ? timer_q : timer_q + 32'd1;
        start_req_d     = start_req_q;
        start_mode_d    = start_mode_q;
        lfps_rx_seen_d  = lfps_rx_seen_q;
        lfps_target_d   = lfps_target_q;
        rx_ts_seen_d    = rx_ts_seen_q;
        rx_ts2_seen_d   = rx_ts2_seen_q;
        ts2_after_d     = ts2_after_q;
        wakeup_d        = wakeup_q;
        lfps_ok_d       = lfps_ok_q;
        lb_seen_d       = lb_seen_q;
        hr_seen_d       = hr_seen_q;
        hr_rx_clear_d   = hr_rx_clear_q;
        pm_acc_kind_d   = pm_acc_kind_q;
        pm_timer_d      = pm_timer_q;
        hs_active_d     = hs_active_q;
        hs_mode_d       = hs_mode_q;
        hs_init_d       = hs_init_q;
        hs_rx_seen_d    = hs_rx_seen_q;
        ux_idle_seen_d  = ux_idle_seen_q;
        hs_timer_d      = hs_timer_q;
        u1_res_timer_d  = u1_res_timer_q;
        u3_retry_wait_d = u3_retry_wait_q;
        u3_retry_timer_d = u3_retry_timer_q;
        u2_tick_timer_d = u2_tick_timer_q;
        u2_cnt_d        = u2_cnt_q;
        hr_tx_reset_d   = hr_tx_reset_q;
        hr_cnt_d        = hr_cnt_q;
        hr_tx_after_d   = hr_tx_after_q;
        lb_pending_d    = lb_pending_q;
        loopback_master_d = loopback_master_q;
        rx_polarity_d = rx_polarity_q;
        rx_ts1_inv_seen_d = rx_ts1_inv_seen_q;
        wr_seen_d = wr_seen_q;
        gen2_latched_d = gen2_latched_q;

        // A requested burst is accepted by the training generator on the cycle
        // where the generator is idle and the start pulse is high.
        if (start_req_q && !ts_active) begin
            start_req_d = 1'b0;
        end

        if (state_q == ST_U0 && link_activity) begin
            timer_d = 32'd0;
        end

        case (state_q)
            ST_POLL_ENTRY: begin
                timer_d        = 32'd0;
                start_req_d    = 1'b0;
                lfps_rx_seen_d = 1'b0;
                lfps_target_d  = 16'd0;
                rx_ts_seen_d   = 1'b0;
                rx_ts2_seen_d  = 1'b0;
                ts2_after_d    = 1'b0;
                rx_ts1_inv_seen_d = 1'b0;
                wr_seen_d      = 1'b0;
                gen2_latched_d = 1'b0;
                if (phy_ready) begin
                    state_d = ST_POLL_LFPS;
                end
            end

            ST_POLL_LFPS: begin
                if (GEN2_CAPABLE) begin
                    if (ssp_done) begin
                        gen2_latched_d = ssp_gen2;
                        state_d        = ST_POLL_RXEQ;
                        timer_d        = 32'd0;
                        start_req_d    = 1'b1;
                        start_mode_d   = TS_MODE_TSEQ;
                        lfps_ok_d      = 1'b1;
                        lfps_rx_seen_d = 1'b0;
                        lfps_target_d  = 16'd0;
                    end else if (ssp_fallback) begin
                        gen2_latched_d = 1'b0;
                        if (!lfps_rx_seen_q) begin
                            lfps_rx_seen_d = 1'b1;
                            lfps_target_d  = lfps_tx_count + 16'd4;
                        end
                        if (lfps_rx_seen_q && (lfps_target_q != 0) &&
                            (lfps_tx_count >= lfps_target_q) && !lfps_tx_burst) begin
                            state_d        = ST_POLL_RXEQ;
                            timer_d        = 32'd0;
                            start_req_d    = 1'b1;
                            start_mode_d   = TS_MODE_TSEQ;
                            lfps_ok_d      = 1'b1;
                            lfps_rx_seen_d = 1'b0;
                            lfps_target_d  = 16'd0;
                        end
                    end else if (ssp_fail || timeout_w) begin
                        // Do not trap in Compliance on SSP LBPM mismatch/timeout;
                        // retry Polling cleanly (Compliance only on 360ms LFPS timeout
                        // before any handshake).
                        gen2_latched_d = 1'b0;
                        state_d        = (ssp_fail || lfps_ok_q) ? ST_POLL_ENTRY : ST_COMPLIANCE;
                        timer_d        = 32'd0;
                        start_req_d    = 1'b0;
                    end
                end else begin
                    if (lfps_rx_polling) begin
                        lfps_rx_seen_d = 1'b1;
                    end
                    if (lfps_rx_seen_q && (lfps_tx_count >= 16) && (lfps_target_q == 0)) begin
                        lfps_target_d = lfps_tx_count + 16'd4;
                    end
                    if ((lfps_target_q != 0) &&
                        (lfps_tx_count >= lfps_target_q) &&
                        !lfps_tx_burst) begin
                        state_d        = ST_POLL_RXEQ;
                        timer_d        = 32'd0;
                        start_req_d    = 1'b1;
                        start_mode_d   = TS_MODE_TSEQ;
                        lfps_ok_d      = 1'b1;
                        lfps_rx_seen_d = 1'b0;
                        lfps_target_d  = 16'd0;
                    end else if (timeout_w) begin
                        state_d     = lfps_ok_q ? ST_POLL_ENTRY : ST_COMPLIANCE;
                        timer_d     = 32'd0;
                        start_req_d = 1'b0;
                    end
                end
            end

            ST_POLL_RXEQ: begin
                if (ts_tx_done) begin
                    state_d       = ST_POLL_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS1;
                    rx_ts_seen_d  = 1'b0;
                    rx_ts2_seen_d = 1'b0;
                end else if (timeout_w) begin
                    state_d     = ST_POLL_ENTRY;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_POLL_ACTIVE: begin
                lb_seen_d     = 1'b0;
                hr_seen_d     = 1'b0;
                hr_rx_clear_d = 1'b0;
                if (ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2) begin
                    rx_ts_seen_d = 1'b1;
                end
                if (ts_rx_ts1_inv)
                    rx_ts1_inv_seen_d = 1'b1;
                if (ts_tx_done) begin
                    if (rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2) begin
                        if (rx_ts1_inv_seen_q | ts_rx_ts1_inv)
                            rx_polarity_d = ~rx_polarity_q;
                        rx_ts1_inv_seen_d = 1'b0;
                        state_d       = ST_POLL_CONFIG;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS2;
                        rx_ts2_seen_d = 1'b0;
                        ts2_after_d   = 1'b0;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS1;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_POLL_ENTRY;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_POLL_CONFIG: begin
                if (ts_rx_ts2) begin
                    rx_ts2_seen_d = 1'b1;
                    if (ts_rx_ts2_link_cfg[2]) lb_seen_d = 1'b1;
                    if (ts_rx_ts2_link_cfg[0]) hr_seen_d = 1'b1;
                end
                if (ts_tx_done) begin
                    if (ts2_after_q) begin
                        state_d       = ST_POLL_IDLE;
                        timer_d       = 32'd0;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        ts2_after_d   = 1'b0;
                    end else if (rx_ts2_seen_q | ts_rx_ts2) begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                        ts2_after_d  = 1'b1;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_POLL_ENTRY;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_POLL_IDLE: begin
                if (lb_seen_q | (ts_rx_ts2 & ts_rx_ts2_link_cfg[2])) begin
                    state_d = ST_LOOPBACK;
                    timer_d = 32'd0;
                    loopback_master_d = 1'b0;
                end else if (hr_seen_q | (ts_rx_ts2 & ts_rx_ts2_link_cfg[0])) begin
                    state_d       = ST_HOT_RESET_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS2;
                    hr_seen_d     = 1'b1;
                    hr_rx_clear_d = 1'b0;
                end else if (idle_handshake_done) begin
                    state_d = ST_U0;
                    timer_d = 32'd0;
                end else if (timeout_w) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end
            end

            ST_U0: begin
                lb_pending_d = 1'b0;
                if (pm_acc_kind_q == 2'd0) begin
                    if (lgo_u3) begin
                        pm_acc_kind_d = 2'd3;
                        pm_timer_d    = 32'd0;
                    end else if (lgo_u2) begin
                        pm_acc_kind_d = 2'd2;
                        pm_timer_d    = 32'd0;
                    end else if (lgo_u1) begin
                        pm_acc_kind_d = 2'd1;
                        pm_timer_d    = 32'd0;
                    end
                end else begin
                    if (pm_timer_q != 32'hFFFF_FFFF)
                        pm_timer_d = pm_timer_q + 32'd1;
                    if (lpma || (pm_timer_q >= T_8US)) begin
                        if (pm_acc_kind_q == 2'd1)
                            state_d = ST_U1;
                        else if (pm_acc_kind_q == 2'd2)
                            state_d = ST_U2;
                        else
                            state_d = ST_U3;
                        timer_d       = 32'd0;
                        wakeup_d      = 1'b0;
                        pm_acc_kind_d = 2'd0;
                        pm_timer_d    = 32'd0;
                    end else if (ts_rx_ts1 || ts_rx_ts1_inv) begin
                        // LAU was corrupted: recover before PM_ENTRY_TIMER.
                        state_d       = ST_REC_ACTIVE;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS1;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        pm_acc_kind_d = 2'd0;
                        pm_timer_d    = 32'd0;
                    end
                end
                if (pm_acc_kind_q == 2'd0) begin
                if (lgo_u3 || lgo_u2 || lgo_u1) begin
                    // Wait for LPMA or PM_ENTRY_TIMER before entering Ux.
                end else if (directed_loopback && loopback_capable) begin
                    lb_pending_d  = 1'b1;
                    state_d       = ST_REC_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS1;
                    rx_ts_seen_d  = 1'b0;
                    rx_ts2_seen_d = 1'b0;
                end else if (ts_rx_ts2 & ts_rx_ts2_link_cfg[2]) begin
                    state_d = ST_LOOPBACK;
                    timer_d = 32'd0;
                    loopback_master_d = 1'b0;
                end else if (ts_rx_ts2 & ts_rx_ts2_link_cfg[0]) begin
                    state_d       = ST_HOT_RESET_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS2;
                    hr_seen_d     = 1'b1;
                    hr_rx_clear_d = 1'b0;
                end else if (directed_recovery | ts_rx_ts1 | (timeout_w & ~link_activity)) begin
                    state_d       = ST_REC_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS1;
                    rx_ts_seen_d  = 1'b0;
                    rx_ts2_seen_d = 1'b0;
                end
                end
            end

            ST_U1: begin
                if (rx_idle)
                    ux_idle_seen_d = 1'b1;
                if (u1_res_timer_q != 32'hFFFF_FFFF)
                    u1_res_timer_d = u1_res_timer_q + 32'd1;
                if (hs_active_q) begin
                    if (hs_init_q && !hs_rx_seen_q && ux_idle_seen_q && lfps_rx_u1_exit) begin
                        hs_rx_seen_d = 1'b1;
                        hs_timer_d   = 32'd0;
                    end else if (hs_timer_q != 32'hFFFF_FFFF)
                        hs_timer_d = hs_timer_q + 32'd1;
                    if (hs_success_w) begin
                        state_d       = ST_REC_ACTIVE;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS1;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        hs_active_d   = 1'b0;
                        hs_timer_d    = 32'd0;
                    end else if (hs_timeout_w) begin
                        state_d     = ST_ESS_INACTIVE;
                        timer_d     = 32'd0;
                        hs_active_d = 1'b0;
                        hs_timer_d  = 32'd0;
                    end
                end else if (ux_idle_seen_q && lfps_rx_u1_exit) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd1;
                    hs_init_d    = 1'b0;
                    hs_rx_seen_d = 1'b1;
                    hs_timer_d   = 32'd0;
                end else if ((tx_pending || remote_wakeup_req) &&
                             (u1_res_timer_q >= T_U1_RES)) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd1;
                    hs_init_d    = 1'b1;
                    hs_rx_seen_d = 1'b0;
                    hs_timer_d   = 32'd0;
                end else if ((u2_timeout != 8'h00) &&
                             (u2_timeout != 8'hFF)) begin
                    if (u2_tick_timer_q >= T_256US) begin
                        u2_tick_timer_d = 32'd0;
                        if (u2_cnt_q != 8'hFF)
                            u2_cnt_d = u2_cnt_q + 8'd1;
                        if ((u2_cnt_q + 8'd1) >= u2_timeout) begin
                            state_d = ST_U2;
                            timer_d = 32'd0;
                        end
                    end else if (u2_tick_timer_q != 32'hFFFF_FFFF) begin
                        u2_tick_timer_d = u2_tick_timer_q + 32'd1;
                    end
                end
            end

            ST_U2: begin
                if (rx_idle)
                    ux_idle_seen_d = 1'b1;
                if (hs_active_q) begin
                    if (hs_init_q && ux_idle_seen_q && lfps_rx_u2_exit)
                        hs_rx_seen_d = 1'b1;
                    if (hs_timer_q != 32'hFFFF_FFFF)
                        hs_timer_d = hs_timer_q + 32'd1;
                    if (hs_success_w) begin
                        state_d       = ST_REC_ACTIVE;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS1;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        hs_active_d   = 1'b0;
                        hs_timer_d    = 32'd0;
                    end else if (hs_timeout_w) begin
                        state_d     = ST_ESS_INACTIVE;
                        timer_d     = 32'd0;
                        hs_active_d = 1'b0;
                        hs_timer_d  = 32'd0;
                    end
                end else if (ux_idle_seen_q && lfps_rx_u2_exit) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd2;
                    hs_init_d    = 1'b0;
                    hs_rx_seen_d = 1'b1;
                    hs_timer_d   = 32'd0;
                end else if (tx_pending || remote_wakeup_req) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd2;
                    hs_init_d    = 1'b1;
                    hs_rx_seen_d = 1'b0;
                    hs_timer_d   = 32'd0;
                end
            end

            ST_U3: begin
                if (rx_idle)
                    ux_idle_seen_d = 1'b1;
                if (u3_retry_wait_q) begin
                    if (u3_retry_timer_q != 32'hFFFF_FFFF)
                        u3_retry_timer_d = u3_retry_timer_q + 32'd1;
                    if (u3_retry_timer_q >= T_100MS) begin
                        u3_retry_wait_d  = 1'b0;
                        u3_retry_timer_d = 32'd0;
                    end
                end
                if (hs_active_q) begin
                    if (hs_init_q && ux_idle_seen_q && lfps_rx_u2_exit)
                        hs_rx_seen_d = 1'b1;
                    if (hs_timer_q != 32'hFFFF_FFFF)
                        hs_timer_d = hs_timer_q + 32'd1;
                    if (hs_success_w) begin
                        state_d       = ST_REC_ACTIVE;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS1;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        hs_active_d   = 1'b0;
                        hs_timer_d    = 32'd0;
                        u3_retry_wait_d  = 1'b0;
                        u3_retry_timer_d = 32'd0;
                    end else if (hs_timeout_w) begin
                        hs_active_d      = 1'b0;
                        hs_timer_d       = 32'd0;
                        u3_retry_wait_d  = 1'b1;
                        u3_retry_timer_d = 32'd0;
                    end
                end else if (ux_idle_seen_q && lfps_rx_u2_exit) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd3;
                    hs_init_d    = 1'b0;
                    hs_rx_seen_d = 1'b1;
                    hs_timer_d   = 32'd0;
                end else if (remote_wakeup_req && !u3_retry_wait_q) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd3;
                    hs_init_d    = 1'b1;
                    hs_rx_seen_d = 1'b0;
                    hs_timer_d   = 32'd0;
                end
            end

            ST_REC_ACTIVE: begin
                lb_seen_d     = 1'b0;
                hr_seen_d     = 1'b0;
                hr_rx_clear_d = 1'b0;
                if (ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2) begin
                    rx_ts_seen_d = 1'b1;
                end
                if (ts_tx_done) begin
                    if (rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2) begin
                        state_d       = ST_REC_CONFIG;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS2;
                        rx_ts2_seen_d = 1'b0;
                        ts2_after_d   = 1'b0;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS1;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_ESS_INACTIVE;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_REC_CONFIG: begin
                if (ts_rx_ts2) begin
                    rx_ts2_seen_d = 1'b1;
                    if (ts_rx_ts2_link_cfg[2]) lb_seen_d = 1'b1;
                    if (ts_rx_ts2_link_cfg[0]) hr_seen_d = 1'b1;
                end
                if (ts_tx_done) begin
                    if (ts2_after_q) begin
                        state_d       = ST_REC_IDLE;
                        timer_d       = 32'd0;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        ts2_after_d   = 1'b0;
                    end else if (rx_ts2_seen_q | ts_rx_ts2) begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                        ts2_after_d  = 1'b1;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_ESS_INACTIVE;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_REC_IDLE: begin
                if (directed_loopback && loopback_capable) begin
                    state_d = ST_LOOPBACK;
                    timer_d = 32'd0;
                    loopback_master_d = 1'b1;
                    lb_pending_d = 1'b0;
                end else if (lb_seen_q | (ts_rx_ts2 & ts_rx_ts2_link_cfg[2])) begin
                    state_d = ST_LOOPBACK;
                    timer_d = 32'd0;
                    loopback_master_d = 1'b0;
                    lb_pending_d = 1'b0;
                end else if (hr_seen_q | (ts_rx_ts2 & ts_rx_ts2_link_cfg[0])) begin
                    state_d       = ST_HOT_RESET_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS2;
                    hr_seen_d     = 1'b1;
                    hr_rx_clear_d = 1'b0;
                end else if (idle_handshake_done) begin
                    state_d = ST_U0;
                    timer_d = 32'd0;
                end else if (ts_rx_ts1) begin
                    state_d       = ST_REC_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS1;
                    rx_ts_seen_d  = 1'b0;
                    rx_ts2_seen_d = 1'b0;
                end else if (retry_config_w && !timeout_w) begin
                    state_d       = ST_REC_CONFIG;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS2;
                    rx_ts2_seen_d = 1'b0;
                    ts2_after_d   = 1'b0;
                end else if (timeout_w) begin
                    state_d = ST_ESS_INACTIVE;
                    timer_d = 32'd0;
                end
            end

            ST_HOT_RESET_ACTIVE: begin
                if (ts_rx_ts2) begin
                    if (ts_rx_ts2_link_cfg[0]) begin
                        hr_seen_d = 1'b1;
                    end else if (hr_seen_q) begin
                        hr_rx_clear_d = 1'b1;
                    end
                end
                if (hr_cnt_q < T_HR_DELAY) begin
                    hr_cnt_d = hr_cnt_q + 16'd1;
                    if ((hr_cnt_q + 16'd1) >= T_HR_DELAY)
                        hr_tx_reset_d = 1'b0;
                end
                if (ts_tx_done) begin
                    if (hr_rx_clear_q && !hr_tx_reset_q)
                        hr_tx_after_d = 1'b1;
                    if (hr_tx_after_q) begin
                        state_d      = ST_HOT_RESET_EXIT;
                        timer_d      = 32'd0;
                        start_req_d  = 1'b0;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_ESS_INACTIVE;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_HOT_RESET_EXIT: begin
                if (idle_handshake_done) begin
                    state_d = ST_U0;
                    timer_d = 32'd0;
                end else if (timeout_w) begin
                    state_d = ST_ESS_INACTIVE;
                    timer_d = 32'd0;
                end
            end

            ST_LOOPBACK: begin
                if (hs_active_q) begin
                    if (hs_init_q && lfps_rx_u2_exit)
                        hs_rx_seen_d = 1'b1;
                    if (hs_timer_q != 32'hFFFF_FFFF)
                        hs_timer_d = hs_timer_q + 32'd1;
                    if (hs_success_w) begin
                        state_d     = ST_POLL_ENTRY;
                        timer_d     = 32'd0;
                        hs_active_d = 1'b0;
                        hs_timer_d  = 32'd0;
                    end else if (hs_timeout_w) begin
                        state_d     = ST_ESS_INACTIVE;
                        timer_d     = 32'd0;
                        hs_active_d = 1'b0;
                        hs_timer_d  = 32'd0;
                    end
                end else if (lfps_rx_polling) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end else if (loopback_master_q && !directed_loopback) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd2;
                    hs_init_d    = 1'b1;
                    hs_rx_seen_d = 1'b0;
                    hs_timer_d   = 32'd0;
                end else if (!loopback_master_q && lfps_rx_u2_exit) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd2;
                    hs_init_d    = 1'b0;
                    hs_rx_seen_d = 1'b1;
                    hs_timer_d   = 32'd0;
                end
            end

            ST_COMPLIANCE: begin
                // Compliance is only left by Warm Reset (6.9 / 7.5.5.2).
            end

            ST_WARM_RESET: begin
                lfps_ok_d = 1'b0;
                if (lfps_rx_reset)
                    wr_seen_d = 1'b1;
                if ((wr_seen_q | lfps_rx_reset) && !lfps_rx_reset) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end else if (timeout_w) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end
            end

            ST_ESS_INACTIVE: begin
                if (timeout_w) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end
            end

            default: begin
                state_d = ST_POLL_ENTRY;
                timer_d = 32'd0;
            end
        endcase

        if (state_q != ST_U0) begin
            pm_acc_kind_d = 2'd0;
            pm_timer_d    = 32'd0;
        end
        if (state_q != ST_U1)
            u1_res_timer_d = 32'd0;
        if (state_q != ST_U1 && state_q != ST_U2 && state_q != ST_U3 &&
            state_q != ST_LOOPBACK) begin
            hs_active_d = 1'b0;
            hs_timer_d  = 32'd0;
            ux_idle_seen_d = 1'b0;
        end else if (state_d != state_q) begin
            // Wait for electrical idle again if transitioning directly U1 -> U2.
            if (state_q == ST_U1 && state_d == ST_U2)
                ux_idle_seen_d = ux_idle_seen_q;
            else
                ux_idle_seen_d = 1'b0;
        end
        if (state_q != ST_U3) begin
            u3_retry_wait_d  = 1'b0;
            u3_retry_timer_d = 32'd0;
        end
        if (state_q != ST_U1) begin
            u2_tick_timer_d = 32'd0;
            u2_cnt_d        = 8'd0;
        end
        if ((state_q != ST_HOT_RESET_ACTIVE) &&
            (state_d == ST_HOT_RESET_ACTIVE)) begin
            hr_tx_reset_d = 1'b1;
            hr_cnt_d      = 16'd0;
            hr_tx_after_d = 1'b0;
        end
        if (state_d != ST_HOT_RESET_ACTIVE) begin
            hr_tx_reset_d = 1'b0;
            hr_cnt_d      = 16'd0;
            hr_tx_after_d = 1'b0;
            // The TS2 reset bit is sampled in Configuration, but consumed
            // in Idle. A one-cycle detection need not coincide with tx_done.
            if (state_d != ST_POLL_CONFIG && state_d != ST_POLL_IDLE &&
                state_d != ST_REC_CONFIG && state_d != ST_REC_IDLE)
                hr_seen_d = 1'b0;
            hr_rx_clear_d = 1'b0;
        end
        if (state_d != ST_U0 && state_d != ST_REC_ACTIVE &&
            state_d != ST_REC_CONFIG && state_d != ST_REC_IDLE)
            lb_pending_d = 1'b0;
        if (state_d != ST_LOOPBACK)
            loopback_master_d = 1'b0;
        // Warm Reset LFPS is detected in any state except Polling.Entry.
        if (lfps_rx_reset && (state_q != ST_POLL_ENTRY) &&
            (state_d != ST_POLL_ENTRY) && (state_d != ST_WARM_RESET)) begin
            state_d       = ST_WARM_RESET;
            timer_d       = 32'd0;
            start_req_d   = 1'b0;
            hs_active_d   = 1'b0;
            hs_timer_d    = 32'd0;
            lfps_ok_d     = 1'b0;
            wr_seen_d     = 1'b1;
            lb_pending_d  = 1'b0;
            loopback_master_d = 1'b0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst || state_q != ST_REC_IDLE || rx_stream_active)
            late_ts2_count_q <= 3'd0;
        else if (late_ts2_w && !(&late_ts2_count_q))
            late_ts2_count_q <= late_ts2_count_q + 1'b1;
        if (rst || !recovery) rec_retried_q <= 1'b0;
        else if (retry_config_w) rec_retried_q <= 1'b1;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q        <= ST_POLL_ENTRY;
            timer_q        <= 32'd0;
            start_req_q    <= 1'b0;
            start_mode_q   <= TS_MODE_TSEQ;
            lfps_rx_seen_q <= 1'b0;
            lfps_target_q  <= 16'd0;
            rx_ts_seen_q   <= 1'b0;
            rx_ts2_seen_q  <= 1'b0;
            ts2_after_q    <= 1'b0;
            wakeup_q       <= 1'b0;
            lfps_ok_q      <= 1'b0;
            lb_seen_q      <= 1'b0;
            hr_seen_q      <= 1'b0;
            hr_rx_clear_q  <= 1'b0;
            pm_acc_kind_q  <= 2'd0;
            pm_timer_q     <= 32'd0;
            hs_active_q    <= 1'b0;
            hs_mode_q      <= 2'd0;
            hs_init_q      <= 1'b0;
            hs_rx_seen_q   <= 1'b0;
            ux_idle_seen_q <= 1'b0;
            hs_timer_q     <= 32'd0;
            hs_burst_hit_q <= 1'b0;
            hs_to_hit_q    <= 1'b0;
            timeout_q      <= 1'b0;
            u1_res_timer_q <= 32'd0;
            u3_retry_wait_q <= 1'b0;
            u3_retry_timer_q <= 32'd0;
            u2_tick_timer_q <= 32'd0;
            u2_cnt_q        <= 8'd0;
            hr_tx_reset_q   <= 1'b0;
            hr_cnt_q        <= 16'd0;
            hr_tx_after_q   <= 1'b0;
            compliance_ping_count_q <= 16'd0;
            lb_pending_q    <= 1'b0;
            loopback_master_q <= 1'b0;
            rx_polarity_q   <= 1'b0;
            rx_ts1_inv_seen_q <= 1'b0;
            wr_seen_q <= 1'b0;
            gen2_latched_q <= 1'b0;
            gen2_active_q  <= 1'b0;
        end else begin
            state_q        <= state_d;
            timer_q        <= timer_d;
            // If ts_tx_done immediately chained the next burst into usb3_ts_gen,
            // clear start_req_q so it is not launched twice.
            start_req_q    <= chain_any_w ? 1'b0 : start_req_d;
            start_mode_q   <= start_mode_d;
            lfps_rx_seen_q <= lfps_rx_seen_d;
            lfps_target_q  <= lfps_target_d;
            rx_ts_seen_q   <= rx_ts_seen_d;
            rx_ts2_seen_q  <= rx_ts2_seen_d;
            ts2_after_q    <= ts2_after_d;
            wakeup_q       <= wakeup_d;
            lfps_ok_q      <= lfps_ok_d;
            lb_seen_q      <= lb_seen_d;
            hr_seen_q      <= hr_seen_d;
            hr_rx_clear_q  <= hr_rx_clear_d;
            pm_acc_kind_q  <= pm_acc_kind_d;
            pm_timer_q     <= pm_timer_d;
            hs_active_q    <= hs_active_d;
            hs_mode_q      <= hs_mode_d;
            hs_init_q      <= hs_init_d;
            hs_rx_seen_q   <= hs_rx_seen_d;
            ux_idle_seen_q <= ux_idle_seen_d;
            hs_timer_q     <= hs_timer_d;
            // Pipeline handshake timer comparisons (breaks 12-level critical path).
            // Require hs_active_d so a newly started handshake cannot see a stale hit.
            hs_burst_hit_q <= hs_active_q && hs_active_d && !hs_success_w && !hs_timeout_w &&
                              !((hs_mode_q == 2'd1) && hs_init_q && !hs_rx_seen_q) &&
                              (hs_timer_q >= hs_burst_len_w);
            hs_to_hit_q    <= hs_active_q && hs_active_d && !hs_success_w && !hs_timeout_w &&
                              (hs_timer_q >= hs_to_len_w);
            timeout_q      <= (state_d == state_q) &&
                              !((state_q == ST_U0) && link_activity) &&
                              timeout_raw_w;
            u1_res_timer_q <= u1_res_timer_d;
            u3_retry_wait_q <= u3_retry_wait_d;
            u3_retry_timer_q <= u3_retry_timer_d;
            u2_tick_timer_q <= u2_tick_timer_d;
            u2_cnt_q        <= u2_cnt_d;
            hr_tx_reset_q   <= hr_tx_reset_d;
            hr_cnt_q        <= hr_cnt_d;
            hr_tx_after_q   <= hr_tx_after_d;
            if (lfps_rx_ping && (state_q == ST_COMPLIANCE))
                compliance_ping_count_q <= compliance_ping_count_q + 16'd1;
            lb_pending_q      <= lb_pending_d;
            loopback_master_q <= loopback_master_d;
            rx_polarity_q   <= rx_polarity_d;
            rx_ts1_inv_seen_q <= rx_ts1_inv_seen_d;
            wr_seen_q <= wr_seen_d;
            gen2_latched_q <= gen2_latched_d;
            gen2_active_q  <= GEN2_CAPABLE && gen2_latched_d &&
                              (state_d != ST_POLL_ENTRY) && (state_d != ST_POLL_LFPS) &&
                              (state_d != ST_WARM_RESET);
        end
    end

    // State-derived outputs.
    assign ssp_polling            = GEN2_CAPABLE && (state_q == ST_POLL_LFPS);
    assign gen2_active            = gen2_active_q;
    assign rx_keep                = (state_q == ST_REC_IDLE);
    assign lfps_tx_polling        = (state_q == ST_POLL_LFPS) && (!GEN2_CAPABLE || ssp_fallback);
    assign lfps_tx_exit           = hs_active_q | (state_q == ST_WARM_RESET);
    assign lfps_tx_idle           = (state_q == ST_POLL_ENTRY) |
                                    (state_q == ST_ESS_INACTIVE) |
                                    (state_q == ST_U1) |
                                    (state_q == ST_U2) |
                                    (state_q == ST_U3);
    assign serdes_rx_align        = (state_q == ST_POLL_RXEQ) |
                                    (state_q == ST_POLL_ACTIVE) |
                                    (state_q == ST_POLL_CONFIG) |
                                    (state_q == ST_REC_ACTIVE) |
                                    (state_q == ST_REC_CONFIG) |
                                    (state_q == ST_HOT_RESET_ACTIVE);
    assign ts_tx_tseq             = (state_q == ST_POLL_RXEQ);
    assign idle_handshake         = (state_q == ST_POLL_IDLE) |
                                    (state_q == ST_REC_IDLE) |
                                    (state_q == ST_HOT_RESET_EXIT);
    assign tx_ready               = (state_q == ST_U0);
    assign rx_ready               = (state_q == ST_U0);
    assign u0                     = (state_q == ST_U0);
    assign recovery               = (state_q == ST_REC_ACTIVE) |
                                    (state_q == ST_REC_CONFIG) |
                                    (state_q == ST_REC_IDLE);
    assign polling_idle           = (state_q == ST_POLL_IDLE);
    assign ess_inactive           = (state_q == ST_ESS_INACTIVE);
    assign hot_reset              = (state_q == ST_HOT_RESET_ACTIVE) |
                                    (state_q == ST_HOT_RESET_EXIT);
    assign loopback               = (state_q == ST_LOOPBACK);
    assign compliance             = (state_q == ST_COMPLIANCE);
    assign warm_reset             = (state_q == ST_WARM_RESET);
    assign compliance_ping_count   = compliance_ping_count_q;
    assign u1                     = (state_q == ST_U1);
    assign u2                     = (state_q == ST_U2);
    assign u3                     = (state_q == ST_U3);
    assign rx_polarity            = rx_polarity_q;
    assign ts_tx_ts2_reset        = hr_tx_reset_q;
    assign ts_tx_ts2_loopback     =
        (lb_pending_q & ((state_q == ST_REC_CONFIG) |
                         (state_q == ST_REC_IDLE))) |
        (directed_loopback & loopback_capable &
         ((state_q == ST_POLL_CONFIG) | (state_q == ST_POLL_IDLE)));
    assign ts_tx_ts2_scrambling   = 1'b1;
    assign link_reset             = (state_q == ST_POLL_ENTRY) |
                                    (state_q == ST_POLL_LFPS) |
                                    (state_q == ST_POLL_RXEQ) |
                                    (state_q == ST_POLL_ACTIVE) |
                                    (state_q == ST_POLL_CONFIG) |
                                    (state_q == ST_POLL_IDLE) |
                                    (state_q == ST_ESS_INACTIVE) |
                                    (state_q == ST_HOT_RESET_ACTIVE) |
                                    (state_q == ST_HOT_RESET_EXIT) |
                                    (state_q == ST_LOOPBACK) |
                                    (state_q == ST_COMPLIANCE) |
                                    (state_q == ST_WARM_RESET);
    assign state                  = state_q;

endmodule

`default_nettype wire

// ===== rtl/common/usb3_idle_handshake.sv =====
//==============================================================================
// Module Name  : usb3_idle_handshake
// Description  : USB 3.2 7.5.4.10.2 Idle Symbol handshake.
//                Reports done when two consecutive Idle words (8 symbols) have
//                been received and four Idle words (16 symbols) have been sent
//                after the first received Idle word.
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_idle_handshake (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        rx_valid,
    input  wire [31:0] rx_data,
    input  wire [3:0]  rx_ctrl,
    input  wire        tx_idle_sent,
    output wire        done
);
    logic [1:0] rx_count_q;
    logic       rx_seen_q;
    logic [2:0] tx_count_q;
    logic       rx_idle_w;
    logic       rx_other_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            rx_count_q <= 2'd0;
            rx_seen_q  <= 1'b0;
            tx_count_q <= 3'd0;
        end else if (!enable) begin
            rx_count_q <= 2'd0;
            rx_seen_q  <= 1'b0;
            tx_count_q <= 3'd0;
        end else begin
            if (rx_idle_w) begin
                rx_seen_q <= 1'b1;
                if (rx_count_q != 2'd2) begin
                    rx_count_q <= rx_count_q + 2'd1;
                end
            end else if (rx_other_w) begin
                rx_count_q <= 2'd0;
            end

            if (rx_seen_q && tx_idle_sent && (tx_count_q != 3'd4)) begin
                tx_count_q <= tx_count_q + 3'd1;
            end
        end
    end

    assign rx_idle_w  = rx_valid & (rx_data == 32'h0000_0000) & (rx_ctrl == 4'b0000);
    assign rx_other_w = rx_valid & ((rx_data != 32'h0000_0000) | (rx_ctrl != 4'b0000));
    assign done       = enable & (rx_count_q == 2'd2) & (tx_count_q == 3'd4);

endmodule

`default_nettype wire

// ===== rtl/common/usb3_word_aligner.sv =====
//==============================================================================
// Module Name  : usb3_word_aligner
// Description  : Rotating RX word aligner.
//                FRAMING=0 aligns on COM during training; FRAMING=1 aligns
//                on the SHP/SDP/SLC framing markers after descrambling to
//                recover from a SKP-removal word-boundary shift.
//                It holds one 4-symbol word and outputs 4 symbols starting at
//                the current alignment. A new COM run start updates the
//                alignment for the following word, so a COM run that spans two
//                input words is aligned without dropping/reordering symbols.
//                The input stream is continuous (valid gaps are allowed).
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_word_aligner #(
    parameter bit FRAMING = 1'b0
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        in_valid,
    input  wire [31:0] in_data,
    input  wire [3:0]  in_ctrl,
    output wire        out_valid,
    output wire [31:0] out_data,
    output wire [3:0]  out_ctrl
);
    import usb3_pkg::*;

    logic        buf_valid_q;
    logic [31:0] buf_data_q;
    logic [3:0]  buf_ctrl_q;
    logic [1:0]  alignment_q;

    logic [3:0]  marker_w;
    logic [1:0]  first_marker_w;
    logic        prev_last_marker_w;
    logic        run_start_w;
    logic [1:0]  alignment_sel_w;
    logic [63:0] window_data_w;
    logic [7:0]  window_ctrl_w;
    logic [31:0] aligned_data_w;
    logic [3:0]  aligned_ctrl_w;

    always_comb begin
        for (int i = 0; i < 4; i = i + 1) begin
            if (FRAMING) begin
                marker_w[i] = in_ctrl[i] &&
                              ((in_data[8*i +: 8] == SYM_SHP) ||
                               (in_data[8*i +: 8] == SYM_SDP) ||
                               (in_data[8*i +: 8] == SYM_SLC));
            end else begin
                marker_w[i] = in_ctrl[i] && (in_data[8*i +: 8] == SYM_COM);
            end
        end
        if (marker_w[0]) begin
            first_marker_w = 2'd0;
        end else if (marker_w[1]) begin
            first_marker_w = 2'd1;
        end else if (marker_w[2]) begin
            first_marker_w = 2'd2;
        end else begin
            first_marker_w = 2'd3;
        end
    end

    assign prev_last_marker_w = buf_ctrl_q[3] &&
                                (FRAMING ?
                                 ((buf_data_q[31:24] == SYM_SHP) ||
                                  (buf_data_q[31:24] == SYM_SDP) ||
                                  (buf_data_q[31:24] == SYM_SLC)) :
                                 (buf_data_q[31:24] == SYM_COM));
    assign run_start_w        = enable && (|marker_w) && !prev_last_marker_w;
    // Apply an earlier alignment immediately so the new marker run is not
    // partially leaked into the current output word; apply a later alignment
    // on the next word so the current aligned word finishes intact.
    assign alignment_sel_w    = (run_start_w && (first_marker_w < alignment_q)) ?
                                first_marker_w : alignment_q;
    assign window_data_w      = {in_data, buf_data_q};
    assign window_ctrl_w      = {in_ctrl, buf_ctrl_q};
    assign out_valid          = buf_valid_q & in_valid;

    always_comb begin
        case (alignment_sel_w)
            2'd0: begin
                aligned_data_w = window_data_w[31:0];
                aligned_ctrl_w = window_ctrl_w[3:0];
            end
            2'd1: begin
                aligned_data_w = window_data_w[39:8];
                aligned_ctrl_w = window_ctrl_w[4:1];
            end
            2'd2: begin
                aligned_data_w = window_data_w[47:16];
                aligned_ctrl_w = window_ctrl_w[5:2];
            end
            default: begin
                aligned_data_w = window_data_w[55:24];
                aligned_ctrl_w = window_ctrl_w[6:3];
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            buf_valid_q <= 1'b0;
            buf_data_q  <= 32'h0000_0000;
            buf_ctrl_q  <= 4'b0000;
            alignment_q <= 2'd0;
        end else if (in_valid) begin
            if (run_start_w) begin
                alignment_q <= first_marker_w;
            end
            buf_data_q  <= in_data;
            buf_ctrl_q  <= in_ctrl;
            buf_valid_q <= 1'b1;
        end
    end

    assign out_data = aligned_data_w;
    assign out_ctrl = aligned_ctrl_w;

endmodule

`default_nettype wire

// ===== rtl/common/usb3_skp.sv =====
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

// ===== rtl/common/usb3_rx_idle_filter.sv =====
//==============================================================================
// Module Name  : usb3_rx_idle_filter
// Description  : Synchronizes the transceiver electrical-idle indication into
//                the sys clock and reports idle only after 10 consecutive idle
//                samples. This removes the 25 MHz LFPS toggling from the idle
//                status used by the LFPS burst detector and LTSSM.
// Clock Domain : sys (125 MHz) after a two-flop synchronizer.
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_rx_idle_filter #(
    parameter int IDLE_CYCLES = 10,
    parameter int ACTIVE_MIN  = 5    // 40 ns at 125 MHz: rejects 32 ns GTP OOB spikes
) (
    input  wire clk,
    input  wire rst,
    input  wire rx_elecidle,
    output wire rx_idle
);
    (* ASYNC_REG = "TRUE" *) logic rx_elecidle_s1_q;
    (* ASYNC_REG = "TRUE" *) logic rx_elecidle_s2_q;
    logic [3:0] idle_count_q;
    logic [3:0] active_count_q;
    logic       rx_idle_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            rx_elecidle_s1_q <= 1'b1;
            rx_elecidle_s2_q <= 1'b1;
            idle_count_q     <= IDLE_CYCLES[3:0];
            active_count_q   <= 4'd0;
            rx_idle_q        <= 1'b1;
        end else begin
            rx_elecidle_s1_q <= rx_elecidle;
            rx_elecidle_s2_q <= rx_elecidle_s1_q;

            if (rx_elecidle_s2_q) begin
                active_count_q <= 4'd0;
                if (idle_count_q != IDLE_CYCLES[3:0]) begin
                    idle_count_q <= idle_count_q + 4'd1;
                end
                if (idle_count_q >= (IDLE_CYCLES[3:0] - 4'd1)) begin
                    rx_idle_q <= 1'b1;
                end
            end else begin
                idle_count_q <= 4'd0;
                if (active_count_q != ACTIVE_MIN[3:0]) begin
                    active_count_q <= active_count_q + 4'd1;
                end
                if (active_count_q >= (ACTIVE_MIN[3:0] - 4'd1)) begin
                    rx_idle_q <= 1'b0;
                end
            end
        end
    end

    assign rx_idle = rx_idle_q;

endmodule

`default_nettype wire

// ===== rtl/gen2/usb3_ssp_lfps.sv =====
//==============================================================================
// Module Name  : usb3_ssp_lfps
// Description  : USB 3.2 SuperSpeedPlus (Gen 2x1) Polling LFPS signaling:
//                - usb3_ssp_scd_gen   : SCD1 (0010b) / SCD2 (1101b) & plain
//                                       Polling.LFPS burst generator.
//                - usb3_ssp_scd_chk   : SCD1 / SCD2 / plain Polling.LFPS
//                                       receiver using inter-burst period.
//                - usb3_ssp_lbpm_gen  : 8-bit LBPM PWM generator (tPWM=2.2us).
//                - usb3_ssp_lbpm_chk  : 8-bit LBPM PWM receiver.
//                - usb3_ssp_polling   : SuperSpeedPlus Polling FSM
//                                       (Polling.LFPS -> LFPSPlus -> SCD-End ->
//                                        PortMatch -> PortConfig -> Done /
//                                        SS-Fallback / Fail).
// Clock Domain : clk (sys_clk, 125 MHz).
// Reset Type   : rst, active-high synchronous.
// Latency      : Edge/pulse outputs are 1 cycle synchronous to clk.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_ssp_scd_gen #(
    parameter int SYS_CLK_HZ  = 125_000_000,
    parameter int TIMER_SCALE = 1
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire [1:0]  mode,      // 0=plain (10us), 1=SCD1 (0010b), 2=SCD2 (1101b)
    output wire        tx_lfps,
    output wire [15:0] count
);
    import usb3_pkg::*;

    localparam int BURST_CYC    = ((SYS_CLK_HZ / 1_000_000) / TIMER_SCALE < 2) ? 2 :
                                  ((SYS_CLK_HZ / 1_000_000) / TIMER_SCALE);
    localparam int REPEAT0_CYC  = ((SYS_CLK_HZ / 1_000_000) * 15 / (2 * TIMER_SCALE) < 4) ? 4 :
                                  ((SYS_CLK_HZ / 1_000_000) * 15 / (2 * TIMER_SCALE));
    localparam int REPEAT1_CYC  = ((SYS_CLK_HZ / 1_000_000) * 25 / (2 * TIMER_SCALE) < 8) ? 8 :
                                  ((SYS_CLK_HZ / 1_000_000) * 25 / (2 * TIMER_SCALE));
    localparam int REPEATN_CYC  = ((SYS_CLK_HZ / 1_000_000) * 10 / TIMER_SCALE < 6) ? 6 :
                                  ((SYS_CLK_HZ / 1_000_000) * 10 / TIMER_SCALE);

    logic [15:0] timer_q;
    logic [1:0]  bit_idx_q;
    logic [15:0] count_q;

    logic cur_bit_w;
    logic [15:0] repeat_cyc_w;

    always_comb begin
        if (mode == 2'd1) begin
            cur_bit_w    = SSP_SCD1[bit_idx_q];
            repeat_cyc_w = cur_bit_w ? 16'(REPEAT1_CYC) : 16'(REPEAT0_CYC);
        end else if (mode == 2'd2) begin
            cur_bit_w    = SSP_SCD2[bit_idx_q];
            repeat_cyc_w = cur_bit_w ? 16'(REPEAT1_CYC) : 16'(REPEAT0_CYC);
        end else begin
            cur_bit_w    = 1'b0;
            repeat_cyc_w = 16'(REPEATN_CYC);
        end
    end

    always_ff @(posedge clk) begin
        if (rst || !enable) begin
            timer_q   <= 16'd0;
            bit_idx_q <= 2'd0;
            count_q   <= 16'd0;
        end else begin
            if (timer_q >= repeat_cyc_w - 16'd1) begin
                timer_q   <= 16'd0;
                bit_idx_q <= bit_idx_q + 2'd1;
                if ((mode == 2'd0) || (bit_idx_q == 2'd3)) begin
                    if (count_q != 16'hFFFF) begin
                        count_q <= count_q + 16'd1;
                    end
                end
            end else begin
                timer_q <= timer_q + 16'd1;
            end
        end
    end

    assign tx_lfps = enable && (timer_q < 16'(BURST_CYC));
    assign count   = count_q;

endmodule


module usb3_ssp_scd_chk #(
    parameter int SYS_CLK_HZ  = 125_000_000,
    parameter int TIMER_SCALE = 1
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        clear,
    input  wire        burst_start_d,
    input  wire [23:0] period,
    output wire        scd1,
    output wire        scd2,
    output wire        plain
);
    import usb3_pkg::*;

    // Period windows (USB 3.2 Table 6-32): 0 = [6us, 9us], 1 = [11us, 14us],
    // guard band (9..11us) = plain Gen 1 Polling.LFPS.
    localparam int P_LO0 = ((SYS_CLK_HZ / 1_000_000) * 6  / TIMER_SCALE < 3) ? 3 :
                           ((SYS_CLK_HZ / 1_000_000) * 6  / TIMER_SCALE);
    localparam int P_HI0 = ((SYS_CLK_HZ / 1_000_000) * 9  / TIMER_SCALE < 5) ? 5 :
                           ((SYS_CLK_HZ / 1_000_000) * 9  / TIMER_SCALE);
    localparam int P_LO1 = ((SYS_CLK_HZ / 1_000_000) * 11 / TIMER_SCALE < 7) ? 7 :
                           ((SYS_CLK_HZ / 1_000_000) * 11 / TIMER_SCALE);
    localparam int P_HI1 = ((SYS_CLK_HZ / 1_000_000) * 14 / TIMER_SCALE < 9) ? 9 :
                           ((SYS_CLK_HZ / 1_000_000) * 14 / TIMER_SCALE);

    logic [3:0] bits_q;
    logic [2:0] valid_q;
    logic       scd1_q, scd2_q, plain_q;

    wire b0_w      = (period >= 24'(P_LO0)) && (period <= 24'(P_HI0));
    wire b1_w      = (period >= 24'(P_LO1)) && (period <= 24'(P_HI1));
    wire polling_w = (period >= 24'(P_LO0)) && (period <= 24'(P_HI1));
    wire [3:0] next_bits_w = {b1_w, bits_q[3:1]};

    always_ff @(posedge clk) begin
        if (rst || clear) begin
            bits_q  <= 4'd0;
            valid_q <= 3'd0;
            scd1_q  <= 1'b0;
            scd2_q  <= 1'b0;
            plain_q <= 1'b0;
        end else begin
            scd1_q  <= 1'b0;
            scd2_q  <= 1'b0;
            plain_q <= 1'b0;
            if (burst_start_d) begin
                if (b0_w || b1_w) begin
                    bits_q <= next_bits_w;
                    if (valid_q < 3'd4) begin
                        valid_q <= valid_q + 3'd1;
                    end
                    if (valid_q >= 3'd3) begin
                        scd1_q <= (next_bits_w == SSP_SCD1);
                        scd2_q <= (next_bits_w == SSP_SCD2);
                    end
                end else begin
                    valid_q <= 3'd0;
                    plain_q <= polling_w;
                end
            end
        end
    end

    assign scd1  = scd1_q;
    assign scd2  = scd2_q;
    assign plain = plain_q;

endmodule


module usb3_ssp_lbpm_gen #(
    parameter int SYS_CLK_HZ  = 125_000_000,
    parameter int TIMER_SCALE = 1
) (
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,
    input  wire [7:0] data,
    output wire       tx_lfps,
    output wire       sent,
    output wire [7:0] current
);
    // tPWM = 2.2 us; USB 3.2 Table 6-33:
    //   tLFPS-0 in [1/4, 1/3] tPWM -> target ~0.29 tPWM (0.64 us, centered in [0.50, 0.80] us)
    //   tLFPS-1 in [2/3, 3/4] tPWM -> target ~0.71 tPWM (1.56 us, centered in [1.33, 1.80] us)
    // delimiter = tPWM LFPS followed by tPWM EI.
    localparam int T_PWM = ((SYS_CLK_HZ / 100_000) * 22 / (100 * TIMER_SCALE) < 6) ? 6 :
                           ((SYS_CLK_HZ / 100_000) * 22 / (100 * TIMER_SCALE));
    localparam int T_0   = ((T_PWM * 29) / 100 < 2) ? 2 : ((T_PWM * 29) / 100);
    localparam int T_1   = ((T_PWM * 71) / 100 < 4) ? 4 : ((T_PWM * 71) / 100);

    logic [15:0] timer_q;
    logic [3:0]  index_q;   // 0 = delimiter, 1..8 = current[0..7]
    logic        phase_q;   // delimiter phase: 0 = LFPS, 1 = EI
    logic [7:0]  current_q;
    logic        sent_q;

    logic cur_bit_w;
    always_comb begin
        if ((index_q >= 4'd1) && (index_q <= 4'd8)) begin
            cur_bit_w = current_q[index_q - 4'd1];
        end else begin
            cur_bit_w = 1'b0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst || !enable) begin
            timer_q   <= 16'd0;
            index_q   <= 4'd0;
            phase_q   <= 1'b0;
            current_q <= data;
            sent_q    <= 1'b0;
        end else begin
            sent_q <= 1'b0;
            if (timer_q >= 16'(T_PWM - 1)) begin
                timer_q <= 16'd0;
                if (index_q == 4'd0) begin
                    phase_q <= ~phase_q;
                    if (phase_q) begin
                        index_q <= 4'd1;
                    end
                end else if (index_q == 4'd8) begin
                    index_q   <= 4'd0;
                    phase_q   <= 1'b0;
                    sent_q    <= 1'b1;
                    current_q <= data;
                end else begin
                    index_q <= index_q + 4'd1;
                end
            end else begin
                timer_q <= timer_q + 16'd1;
            end
        end
    end

    assign tx_lfps = !enable ? 1'b0 :
                     (index_q == 4'd0) ? (~phase_q) :
                     (timer_q < (cur_bit_w ? 16'(T_1) : 16'(T_0)));
    assign sent    = sent_q;
    assign current = current_q;

endmodule


module usb3_ssp_lbpm_chk #(
    parameter int SYS_CLK_HZ  = 125_000_000,
    parameter int TIMER_SCALE = 1
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        clear,
    input  wire        burst_end_d,
    input  wire [23:0] burst,
    input  wire [23:0] gap,
    output wire        received,
    output wire [7:0]  data
);
    localparam int T_PWM = ((SYS_CLK_HZ / 100_000) * 22 / (100 * TIMER_SCALE) < 6) ? 6 :
                           ((SYS_CLK_HZ / 100_000) * 22 / (100 * TIMER_SCALE));
    localparam int LO0   = ((T_PWM * 45)  / 220 < 1) ? 1 : ((T_PWM * 45)  / 220);
    localparam int HI0   = ((T_PWM * 85)  / 220) + 1;
    localparam int LO1   = ((T_PWM * 128) / 220 < HI0 + 1) ? (HI0 + 1) : ((T_PWM * 128) / 220);
    localparam int HI1   = ((T_PWM * 185) / 220) + 1;
    localparam int DELIM = ((T_PWM * 190) / 220 < HI1) ? HI1 : ((T_PWM * 190) / 220);
    localparam int GAP_MAX = 3 * T_PWM;

    logic       started_q;
    logic [3:0] count_q;
    logic [7:0] shift_q;
    logic       received_q;
    logic [7:0] data_q;

    wire is0_w = (burst >= 24'(LO0)) && (burst <= 24'(HI0));
    wire is1_w = (burst >= 24'(LO1)) && (burst <= 24'(HI1));
    wire isd_w = (burst >= 24'(DELIM));

    always_ff @(posedge clk) begin
        if (rst || clear) begin
            started_q  <= 1'b0;
            count_q    <= 4'd0;
            shift_q    <= 8'd0;
            received_q <= 1'b0;
            data_q     <= 8'd0;
        end else begin
            received_q <= 1'b0;
            if (gap > 24'(GAP_MAX)) begin
                started_q <= 1'b0;
                count_q   <= 4'd0;
            end
            if (burst_end_d) begin
                if (isd_w) begin
                    if (started_q && (count_q == 4'd8)) begin
                        received_q <= 1'b1;
                        data_q     <= shift_q;
                    end
                    started_q <= 1'b1;
                    count_q   <= 4'd0;
                end else if (started_q && (is0_w || is1_w) && (count_q != 4'd8)) begin
                    shift_q <= {is1_w, shift_q[7:1]};
                    count_q <= count_q + 4'd1;
                end else begin
                    started_q <= 1'b0;
                    count_q   <= 4'd0;
                end
            end
        end
    end

    assign received = received_q;
    assign data     = data_q;

endmodule


module usb3_ssp_polling #(
    parameter int SYS_CLK_HZ   = 125_000_000,
    parameter int TIMER_SCALE  = 1,
    parameter bit GEN2_CAPABLE = 1'b1
) (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       rx_idle,      // filtered RX electrical idle
    output wire       tx_active,    // 1 when SSPPolling drives TX LFPS/idle
    output wire       tx_lfps,      // 1 during LFPS burst, 0 during EI
    output wire       done,         // SSP handshake succeeded (check gen2)
    output wire       ss_fallback,  // partner is Gen 1 only
    output wire       fail,         // LBPM timeout
    output wire       gen2,         // negotiated Gen 2x1
    output wire [3:0] state
);
    localparam logic [3:0] ST_IDLE       = 4'd0;
    localparam logic [3:0] ST_POLL_LFPS  = 4'd1;
    localparam logic [3:0] ST_POLL_PLUS  = 4'd2;
    localparam logic [3:0] ST_SCD_END    = 4'd3;
    localparam logic [3:0] ST_PORT_MATCH = 4'd4;
    localparam logic [3:0] ST_PORT_CFG   = 4'd5;
    localparam logic [3:0] ST_DONE       = 4'd6;
    localparam logic [3:0] ST_FALLBACK   = 4'd7;
    localparam logic [3:0] ST_FAIL       = 4'd8;

    localparam int BURST_1US     = ((SYS_CLK_HZ / 1_000_000) / TIMER_SCALE < 2) ? 2 :
                                   ((SYS_CLK_HZ / 1_000_000) / TIMER_SCALE);
    localparam int SCD_END_CYC   = BURST_1US + 2 * (((SYS_CLK_HZ / 1_000_000) * 14 / TIMER_SCALE < 9) ? 9 :
                                                    ((SYS_CLK_HZ / 1_000_000) * 14 / TIMER_SCALE));
    localparam int LBPM_TIMEOUT  = ((SYS_CLK_HZ / 1000) * 12 / TIMER_SCALE < 64) ? 64 :
                                   ((SYS_CLK_HZ / 1000) * 12 / TIMER_SCALE);

    // Front-end burst/period/gap measurement on rx_idle.
    logic        idle_d_q;
    logic        start_d_q, end_d_q;
    logic [23:0] period_cnt_q, period_q;
    logic [23:0] burst_cnt_q, burst_q;
    logic [23:0] gap_cnt_q;

    wire burst_start_w = idle_d_q & ~rx_idle;
    wire burst_end_w   = ~idle_d_q & rx_idle;

    always_ff @(posedge clk) begin
        if (rst) begin
            idle_d_q     <= 1'b1;
            start_d_q    <= 1'b0;
            end_d_q      <= 1'b0;
            period_cnt_q <= 24'd0;
            period_q     <= 24'd0;
            burst_cnt_q  <= 24'd0;
            burst_q      <= 24'd0;
            gap_cnt_q    <= 24'd0;
        end else begin
            idle_d_q  <= rx_idle;
            start_d_q <= burst_start_w;
            end_d_q   <= burst_end_w;

            if (burst_start_w) begin
                period_q     <= period_cnt_q;
                period_cnt_q <= 24'd1;
            end else if (period_cnt_q != 24'hFFFFFF) begin
                period_cnt_q <= period_cnt_q + 24'd1;
            end

            if (burst_start_w) begin
                burst_cnt_q <= 24'd1;
            end else if (!rx_idle && (burst_cnt_q != 24'hFFFFFF)) begin
                burst_cnt_q <= burst_cnt_q + 24'd1;
            end
            if (burst_end_w) begin
                burst_q <= burst_cnt_q;
            end

            if (!rx_idle) begin
                gap_cnt_q <= 24'd0;
            end else if (gap_cnt_q != 24'hFFFFFF) begin
                gap_cnt_q <= gap_cnt_q + 24'd1;
            end
        end
    end

    logic [3:0]  state_q;
    logic        scd_rx_q;
    logic [15:0] scd_sent_ref_q;
    logic [4:0]  plain_cnt_q;
    logic [23:0] timer_q;
    logic [7:0]  tx_cap_q;
    logic [7:0]  rx_last_q;
    logic [2:0]  rx_cnt_q;
    logic [2:0]  tx_cnt_q;
    logic        gen2_q;

    wire scd_gen_en_w = (state_q == ST_POLL_LFPS) || (state_q == ST_POLL_PLUS);
    wire [1:0] scd_mode_w = (state_q == ST_POLL_PLUS) ? 2'd2 : 2'd1;
    wire scd_tx_lfps_w;
    wire [15:0] scd_count_w;

    usb3_ssp_scd_gen #(
        .SYS_CLK_HZ  (SYS_CLK_HZ),
        .TIMER_SCALE (TIMER_SCALE)
    ) u_scd_gen (
        .clk     (clk),
        .rst     (rst),
        .enable  (scd_gen_en_w),
        .mode    (scd_mode_w),
        .tx_lfps (scd_tx_lfps_w),
        .count   (scd_count_w)
    );

    wire scd1_rx_w, scd2_rx_w, plain_rx_w;
    usb3_ssp_scd_chk #(
        .SYS_CLK_HZ  (SYS_CLK_HZ),
        .TIMER_SCALE (TIMER_SCALE)
    ) u_scd_chk (
        .clk           (clk),
        .rst           (rst),
        .clear         (state_q == ST_IDLE),
        .burst_start_d (start_d_q),
        .period        (period_q),
        .scd1          (scd1_rx_w),
        .scd2          (scd2_rx_w),
        .plain         (plain_rx_w)
    );

    wire lbpm_gen_en_w = (state_q == ST_PORT_MATCH) || (state_q == ST_PORT_CFG);
    wire [7:0] lbpm_tx_data_w = (state_q == ST_PORT_CFG) ? 8'h01 : tx_cap_q;
    wire lbpm_tx_lfps_w, lbpm_sent_w;
    wire [7:0] lbpm_cur_w;

    usb3_ssp_lbpm_gen #(
        .SYS_CLK_HZ  (SYS_CLK_HZ),
        .TIMER_SCALE (TIMER_SCALE)
    ) u_lbpm_gen (
        .clk     (clk),
        .rst     (rst),
        .enable  (lbpm_gen_en_w),
        .data    (lbpm_tx_data_w),
        .tx_lfps (lbpm_tx_lfps_w),
        .sent    (lbpm_sent_w),
        .current (lbpm_cur_w)
    );

    wire lbpm_rx_w;
    wire [7:0] lbpm_rx_data_w;

    usb3_ssp_lbpm_chk #(
        .SYS_CLK_HZ  (SYS_CLK_HZ),
        .TIMER_SCALE (TIMER_SCALE)
    ) u_lbpm_chk (
        .clk         (clk),
        .rst         (rst),
        .clear       (state_q == ST_IDLE),
        .burst_end_d (end_d_q),
        .burst       (burst_q),
        .gap         (gap_cnt_q),
        .received    (lbpm_rx_w),
        .data        (lbpm_rx_data_w)
    );

    always_ff @(posedge clk) begin
        if (rst || !start) begin
            state_q        <= ST_IDLE;
            scd_rx_q       <= 1'b0;
            scd_sent_ref_q <= 16'd0;
            plain_cnt_q    <= 5'd0;
            timer_q        <= 24'd0;
            tx_cap_q       <= {5'b0, GEN2_CAPABLE, 2'b00};
            rx_last_q      <= 8'd0;
            rx_cnt_q       <= 3'd0;
            tx_cnt_q       <= 3'd0;
            gen2_q         <= 1'b0;
        end else begin
            case (state_q)
                ST_IDLE: begin
                    tx_cap_q    <= {5'b0, GEN2_CAPABLE, 2'b00};
                    scd_rx_q    <= 1'b0;
                    plain_cnt_q <= 5'd0;
                    timer_q     <= 24'd0;
                    rx_cnt_q    <= 3'd0;
                    tx_cnt_q    <= 3'd0;
                    gen2_q      <= 1'b0;
                    state_q     <= ST_POLL_LFPS;
                end

                ST_POLL_LFPS: begin
                    if (!scd_rx_q && (scd1_rx_w || scd2_rx_w)) begin
                        scd_rx_q       <= 1'b1;
                        scd_sent_ref_q <= scd_count_w;
                    end
                    if (plain_rx_w && (plain_cnt_q < 5'd16)) begin
                        plain_cnt_q <= plain_cnt_q + 5'd1;
                    end
                    if (scd_rx_q && (scd_count_w >= scd_sent_ref_q + 16'd2)) begin
                        scd_rx_q <= 1'b0;
                        state_q  <= ST_POLL_PLUS;
                    end else if (!scd_rx_q && (plain_cnt_q >= 5'd16) && (scd_count_w >= 16'd4)) begin
                        gen2_q  <= 1'b0;
                        state_q <= ST_FALLBACK;
                    end
                end

                ST_POLL_PLUS: begin
                    if (!scd_rx_q && scd2_rx_w) begin
                        scd_rx_q       <= 1'b1;
                        scd_sent_ref_q <= scd_count_w;
                    end
                    if (scd_rx_q && (scd_count_w >= scd_sent_ref_q + 16'd2)) begin
                        timer_q <= 24'd0;
                        state_q <= ST_SCD_END;
                    end
                end

                ST_SCD_END: begin
                    if (timer_q >= 24'(SCD_END_CYC)) begin
                        timer_q  <= 24'd0;
                        rx_cnt_q <= 3'd0;
                        tx_cnt_q <= 3'd0;
                        state_q  <= ST_PORT_MATCH;
                    end else begin
                        timer_q <= timer_q + 24'd1;
                    end
                end

                ST_PORT_MATCH: begin
                    if (timer_q >= 24'(LBPM_TIMEOUT)) begin
                        state_q <= ST_FAIL;
                    end else begin
                        timer_q <= timer_q + 24'd1;
                        if (lbpm_rx_w) begin
                            if (lbpm_rx_data_w[1:0] == 2'b00) begin
                                tx_cap_q <= lbpm_rx_data_w & tx_cap_q;
                                if (lbpm_rx_data_w == tx_cap_q) begin
                                    if (rx_cnt_q < 3'd2) rx_cnt_q <= rx_cnt_q + 3'd1;
                                end else begin
                                    rx_cnt_q <= 3'd0;
                                    tx_cnt_q <= 3'd0;
                                end
                            end else if (lbpm_rx_data_w[1:0] == 2'b01) begin
                                // Partner already advanced to PHY Ready.
                                if (rx_cnt_q < 3'd2) rx_cnt_q <= rx_cnt_q + 3'd1;
                            end else begin
                                rx_cnt_q <= 3'd0;
                                tx_cnt_q <= 3'd0;
                            end
                        end
                        if (lbpm_sent_w) begin
                            if ((lbpm_cur_w == tx_cap_q) && (rx_cnt_q == 3'd2)) begin
                                tx_cnt_q <= tx_cnt_q + 3'd1;
                            end else begin
                                tx_cnt_q <= 3'd0;
                            end
                        end
                        if (tx_cnt_q >= 3'd4) begin
                            gen2_q   <= tx_cap_q[2];
                            rx_cnt_q <= 3'd0;
                            tx_cnt_q <= 3'd0;
                            rx_last_q <= 8'd0;
                            state_q  <= ST_PORT_CFG;
                        end
                    end
                end

                ST_PORT_CFG: begin
                    // LBPM 12 ms timeout continues from ST_PORT_MATCH without reset.
                    if (timer_q >= 24'(LBPM_TIMEOUT)) begin
                        state_q <= ST_FAIL;
                    end else begin
                        timer_q <= timer_q + 24'd1;
                        if (lbpm_rx_w) begin
                            rx_last_q <= lbpm_rx_data_w;
                            if ((lbpm_rx_data_w[1:0] == 2'b01) &&
                                (lbpm_rx_data_w == rx_last_q) && !lbpm_rx_data_w[7]) begin
                                if (rx_cnt_q < 3'd2) rx_cnt_q <= rx_cnt_q + 3'd1;
                            end else if (lbpm_rx_data_w[1:0] == 2'b01) begin
                                rx_cnt_q <= 3'd1;
                                tx_cnt_q <= 3'd0;
                            end else begin
                                rx_cnt_q <= 3'd0;
                                tx_cnt_q <= 3'd0;
                            end
                        end
                        if (lbpm_sent_w && (lbpm_cur_w == 8'h01) && (rx_cnt_q == 3'd2)) begin
                            tx_cnt_q <= tx_cnt_q + 3'd1;
                        end
                        if (tx_cnt_q >= 3'd4) begin
                            state_q <= ST_DONE;
                        end
                    end
                end

                ST_DONE:     state_q <= ST_DONE;
                ST_FALLBACK: state_q <= ST_FALLBACK;
                ST_FAIL:     state_q <= ST_FAIL;
                default:     state_q <= ST_IDLE;
            endcase
        end
    end

    assign tx_active   = (state_q == ST_POLL_LFPS) || (state_q == ST_POLL_PLUS) ||
                         (state_q == ST_SCD_END)   || (state_q == ST_PORT_MATCH) ||
                         (state_q == ST_PORT_CFG);
    assign tx_lfps     = scd_gen_en_w ? scd_tx_lfps_w :
                         (state_q == ST_SCD_END) ? (timer_q < 24'(BURST_1US)) :
                         lbpm_gen_en_w ? lbpm_tx_lfps_w : 1'b0;
    assign done        = (state_q == ST_DONE);
    assign ss_fallback = (state_q == ST_FALLBACK);
    assign fail        = (state_q == ST_FAIL);
    assign gen2        = gen2_q;
    assign state       = state_q;

endmodule

`default_nettype wire

// ===== rtl/gen2/usb3_gen2_scrambler.sv =====
//==============================================================================
// Module Name  : usb3_gen2_scrambler
// Description  : USB 3.2 Gen 2 (128b/132b) 23-bit parallel scrambler /
//                descrambler processing 16 bytes (128 bits) per clock cycle.
//                Polynomial: G(X) = X^23 + X^21 + X^16 + X^8 + X^5 + X^2 + 1
//                Galois taps: 23'h210125, Lane 0 seed: 23'h1DBFBC.
//                - init has priority over ce (resets LFSR to SEED on SYNC OS).
//                - ce advances LFSR by 128 bit-steps (Data/Control blocks;
//                  held on SKP OS).
//                - scramble_mask[15:0] enables XOR per byte (16'hFFFF for Data,
//                  16'hFFFE for TS1/TS2/TSEQ, 16'h0000 for SDS/SYNC/SKP).
//                - state_out exposes current LFSR state BEFORE advance (used
//                  for TX SKP Ordered Set LFSR bytes).
// Clock Domain : tx_clk or rx_clk (125 MHz with an 80-bit interface).
// Reset Type   : rst, active-high synchronous.
// Latency      : Combinational data_out from current LFSR state; LFSR updates
//                on posedge clk.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_scrambler #(
    parameter logic [22:0] SEED = 23'h1DBFBC
) (
    input  wire         clk,
    input  wire         rst,
    input  wire         init,
    input  wire         ce,
    input  wire [15:0]  scramble_mask,
    input  wire [127:0] data_in,
    output wire [127:0] data_out,
    output wire [22:0]  state_out
);
    import usb3_pkg::*;

    logic [22:0]  lfsr_q;
    logic [22:0]  lfsr_next_w;
    logic [127:0] key_w;
    logic [127:0] data_out_w;

    always_comb begin
        logic [22:0] s;
        logic        msb;
        s = lfsr_q;
        for (int b = 0; b < 16; b++) begin
            for (int bit_i = 0; bit_i < 8; bit_i++) begin
                msb = s[22];
                key_w[b*8 + bit_i] = msb;
                s = {s[21:0], 1'b0} ^ (msb ? GEN2_LFSR_TAPS : 23'd0);
            end
        end
        lfsr_next_w = s;
        for (int b = 0; b < 16; b++) begin
            data_out_w[b*8 +: 8] = scramble_mask[b] ? (data_in[b*8 +: 8] ^ key_w[b*8 +: 8]) :
                                                      data_in[b*8 +: 8];
        end
    end

    always_ff @(posedge clk) begin
        if (rst || init) begin
            lfsr_q <= SEED;
        end else if (ce) begin
            lfsr_q <= lfsr_next_w;
        end
    end

    assign data_out  = data_out_w;
    assign state_out = lfsr_q;

endmodule

`default_nettype wire

// ===== rtl/gen2/usb3_gen2_dc_balance.sv =====
//==============================================================================
// Module Name  : usb3_gen2_dc_balance
// Description  : USB 3.2 Gen 2 TX DC Balance adjuster for TS1/TS2/TSEQ
//                Ordered Sets (USB 3.2 section 6.4.1.2.2).
//                - Fully pipelined 4-stage datapath (s0 -> s1 -> s2 -> s3):
//                  * s0: capture s_header/s_data/s_skp/s_ts/s_dc_reset
//                        (0 comb after scrambler; breaks scrambler->popcnt path).
//                  * s1: 2-byte pair popcounts (<= 3 LUT levels).
//                  * s2: sum 100-bit + Sym 12..15 popcounts (<= 4 LUT levels).
//                  * s3: compute bal_11 = dc_bal + 2*ones100 - 100, latch
//                        pos/fix14/fix15 and commit dc_bal_q at the same edge.
//                - One block/clock, including consecutive training sets. The
//                  80-bit gearbox accepts adjacent blocks on some cycles.
// Clock Domain : tx_clk (125 MHz @ 10 Gbps).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_dc_balance (
    input  wire         clk,
    input  wire         rst,

    input  wire         s_valid,
    output wire         s_ready,
    input  wire [3:0]   s_header,
    input  wire [191:0] s_data,
    input  wire         s_skp,
    input  wire         s_ts,
    input  wire         s_dc_reset,

    output wire         m_valid,
    input  wire         m_ready,
    output wire [3:0]   m_header,
    output wire [191:0] m_data,
    output wire         m_skp
);
    import usb3_pkg::*;

    function automatic logic [2:0] popcnt4(input logic [3:0] v);
        popcnt4 = {2'd0, v[0]} + {2'd0, v[1]} + {2'd0, v[2]} + {2'd0, v[3]};
    endfunction

    function automatic logic [3:0] popcnt8(input logic [7:0] v);
        popcnt8 = {1'b0, popcnt4(v[3:0])} + {1'b0, popcnt4(v[7:4])};
    endfunction

    // Stage 0: registered input capture.
    logic         s0_v_q;
    logic [3:0]   s0_hdr_q;
    logic [191:0] s0_data_q;
    logic         s0_skp_q, s0_ts_q, s0_dcr_q;

    // Stage 1: 6 small 5-bit pair sums + header popcount (<= 3 LUT levels).
    logic         s1_v_q;
    logic [3:0]   s1_hdr_q;
    logic [191:0] s1_data_q;
    logic         s1_skp_q, s1_ts_q, s1_dcr_q;
    logic [4:0]   s1_p0_q, s1_p1_q, s1_p2_q, s1_p3_q, s1_p4_q, s1_p5_q;
    logic [2:0]   s1_ph_q;

    // Stage 2: 100-bit popcount + Sym 12..15 popcounts (<= 4 LUT levels).
    logic         s2_v_q;
    logic [3:0]   s2_hdr_q;
    logic [191:0] s2_data_q;
    logic         s2_skp_q, s2_ts_q, s2_dcr_q;
    logic [7:0]   s2_ones100_q;
    logic [4:0]   s2_ones12_13_q;
    logic [3:0]   s2_ones14_q, s2_ones15_q;

    // Stage 3 (output stage): bal_11 & threshold flags + dc_bal_q update.
    logic               s3_v_q;
    logic [3:0]         s3_hdr_q;
    logic [191:0]       s3_data_q;
    logic               s3_skp_q, s3_ts_q;
    logic               s3_pos_q, s3_fix14_q, s3_fix15_q;
    logic signed [10:0] dc_bal_q;

    // Stage 0 -> Stage 1 combinational: 2-byte pair popcounts.
    wire [2:0] ph_w = popcnt4(s0_hdr_q);
    wire [4:0] p0_w = {1'b0, popcnt8(s0_data_q[7:0])}   + {1'b0, popcnt8(s0_data_q[15:8])};
    wire [4:0] p1_w = {1'b0, popcnt8(s0_data_q[23:16])} + {1'b0, popcnt8(s0_data_q[31:24])};
    wire [4:0] p2_w = {1'b0, popcnt8(s0_data_q[39:32])} + {1'b0, popcnt8(s0_data_q[47:40])};
    wire [4:0] p3_w = {1'b0, popcnt8(s0_data_q[55:48])} + {1'b0, popcnt8(s0_data_q[63:56])};
    wire [4:0] p4_w = {1'b0, popcnt8(s0_data_q[71:64])} + {1'b0, popcnt8(s0_data_q[79:72])};
    wire [4:0] p5_w = {1'b0, popcnt8(s0_data_q[87:80])} + {1'b0, popcnt8(s0_data_q[95:88])};

    // Stage 1 -> Stage 2 combinational: sum the 7 partial counts.
    wire [7:0] pop100_w   = ({3'd0, s1_p0_q} + {3'd0, s1_p1_q}) + ({3'd0, s1_p2_q} + {3'd0, s1_p3_q}) +
                            ({3'd0, s1_p4_q} + {3'd0, s1_p5_q}) + {5'd0, s1_ph_q};
    wire [4:0] pop12_13_w = {1'b0, popcnt8(s1_data_q[103:96])} + {1'b0, popcnt8(s1_data_q[111:104])};
    wire [3:0] pop14_w    = popcnt8(s1_data_q[119:112]);
    wire [3:0] pop15_w    = popcnt8(s1_data_q[127:120]);

    // Stage 2 -> Stage 3 combinational (single-cycle DC balance update at 125 MHz,
    // sustaining 1 block/cycle with zero interlock for 80-bit @ 125 MHz gearbox!).
    wire signed [11:0] bal_11_w = $signed({dc_bal_q[10], dc_bal_q}) +
                                  $signed({3'd0, s2_ones100_q, 1'b0}) - 12'sd100;
    wire               pos_w    = (bal_11_w > 12'sd0);
    wire               fix14_w  = (bal_11_w > 12'sd31) || (bal_11_w < -12'sd31);
    wire               fix15_w  = (bal_11_w > 12'sd15) || (bal_11_w < -12'sd15);

    wire [3:0] o14_s2_w = fix14_w ? (pos_w ? 4'd1 : 4'd7) : s2_ones14_q;
    wire [3:0] o15_s2_w = fix15_w ? (pos_w ? 4'd1 : 4'd7) : s2_ones15_q;
    wire signed [11:0] bal_delta_s2_w = $signed({6'd0, s2_ones12_13_q, 1'b0}) +
                                        $signed({7'd0, o14_s2_w, 1'b0}) +
                                        $signed({7'd0, o15_s2_w, 1'b0}) - 12'sd32;
    wire signed [11:0] bal_next_raw_w = bal_11_w + bal_delta_s2_w;
    wire signed [10:0] bal_next_sat_w = (bal_next_raw_w > 12'sd511)  ? 11'sd511  :
                                        (bal_next_raw_w < -12'sd511) ? -11'sd511 :
                                                                       bal_next_raw_w[10:0];

    // Stage 3 combinational: Symbol 14/15 mux.
    wire [7:0] sym14_eff_w = (s3_ts_q && s3_fix14_q) ?
                             (s3_pos_q ? GEN2_DC_RED_ONE_14 : GEN2_DC_RED_ZERO_14) : s3_data_q[119:112];
    wire [7:0] sym15_eff_w = (s3_ts_q && s3_fix15_q) ?
                             (s3_pos_q ? GEN2_DC_RED_ONE_15 : GEN2_DC_RED_ZERO_15) : s3_data_q[127:120];

    // Zero-interlock pipeline backpressure: 1 block/cycle sustained!
    wire s3_ready_w = !s3_v_q || m_ready;
    wire s2_ready_w = !s2_v_q || s3_ready_w;
    wire s1_ready_w = !s1_v_q || s2_ready_w;
    wire s0_ready_w = !s0_v_q || s1_ready_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            s0_v_q <= 1'b0; s0_hdr_q <= 4'd0; s0_data_q <= 192'd0;
            s0_skp_q <= 1'b0; s0_ts_q <= 1'b0; s0_dcr_q <= 1'b0;

            s1_v_q <= 1'b0; s1_hdr_q <= 4'd0; s1_data_q <= 192'd0;
            s1_skp_q <= 1'b0; s1_ts_q <= 1'b0; s1_dcr_q <= 1'b0;
            s1_p0_q <= 5'd0; s1_p1_q <= 5'd0; s1_p2_q <= 5'd0;
            s1_p3_q <= 5'd0; s1_p4_q <= 5'd0; s1_p5_q <= 5'd0;
            s1_ph_q <= 3'd0;

            s2_v_q <= 1'b0; s2_hdr_q <= 4'd0; s2_data_q <= 192'd0;
            s2_skp_q <= 1'b0; s2_ts_q <= 1'b0; s2_dcr_q <= 1'b0;
            s2_ones100_q <= 8'd0; s2_ones12_13_q <= 5'd0;
            s2_ones14_q <= 4'd0; s2_ones15_q <= 4'd0;

            s3_v_q <= 1'b0; s3_hdr_q <= 4'd0; s3_data_q <= 192'd0;
            s3_skp_q <= 1'b0; s3_ts_q <= 1'b0;
            s3_pos_q <= 1'b0; s3_fix14_q <= 1'b0; s3_fix15_q <= 1'b0;
            dc_bal_q  <= 11'sd0;
        end else begin
            // Stage 3 (output).
            if (s3_ready_w) begin
                s3_v_q <= s2_v_q;
                if (s2_v_q) begin
                    s3_hdr_q       <= s2_hdr_q;
                    s3_data_q      <= s2_data_q;
                    s3_skp_q       <= s2_skp_q;
                    s3_ts_q        <= s2_ts_q;
                    s3_pos_q       <= pos_w;
                    s3_fix14_q     <= fix14_w;
                    s3_fix15_q     <= fix15_w;
                    if (s2_ts_q) begin
                        dc_bal_q <= bal_next_sat_w;
                    end else if (s2_dcr_q) begin
                        dc_bal_q <= 11'sd0;
                    end
                end
            end

            // Stage 2.
            if (s2_ready_w) begin
                s2_v_q <= s1_v_q;
                if (s1_v_q) begin
                    s2_hdr_q       <= s1_hdr_q;
                    s2_data_q      <= s1_data_q;
                    s2_skp_q       <= s1_skp_q;
                    s2_ts_q        <= s1_ts_q;
                    s2_dcr_q       <= s1_dcr_q;
                    s2_ones100_q   <= pop100_w;
                    s2_ones12_13_q <= pop12_13_w;
                    s2_ones14_q    <= pop14_w;
                    s2_ones15_q    <= pop15_w;
                end
            end

            // Stage 1.
            if (s1_ready_w) begin
                s1_v_q <= s0_v_q;
                if (s0_v_q) begin
                    s1_hdr_q  <= s0_hdr_q;
                    s1_data_q <= s0_data_q;
                    s1_skp_q  <= s0_skp_q;
                    s1_ts_q   <= s0_ts_q;
                    s1_dcr_q  <= s0_dcr_q;
                    s1_p0_q   <= p0_w;
                    s1_p1_q   <= p1_w;
                    s1_p2_q   <= p2_w;
                    s1_p3_q   <= p3_w;
                    s1_p4_q   <= p4_w;
                    s1_p5_q   <= p5_w;
                    s1_ph_q   <= ph_w;
                end
            end

            // Stage 0.
            if (s0_ready_w) begin
                s0_v_q <= s_valid;
                if (s_valid) begin
                    s0_hdr_q  <= s_header;
                    s0_data_q <= s_data;
                    s0_skp_q  <= s_skp;
                    s0_ts_q   <= s_ts;
                    s0_dcr_q  <= s_dc_reset;
                end
            end
        end
    end

    assign s_ready  = s0_ready_w;
    assign m_valid  = s3_v_q;
    assign m_header = s3_hdr_q;
    assign m_data   = {s3_data_q[191:128], sym15_eff_w, sym14_eff_w, s3_data_q[111:0]};
    assign m_skp    = s3_skp_q;

endmodule

`default_nettype wire

// ===== rtl/gen2/usb3_gen2_tx_gearbox.sv =====
//==============================================================================
// Module Name  : usb3_gen2_tx_gearbox
// Description  : USB 3.2 Gen 2 TX block gearbox converting 132-bit normal
//                blocks (skp=0) and 196-bit SKP Ordered Sets (skp=1) into a
//                continuous stream of DW-bit (40-bit @ 250 MHz or 80-bit @
//                125 MHz) transceiver words (LSB first).
//                Uses registered one-hot placement at four-bit boundaries.
// Clock Domain : tx_clk (125 MHz for DW=80, 250 MHz for DW=40 @ 10 Gbps).
// Reset Type   : rst, active-high synchronous.
// Latency      : 1 cycle from accepted block to first output word.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_tx_gearbox #(
    parameter int DW = 80
) (
    input  wire          clk,
    input  wire          rst,
    input  wire          s_valid,
    output wire          s_ready,
    input  wire [3:0]    s_header,
    input  wire [191:0]  s_data,
    input  wire          s_skp,
    output wire          m_valid,
    output wire [DW-1:0] m_data
);
    localparam int BUF_W    = 196 + DW;
    localparam int N_POS    = (DW / 4) + 1; // rl in {0, 4, 8, ..., DW}

    logic [BUF_W-1:0] buf_q;
    logic [8:0]       rl_q;       // remaining valid bits in buf_q after current output
    logic             out_q;
    logic             ready_q;
    logic [N_POS-1:0] pos_oh_q;   // one-hot (rl_q / 4) when ready_q is high

    wire [195:0] block_w  = s_skp ? {s_data[191:0], s_header} :
                                    {64'd0, s_data[127:0], s_header};
    wire [8:0]   len_w    = s_skp ? 9'd196 : 9'd132;
    wire         accept_w = s_valid & ready_q;

    logic [BUF_W-1:0] shifted_w;
    logic [BUF_W-1:0] placed_w;
    logic [8:0]       rl_next_w;
    logic             out_next_w;

    always_comb begin
        shifted_w = out_q ? {{DW{1'b0}}, buf_q[BUF_W-1:DW]} : buf_q;

        placed_w = {BUF_W{1'b0}};
        for (int j = 0; j < N_POS; j++) begin
            if (pos_oh_q[j]) begin
                placed_w |= ({ {DW{1'b0}}, block_w } << (j * 4));
            end
        end

        // Every block supplies at least one full word. Without a new block,
        // keep the partial word until the next acceptance.
        if (accept_w) begin
            rl_next_w  = rl_q + len_w - 9'(DW);
            out_next_w = 1'b1;
        end else if (rl_q >= 9'(DW)) begin
            rl_next_w  = rl_q - 9'(DW);
            out_next_w = 1'b1;
        end else begin
            rl_next_w  = rl_q;
            out_next_w = 1'b0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            buf_q    <= {BUF_W{1'b0}};
            rl_q     <= 9'd0;
            out_q    <= 1'b0;
            ready_q  <= 1'b1;
            pos_oh_q <= {{(N_POS-1){1'b0}}, 1'b1};
        end else begin
            buf_q   <= accept_w ? (shifted_w | placed_w) : shifted_w;
            rl_q    <= rl_next_w;
            out_q   <= out_next_w;
            // Reserve space for a worst-case 196-bit insertion.
            ready_q <= (rl_next_w <= 9'(DW));
            for (int j = 0; j < N_POS; j++) begin
                pos_oh_q[j] <= (rl_next_w == 9'(j * 4));
            end
        end
    end

    assign s_ready = ready_q;
    assign m_valid = out_q;
    assign m_data  = buf_q[DW-1:0];

endmodule

`default_nettype wire

// ===== rtl/gen2/usb3_gen2_block_aligner.sv =====
//==============================================================================
// Module Name  : usb3_gen2_block_aligner
// Description  : USB 3.2 Gen 2 (128b/132b) bit-level RX Block Aligner for
//                80-bit transceiver words at 125 MHz (DW=80) or 40-bit words
//                at 250 MHz (DW=40).
//                - Searches all DW bit offsets in parallel for exact 132-bit
//                  SYNC Ordered Set (4'b1100 + 8x16'hFF00) and inverted SYNC
//                  (4'b0011 + 8x16'h00FF -> toggles RX polarity automatically).
//                - Maintains Unaligned -> Aligned -> Locked (upon SDS) states.
//                - Corrects 1-bit errors in the 4-bit Block Header (0011=Data,
//                  1100=Control); 2-bit distance headers trigger alignment loss.
//                - Consumes variable-length SKP Ordered Sets (0..36 SKP
//                  symbols in multiples of 4 + 0x33 SKPEND + 3B LFSR) in-place
//                  without emitting them on m_valid, pulsing skp_valid/count.
//                - For DW=80 (125 MHz @ 10 Gbps), consumes up to 100 bits per
//                  cycle on SKP (3x32b=96b + 4b header) so pointer never drifts,
//                  and uses a clean 2-stage coarse/fine barrel extractor for
//                  generous 8.0 ns timing closure on Kintex-7.
// Clock Domain : rx_clk (125 MHz for DW=80 @ 10 Gbps; 250 MHz for DW=40).
// Reset Type   : rst, active-high synchronous.
// Latency      : 3 rx_clk cycles from input word to extracted 132-bit block.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_block_aligner #(
    parameter int DW = 80
) (
    input  wire          clk,
    input  wire          rst,

    input  wire          s_valid,
    input  wire [DW-1:0] s_data,

    output wire          m_valid,
    output wire [3:0]    m_header,
    output wire [127:0]  m_data,
    output wire          m_sync,
    output wire          m_header_err,

    output wire          aligned,
    output wire          locked,
    output wire          polarity,
    output wire          align_err,
    output wire          skp_valid,
    output wire [5:0]    skp_count,
    output wire [22:0]   skp_lfsr
);
    import usb3_pkg::*;

    // Window geometry:
    // DW=40: R=64  (readable p in 0..63),  N_WIN=240 (6 words),  R-DW=24
    // DW=80: R=128 (readable p in 0..127), N_WIN=400 (5 words),  R-DW=48
    // Notice R >= DW and R + DW + 132 <= N_WIN in both cases!
    //   DW=40: 64 + 40 + 132 = 236 <= 240.
    //   DW=80: 128 + 80 + 132 = 340 <= 400.
    // SKP consumption per cycle must exceed DW:
    //   DW=40: 2 SKP dwords (64b + 4b = 68b > 40b; cont 64b > 40b).
    //   DW=80: 3 SKP dwords (96b + 4b = 100b > 80b; cont 96b > 80b).
    localparam int R      = (DW == 80) ? 128 : 64;
    localparam int N_WIN  = (DW == 80) ? 400 : 240;
    localparam int R_BITS = (DW == 80) ? 7   : 6;   // bits to index [0..R-1]
    localparam int K_SKP  = 5;                      // max continuation stages (up to 36+ SKP symbols)

    localparam logic [131:0] SYNC_POS_BITS = {GEN2_SYNC_PAYLOAD, GEN2_HDR_CTRL};
    localparam logic [131:0] SYNC_INV_BITS = ~SYNC_POS_BITS;

    // Polarity-corrected input word.
    logic        pol_q;
    logic [3:0]  sync_wait_q;
    wire [DW-1:0] data_in_w = s_data ^ {DW{pol_q}};

    // Shift window: newest DW bits enter at MSB [N_WIN-1 : N_WIN-DW].
    logic [N_WIN-1:0] win_q;
    logic [N_WIN-1:0] win_s1_q;

    // Pre-computed SYNC hit search at offsets [R .. R+DW-1] (arrives at [R-DW .. R-1] next cycle).
    logic [DW-1:0] sync_pos_w;
    logic [DW-1:0] sync_inv_w;
    logic [DW-1:0] sync_pos_q;
    logic [DW-1:0] sync_inv_q;
    wire           sync_hit_w     = |sync_pos_q;
    wire           sync_inv_hit_w = |sync_inv_q;

    always_comb begin
        for (int k = 0; k < DW; k++) begin
            sync_pos_w[k] = (win_q[R + k +: 132] == SYNC_POS_BITS);
            sync_inv_w[k] = (win_q[R + k +: 132] == SYNC_INV_BITS);
        end
    end

    // Register header/SKP classification at positions p in [R .. R+DW-1] one cycle ahead
    // and shift them down by DW each cycle (matches win_q shift!).
    logic [R-1:0] p_ctrl_q, p_herr_q, p_norm_q;
    logic [R-1:0] p_bskp0_q, p_bskp1_q, p_bskp2_q, p_bcont_q;
    logic [R-1:0] p_send0_q, p_send1_q, p_send2_q, p_scont_q;
    logic [R-1:0] p_sync_q;

    logic [DW-1:0] new_ctrl_w, new_herr_w, new_norm_w;
    logic [DW-1:0] new_bskp0_w, new_bskp1_w, new_bskp2_w, new_bcont_w;
    logic [DW-1:0] new_send0_w, new_send1_w, new_send2_w, new_scont_w;

    // A corrupted first SKP symbol used to take the ordinary 132-bit CTRL
    // branch, moving the next boundary by 64 bits on a 20-symbol SKP OS.
    // Accept exactly one flipped bit in symbol 0 ONLY at a clean control
    // header with eleven further exact CC bytes. Keep the existing checks
    // for the continuation, SKPEND and length. Never inspect DATA this way.
    function automatic logic skp_distance_one(input logic [7:0] symbol);
        case (symbol ^ GEN2_SYM_SKP)
            8'h01,8'h02,8'h04,8'h08,8'h10,8'h20,8'h40,8'h80: skp_distance_one = 1'b1;
            default: skp_distance_one = 1'b0;
        endcase
    endfunction

    always_comb begin
        for (int k = 0; k < DW; k++) begin
            int p;
            logic [3:0]  h;
            logic [2:0]  dd, dc;
            logic [31:0] dw0, dw1, dw2, sdw0, sdw1, sdw2;
            logic        d_ok, c_ok, repair_skp0;
            logic        dw0_4skp, dw1_4skp, dw2_4skp, dw0_end, dw1_end, dw2_end;
            logic        sdw0_4skp, sdw1_4skp, sdw2_4skp, sdw0_end, sdw1_end, sdw2_end;

            p  = R + k;
            h  = win_q[p +: 4];
            dd = {2'd0, h[0]^1'b1} + {2'd0, h[1]^1'b1} + {2'd0, h[2]^1'b0} + {2'd0, h[3]^1'b0};
            dc = {2'd0, h[0]^1'b0} + {2'd0, h[1]^1'b0} + {2'd0, h[2]^1'b1} + {2'd0, h[3]^1'b1};
            d_ok = (dd <= 3'd1);
            c_ok = (dc <= 3'd1);

            new_ctrl_w[k] = c_ok;
            new_herr_w[k] = (dd == 3'd1) || (dc == 3'd1);

            dw0 = win_q[p + 4  +: 32];
            dw1 = win_q[p + 36 +: 32];
            dw2 = win_q[p + 68 +: 32];
            dw0_4skp = (dw0 == {4{GEN2_SYM_SKP}});
            dw1_4skp = (dw1 == {4{GEN2_SYM_SKP}});
            dw2_4skp = (dw2 == {4{GEN2_SYM_SKP}});
            dw0_end  = (dw0[7:0] == GEN2_SYM_SKPEND);
            dw1_end  = (dw1[7:0] == GEN2_SYM_SKPEND);
            dw2_end  = (dw2[7:0] == GEN2_SYM_SKPEND);

            repair_skp0 = (DW == 80) && (h == GEN2_HDR_CTRL) &&
                          skp_distance_one(dw0[7:0]) &&
                          (dw0[31:8] == {3{GEN2_SYM_SKP}}) && dw1_4skp && dw2_4skp;

            new_bskp0_w[k] = c_ok && dw0_end;
            new_bskp1_w[k] = c_ok && dw0_4skp && dw1_end;
            if (DW == 80) begin
                new_bskp2_w[k] = c_ok && dw0_4skp && dw1_4skp && dw2_end;
                new_bcont_w[k] = (c_ok && dw0_4skp && dw1_4skp && dw2_4skp) || repair_skp0;
            end else begin
                new_bskp2_w[k] = 1'b0;
                new_bcont_w[k] = c_ok && dw0_4skp && dw1_4skp;
            end
            new_norm_w[k]  = d_ok ||
                              (c_ok && !repair_skp0 && (dw0[7:0] != GEN2_SYM_SKP) &&
                                      (dw0[7:0] != GEN2_SYM_SKPEND));

            sdw0 = win_q[p      +: 32];
            sdw1 = win_q[p + 32 +: 32];
            sdw2 = win_q[p + 64 +: 32];
            sdw0_4skp = (sdw0 == {4{GEN2_SYM_SKP}});
            sdw1_4skp = (sdw1 == {4{GEN2_SYM_SKP}});
            sdw2_4skp = (sdw2 == {4{GEN2_SYM_SKP}});
            sdw0_end  = (sdw0[7:0] == GEN2_SYM_SKPEND);
            sdw1_end  = (sdw1[7:0] == GEN2_SYM_SKPEND);
            sdw2_end  = (sdw2[7:0] == GEN2_SYM_SKPEND);

            new_send0_w[k] = sdw0_end;
            new_send1_w[k] = sdw0_4skp && sdw1_end;
            if (DW == 80) begin
                new_send2_w[k] = sdw0_4skp && sdw1_4skp && sdw2_end;
                new_scont_w[k] = sdw0_4skp && sdw1_4skp && sdw2_4skp;
            end else begin
                new_send2_w[k] = 1'b0;
                new_scont_w[k] = sdw0_4skp && sdw1_4skp;
            end
        end
    end

    // Pointer state:
    // ptr_valid_q: 1 when aligned (tracking block/SKP boundaries).
    // ptr_pos_q  : current bit offset in win_q (0 .. R+132-DW-1).
    // skp_stage_q: 0 = Block context, 1..K_SKP = SKP continuation.
    // skp_acc_q  : accumulated SKP symbol count across continuation stages (0..36).
    // Note: For DW=80, an 80-bit cycle can contain a short SKP (36/68b) or SKP
    // tail (32/64b) followed immediately by the next block at p + step < 80,
    // so we handle both SKP + immediate next block seamlessly in the same cycle!
    logic       ptr_valid_q;
    logic [7:0] ptr_pos_q;
    logic [2:0] skp_stage_q;
    logic [5:0] skp_acc_q;
    logic       locked_q;

    // Decode first-set offset from sync_pos_q.
    logic [R_BITS-1:0] sync_off_w;
    always_comb begin
        sync_off_w = '0;
        for (int k = DW - 1; k >= 0; k--) begin
            if (sync_pos_q[k]) begin
                sync_off_w = R_BITS'(k);
            end
        end
    end

    // Pipeline stage 1 (extraction request) -> stage 2 (coarse 16b mux) -> stage 3 (fine shift & out).
    logic              ext_v_q;
    logic              ext_sync_q;
    logic [R_BITS-1:0] ext_pos_q;
    logic              ext_is_ctrl_q;
    logic              ext_hdr_err_q;

    logic         s2_v_q;
    logic         s2_sync_q;
    logic [3:0]   s2_fine_q;
    logic         s2_is_ctrl_q;
    logic         s2_hdr_err_q;
    logic [147:0] s2_coarse_q; // 132 + 16 bits

    logic         out_v_q;
    logic [3:0]   out_hdr_q;
    logic [127:0] out_data_q;
    logic         out_sync_q;
    logic         out_herr_q;
    logic         align_err_q;

    logic         skp_v_q;
    logic [5:0]   skp_cnt_q;
    logic [22:0]  skp_lfsr_q;

    wire [R_BITS-1:0] p_rd_w   = ptr_pos_q[R_BITS-1:0];
    wire              in_rd_w  = (ptr_pos_q < 8'(R));
    wire              in_skp_w = (skp_stage_q != 3'd0);

    // Helper offsets for DW=80 when a short SKP (36/68b) or SKP tail (32/64b)
    // ends at an offset < DW so the next block header sits in [0 .. DW-1] of
    // the CURRENT win_q and must be extracted in the same cycle before win_q shifts!
    wire [7:0] p_after_36_w = ptr_pos_q + 8'd36;
    wire [7:0] p_after_68_w = ptr_pos_q + 8'd68;
    wire [7:0] p_after_32_w = ptr_pos_q + 8'd32;
    wire [7:0] p_after_64_w = ptr_pos_q + 8'd64;

    // Coarse 16-bit slice from win_s1_q for stage 2 (4 slices for DW=40, 8 slices for DW=80).
    logic [147:0] coarse_slice_w;
    generate
        if (DW == 80) begin : g_coarse80
            always_comb begin
                case (ext_pos_q[6:4])
                    3'd0:    coarse_slice_w = win_s1_q[0   +: 148];
                    3'd1:    coarse_slice_w = win_s1_q[16  +: 148];
                    3'd2:    coarse_slice_w = win_s1_q[32  +: 148];
                    3'd3:    coarse_slice_w = win_s1_q[48  +: 148];
                    3'd4:    coarse_slice_w = win_s1_q[64  +: 148];
                    3'd5:    coarse_slice_w = win_s1_q[80  +: 148];
                    3'd6:    coarse_slice_w = win_s1_q[96  +: 148];
                    default: coarse_slice_w = win_s1_q[112 +: 148];
                endcase
            end
        end else begin : g_coarse40
            always_comb begin
                case (ext_pos_q[5:4])
                    2'd0:    coarse_slice_w = win_s1_q[0  +: 148];
                    2'd1:    coarse_slice_w = win_s1_q[16 +: 148];
                    2'd2:    coarse_slice_w = win_s1_q[32 +: 148];
                    default: coarse_slice_w = win_s1_q[48 +: 148];
                endcase
            end
        end
    endgenerate

    // Fine 0..15 bit shift for stage 3.
    wire [131:0] fine_blk_w = s2_coarse_q[s2_fine_q +: 132];

    localparam int SKP_STEP_SYM = (DW == 80) ? 12 : 8;
    localparam int SKP_CONT_B0  = (DW == 80) ? 100 : 68; // 4b hdr + 96b/64b SKP
    localparam int SKP_CONT_BC  = (DW == 80) ? 96  : 64; // continuation 96b/64b SKP

    always_ff @(posedge clk) begin
        if (rst) begin
            pol_q          <= 1'b0;
            sync_wait_q    <= 4'd0;
            win_q          <= {N_WIN{1'b0}};
            win_s1_q       <= {N_WIN{1'b0}};
            p_ctrl_q       <= {R{1'b0}};
            p_herr_q       <= {R{1'b0}};
            p_norm_q       <= {R{1'b0}};
            p_bskp0_q      <= {R{1'b0}};
            p_bskp1_q      <= {R{1'b0}};
            p_bskp2_q      <= {R{1'b0}};
            p_bcont_q      <= {R{1'b0}};
            p_send0_q      <= {R{1'b0}};
            p_send1_q      <= {R{1'b0}};
            p_send2_q      <= {R{1'b0}};
            p_scont_q      <= {R{1'b0}};
            p_sync_q       <= {R{1'b0}};
            sync_pos_q     <= {DW{1'b0}};
            sync_inv_q     <= {DW{1'b0}};
            ptr_valid_q    <= 1'b0;
            ptr_pos_q      <= 8'd0;
            skp_stage_q    <= 3'd0;
            skp_acc_q      <= 6'd0;
            locked_q       <= 1'b0;
            ext_v_q        <= 1'b0;
            ext_sync_q     <= 1'b0;
            ext_pos_q      <= '0;
            ext_is_ctrl_q  <= 1'b0;
            ext_hdr_err_q  <= 1'b0;
            s2_v_q         <= 1'b0;
            s2_sync_q      <= 1'b0;
            s2_fine_q      <= 4'd0;
            s2_is_ctrl_q   <= 1'b0;
            s2_hdr_err_q   <= 1'b0;
            s2_coarse_q    <= 148'd0;
            out_v_q        <= 1'b0;
            out_hdr_q      <= 4'd0;
            out_data_q     <= 128'd0;
            out_sync_q     <= 1'b0;
            out_herr_q     <= 1'b0;
            align_err_q    <= 1'b0;
            skp_v_q        <= 1'b0;
            skp_cnt_q      <= 6'd0;
            skp_lfsr_q     <= 23'd0;
        end else begin
            // Default 1-cycle pulses.
            ext_v_q     <= 1'b0;
            ext_sync_q  <= 1'b0;
            align_err_q <= 1'b0;
            skp_v_q     <= 1'b0;

            if (s_valid) begin
                // Shift window and save snapshot for extraction pipeline.
                win_s1_q <= win_q;
                win_q    <= {data_in_w, win_q[N_WIN-1:DW]};

                // Shift pre-decoded classification flags down by DW alongside win_q.
                p_ctrl_q  <= {new_ctrl_w,  p_ctrl_q[R-1:DW]};
                p_herr_q  <= {new_herr_w,  p_herr_q[R-1:DW]};
                p_norm_q  <= {new_norm_w,  p_norm_q[R-1:DW]};
                p_bskp0_q <= {new_bskp0_w, p_bskp0_q[R-1:DW]};
                p_bskp1_q <= {new_bskp1_w, p_bskp1_q[R-1:DW]};
                p_bskp2_q <= {new_bskp2_w, p_bskp2_q[R-1:DW]};
                p_bcont_q <= {new_bcont_w, p_bcont_q[R-1:DW]};
                p_send0_q <= {new_send0_w, p_send0_q[R-1:DW]};
                p_send1_q <= {new_send1_w, p_send1_q[R-1:DW]};
                p_send2_q <= {new_send2_w, p_send2_q[R-1:DW]};
                p_scont_q <= {new_scont_w, p_scont_q[R-1:DW]};
                p_sync_q  <= {sync_pos_w,  p_sync_q[R-1:DW]};

                // Register SYNC lookahead hits (masked during post-polarity flush).
                if (sync_wait_q != 4'd0) begin
                    sync_wait_q    <= sync_wait_q - 4'd1;
                    sync_pos_q     <= {DW{1'b0}};
                    sync_inv_q     <= {DW{1'b0}};
                end else begin
                    sync_pos_q     <= sync_pos_w;
                    sync_inv_q     <= sync_inv_w;
                end

                // Pointer FSM.
                if (!ptr_valid_q) begin
                    // Unaligned: acquire on SYNC or flip polarity on inverted SYNC.
                    if (sync_hit_w) begin
                        ptr_valid_q   <= 1'b1;
                        ptr_pos_q     <= 8'(R - DW) + {{(8-R_BITS){1'b0}}, sync_off_w} + 8'd132 - 8'(DW);
                        skp_stage_q   <= 3'd0;
                        skp_acc_q     <= 6'd0;
                        ext_v_q       <= 1'b1;
                        ext_sync_q    <= 1'b1;
                        ext_pos_q     <= R_BITS'(R - DW) + sync_off_w;
                        ext_is_ctrl_q <= 1'b1;
                        ext_hdr_err_q <= 1'b0;
                    end else if (sync_inv_hit_w) begin
                        pol_q          <= ~pol_q;
                        sync_wait_q    <= (DW == 80) ? 4'd6 : 4'd8;
                        sync_pos_q     <= {DW{1'b0}};
                        sync_inv_q     <= {DW{1'b0}};
                    end
                end else begin
                    // Aligned / Locked: check for out-of-phase SYNC (bit-slip realignment).
                    if (sync_hit_w && !in_skp_w &&
                        !(in_rd_w && (p_rd_w == (R_BITS'(R - DW) + sync_off_w)))) begin
                        ptr_valid_q   <= 1'b1;
                        ptr_pos_q     <= 8'(R - DW) + {{(8-R_BITS){1'b0}}, sync_off_w} + 8'd132 - 8'(DW);
                        skp_stage_q   <= 3'd0;
                        skp_acc_q     <= 6'd0;
                        locked_q      <= 1'b0;
                        align_err_q   <= 1'b1;
                        ext_v_q       <= 1'b1;
                        ext_sync_q    <= 1'b1;
                        ext_pos_q     <= R_BITS'(R - DW) + sync_off_w;
                        ext_is_ctrl_q <= 1'b1;
                        ext_hdr_err_q <= 1'b0;
                    end else if (!in_rd_w) begin
                        // Pointer not yet in readable range: advance with shifted window.
                        ptr_pos_q <= ptr_pos_q - 8'(DW);
                    end else if (!in_skp_w) begin
                        // Block boundary at p_rd_w in win_q.
                        if (p_norm_q[p_rd_w]) begin
                            ptr_pos_q     <= ptr_pos_q + 8'd132 - 8'(DW);
                            ext_v_q       <= 1'b1;
                            ext_sync_q    <= p_sync_q[p_rd_w];
                            ext_pos_q     <= p_rd_w;
                            ext_is_ctrl_q <= p_ctrl_q[p_rd_w];
                            ext_hdr_err_q <= p_herr_q[p_rd_w];
                        end else if (p_bskp0_q[p_rd_w]) begin
                            // 0 SKP symbols + SKPEND + 3B LFSR = 36 bits.
                            skp_v_q    <= 1'b1;
                            skp_cnt_q  <= 6'd0;
                            skp_lfsr_q <= {win_q[p_rd_w + 12 +: 7],
                                           win_q[p_rd_w + 20 +: 8],
                                           win_q[p_rd_w + 28 +: 8]};
                            if (p_after_36_w < 8'(DW)) begin
                                // Next block starts at p_after_36_w (< DW): extract immediately!
                                if (p_norm_q[p_after_36_w[R_BITS-1:0]]) begin
                                    ptr_pos_q     <= p_after_36_w + 8'd132 - 8'(DW);
                                    ext_v_q       <= 1'b1;
                                    ext_sync_q    <= p_sync_q[p_after_36_w[R_BITS-1:0]];
                                    ext_pos_q     <= p_after_36_w[R_BITS-1:0];
                                    ext_is_ctrl_q <= p_ctrl_q[p_after_36_w[R_BITS-1:0]];
                                    ext_hdr_err_q <= p_herr_q[p_after_36_w[R_BITS-1:0]];
                                end else begin
                                    ptr_valid_q <= 1'b0;
                                    locked_q    <= 1'b0;
                                    align_err_q <= 1'b1;
                                end
                            end else begin
                                ptr_pos_q <= p_after_36_w - 8'(DW);
                            end
                        end else if (p_bskp1_q[p_rd_w]) begin
                            // 4 SKP symbols + SKPEND + 3B LFSR = 68 bits.
                            skp_v_q    <= 1'b1;
                            skp_cnt_q  <= 6'd4;
                            skp_lfsr_q <= {win_q[p_rd_w + 44 +: 7],
                                           win_q[p_rd_w + 52 +: 8],
                                           win_q[p_rd_w + 60 +: 8]};
                            if (p_after_68_w < 8'(DW)) begin
                                if (p_norm_q[p_after_68_w[R_BITS-1:0]]) begin
                                    ptr_pos_q     <= p_after_68_w + 8'd132 - 8'(DW);
                                    ext_v_q       <= 1'b1;
                                    ext_sync_q    <= p_sync_q[p_after_68_w[R_BITS-1:0]];
                                    ext_pos_q     <= p_after_68_w[R_BITS-1:0];
                                    ext_is_ctrl_q <= p_ctrl_q[p_after_68_w[R_BITS-1:0]];
                                    ext_hdr_err_q <= p_herr_q[p_after_68_w[R_BITS-1:0]];
                                end else begin
                                    ptr_valid_q <= 1'b0;
                                    locked_q    <= 1'b0;
                                    align_err_q <= 1'b1;
                                end
                            end else begin
                                ptr_pos_q <= p_after_68_w - 8'(DW);
                            end
                        end else if ((DW == 80) && p_bskp2_q[p_rd_w]) begin
                            // 8 SKP symbols + SKPEND + 3B LFSR = 100 bits (always >= 80).
                            ptr_pos_q  <= ptr_pos_q + 8'd100 - 8'(DW);
                            skp_v_q    <= 1'b1;
                            skp_cnt_q  <= 6'd8;
                            skp_lfsr_q <= {win_q[p_rd_w + 76 +: 7],
                                           win_q[p_rd_w + 84 +: 8],
                                           win_q[p_rd_w + 92 +: 8]};
                        end else if (p_bcont_q[p_rd_w]) begin
                            // Consumed SKP_STEP_SYM (12 for DW=80, 8 for DW=40) SKP symbols.
                            ptr_pos_q   <= ptr_pos_q + 8'(SKP_CONT_B0) - 8'(DW);
                            skp_stage_q <= 3'd1;
                            skp_acc_q   <= 6'(SKP_STEP_SYM);
                        end else begin
                            // Invalid 2-bit-distance header or malformed SKP -> alignment loss.
                            ptr_valid_q <= 1'b0;
                            skp_stage_q <= 3'd0;
                            skp_acc_q   <= 6'd0;
                            locked_q    <= 1'b0;
                            align_err_q <= 1'b1;
                        end
                    end else begin
                        // SKP continuation (skp_acc_q SKP symbols already consumed).
                        if (p_send0_q[p_rd_w]) begin
                            skp_stage_q <= 3'd0;
                            skp_acc_q   <= 6'd0;
                            skp_v_q     <= 1'b1;
                            skp_cnt_q   <= skp_acc_q;
                            skp_lfsr_q  <= {win_q[p_rd_w + 8  +: 7],
                                            win_q[p_rd_w + 16 +: 8],
                                            win_q[p_rd_w + 24 +: 8]};
                            if (p_after_32_w < 8'(DW)) begin
                                if (p_norm_q[p_after_32_w[R_BITS-1:0]]) begin
                                    ptr_pos_q     <= p_after_32_w + 8'd132 - 8'(DW);
                                    ext_v_q       <= 1'b1;
                                    ext_sync_q    <= p_sync_q[p_after_32_w[R_BITS-1:0]];
                                    ext_pos_q     <= p_after_32_w[R_BITS-1:0];
                                    ext_is_ctrl_q <= p_ctrl_q[p_after_32_w[R_BITS-1:0]];
                                    ext_hdr_err_q <= p_herr_q[p_after_32_w[R_BITS-1:0]];
                                end else begin
                                    ptr_valid_q <= 1'b0;
                                    locked_q    <= 1'b0;
                                    align_err_q <= 1'b1;
                                end
                            end else begin
                                ptr_pos_q <= p_after_32_w - 8'(DW);
                            end
                        end else if (p_send1_q[p_rd_w] && (skp_acc_q <= 6'd32)) begin
                            skp_stage_q <= 3'd0;
                            skp_acc_q   <= 6'd0;
                            skp_v_q     <= 1'b1;
                            skp_cnt_q   <= skp_acc_q + 6'd4;
                            skp_lfsr_q  <= {win_q[p_rd_w + 40 +: 7],
                                            win_q[p_rd_w + 48 +: 8],
                                            win_q[p_rd_w + 56 +: 8]};
                            if (p_after_64_w < 8'(DW)) begin
                                if (p_norm_q[p_after_64_w[R_BITS-1:0]]) begin
                                    ptr_pos_q     <= p_after_64_w + 8'd132 - 8'(DW);
                                    ext_v_q       <= 1'b1;
                                    ext_sync_q    <= p_sync_q[p_after_64_w[R_BITS-1:0]];
                                    ext_pos_q     <= p_after_64_w[R_BITS-1:0];
                                    ext_is_ctrl_q <= p_ctrl_q[p_after_64_w[R_BITS-1:0]];
                                    ext_hdr_err_q <= p_herr_q[p_after_64_w[R_BITS-1:0]];
                                end else begin
                                    ptr_valid_q <= 1'b0;
                                    locked_q    <= 1'b0;
                                    align_err_q <= 1'b1;
                                end
                            end else begin
                                ptr_pos_q <= p_after_64_w - 8'(DW);
                            end
                        end else if ((DW == 80) && p_send2_q[p_rd_w] && (skp_acc_q <= 6'd28)) begin
                            ptr_pos_q   <= ptr_pos_q + 8'd96 - 8'(DW);
                            skp_stage_q <= 3'd0;
                            skp_acc_q   <= 6'd0;
                            skp_v_q     <= 1'b1;
                            skp_cnt_q   <= skp_acc_q + 6'd8;
                            skp_lfsr_q  <= {win_q[p_rd_w + 72 +: 7],
                                            win_q[p_rd_w + 80 +: 8],
                                            win_q[p_rd_w + 88 +: 8]};
                        end else if (p_scont_q[p_rd_w] && (skp_stage_q < 3'(K_SKP - 1))) begin
                            ptr_pos_q   <= ptr_pos_q + 8'(SKP_CONT_BC) - 8'(DW);
                            skp_stage_q <= skp_stage_q + 3'd1;
                            skp_acc_q   <= skp_acc_q + 6'(SKP_STEP_SYM);
                        end else begin
                            // Exceeded 36 SKP symbols or invalid SKP continuation.
                            ptr_valid_q <= 1'b0;
                            skp_stage_q <= 3'd0;
                            skp_acc_q   <= 6'd0;
                            locked_q    <= 1'b0;
                            align_err_q <= 1'b1;
                        end
                    end
                end
            end

            // Stage 2: coarse 16-bit slice from win_s1_q.
            s2_v_q       <= ext_v_q;
            s2_sync_q    <= ext_sync_q;
            s2_fine_q    <= ext_pos_q[3:0];
            s2_is_ctrl_q <= ext_is_ctrl_q;
            s2_hdr_err_q <= ext_hdr_err_q;
            s2_coarse_q  <= coarse_slice_w;

            // Stage 3: fine shift & corrected block header output.
            out_v_q    <= s2_v_q;
            out_sync_q <= s2_sync_q;
            out_hdr_q  <= s2_is_ctrl_q ? GEN2_HDR_CTRL : GEN2_HDR_DATA;
            out_data_q <= fine_blk_w[131:4];
            out_herr_q <= s2_hdr_err_q;

            // Lock on SDS control block (Sym 0 == 0xE1).
            if (s2_v_q && s2_is_ctrl_q && (fine_blk_w[11:4] == GEN2_SYM_SDS)) begin
                locked_q <= 1'b1;
            end
        end
    end

    assign m_valid      = out_v_q;
    assign m_header     = out_hdr_q;
    assign m_data       = out_data_q;
    assign m_sync       = out_sync_q;
    assign m_header_err = out_herr_q;
    assign aligned      = ptr_valid_q;
    assign locked       = locked_q;
    assign polarity     = pol_q;
    assign align_err    = align_err_q;
    assign skp_valid    = skp_v_q;
    assign skp_count    = skp_cnt_q;
    assign skp_lfsr     = skp_lfsr_q;

endmodule

`default_nettype wire

// ===== rtl/gen2/usb3_gen2_datapath.sv =====
//==============================================================================
// Module Name  : usb3_gen2_datapath (usb3_gen2_tx and usb3_gen2_rx)
// Description  : USB 3.2 Gen 2 (10 Gbps, 128b/132b) TX and RX block datapaths.
//                - usb3_gen2_tx: schedules SYNC, SKP (20x0xCC + 0x33 + 3B LFSR),
//                  SDS, TSEQ/TS1/TS2 Ordered Sets, and scrambled Data Blocks,
//                  feeding usb3_gen2_dc_balance -> usb3_gen2_tx_gearbox.
//                - usb3_gen2_rx: connects usb3_gen2_block_aligner ->
//                  23-bit descrambler, tracks SDS data stream state, detects 8
//                  consecutive TSEQ/TS1/TS2 Ordered Sets (ignoring Sym 14/15),
//                  and outputs descrambled 128-bit Data Blocks + counters.
// Clock Domain : independent TX/RX user clocks, 125 MHz with 80-bit raw words.
// Reset Type   : rst, active-high synchronous in respective clock domain.
// Latency      : TX: ~4-5 tx_clk cycles; RX: 4 rx_clk cycles.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_tx #(
    parameter int DW                 = 80,
    parameter int SKP_INTERVAL       = 40,
    parameter int SYNC_INTERVAL_TS   = 32,
    parameter int SYNC_INTERVAL_TSEQ = 16384
) (
    input  wire         clk,
    input  wire         rst,

    // Control (already synchronized to tx_clk).
    input  wire         enable,
    input  wire         tx_tseq,
    input  wire         tx_ts1,
    input  wire         tx_ts2,
    input  wire         tx_data,
    input  wire [7:0]   link_config,

    // 128-bit Data Block stream (from Gen2LinkTX packer).
    input  wire         s_valid,
    output wire         s_ready,
    input  wire [127:0] s_data,
    input  wire         s_last,

    // Status to Gen2PIPE / Gen2LinkTX.
    output wire         tx_os_pulse,
    output wire         tx_idle_pulse,
    output wire         skp_pending_out,

    // DW-bit raw transceiver word output (80-bit @ 125 MHz or 40-bit @ 250 MHz).
    output wire          m_valid,
    output wire [DW-1:0] m_data
);
    import usb3_pkg::*;

    // Scrambler signals.
    logic         scr_init_w;
    logic         scr_ce_w;
    logic [15:0]  scr_mask_w;
    logic [127:0] scr_in_w;
    wire  [127:0] scr_out_w;
    wire  [22:0]  lfsr_state_w;

    usb3_gen2_scrambler #(
        .SEED (GEN2_LFSR_SEED)
    ) u_scrambler (
        .clk           (clk),
        .rst           (rst),
        .init          (scr_init_w),
        .ce            (scr_ce_w),
        .scramble_mask (scr_mask_w),
        .data_in       (scr_in_w),
        .data_out      (scr_out_w),
        .state_out     (lfsr_state_w)
    );

    // DC balance -> Gearbox handshake.
    wire         dc_s_ready_w;
    wire         dc_m_valid_w, dc_m_ready_w;
    wire [3:0]   dc_m_hdr_w;
    wire [191:0] dc_m_data_w;
    wire         dc_m_skp_w;

    logic         dc_s_valid_w;
    logic [3:0]   dc_s_hdr_w;
    logic [191:0] dc_s_data_w;
    logic         dc_s_skp_w;
    logic         dc_s_ts_w;
    logic         dc_s_dc_rst_w;

    usb3_gen2_dc_balance u_dc_balance (
        .clk        (clk),
        .rst        (rst),
        .s_valid    (dc_s_valid_w),
        .s_ready    (dc_s_ready_w),
        .s_header   (dc_s_hdr_w),
        .s_data     (dc_s_data_w),
        .s_skp      (dc_s_skp_w),
        .s_ts       (dc_s_ts_w),
        .s_dc_reset (dc_s_dc_rst_w),
        .m_valid    (dc_m_valid_w),
        .m_ready    (dc_m_ready_w),
        .m_header   (dc_m_hdr_w),
        .m_data     (dc_m_data_w),
        .m_skp      (dc_m_skp_w)
    );

    usb3_gen2_tx_gearbox #(
        .DW (DW)
    ) u_gearbox (
        .clk      (clk),
        .rst      (rst),
        .s_valid  (dc_m_valid_w),
        .s_ready  (dc_m_ready_w),
        .s_header (dc_m_hdr_w),
        .s_data   (dc_m_data_w),
        .s_skp    (dc_m_skp_w),
        .m_valid  (m_valid),
        .m_data   (m_data)
    );

    // Block scheduler state.
    logic [2:0]  sync_mode_q;
    logic [15:0] sync_cnt_q;
    logic        sync_zero_q;
    logic        sds_sent_q;
    logic [6:0]  skp_y_q;
    logic [1:0]  skp_pend_q;
    logic        skp_allowed_q;

    wire tx_os_mode_w = (tx_tseq | tx_ts1 | tx_ts2) & ~tx_data;
    wire [2:0] training_mode_w = {tx_tseq, tx_ts1, tx_ts2};
    wire [7:0] ts_id_w = tx_tseq ? GEN2_SYM_TSEQ :
                         tx_ts2  ? GEN2_SYM_TS2  : GEN2_SYM_TS1;
    wire [7:0] ts_cfg_w = tx_tseq ? 8'h00 : link_config;
    wire [127:0] ts_payload_w = {
        {10{ts_id_w}}, ts_cfg_w, 8'h00, {4{ts_id_w}}
    };
    wire [15:0] sync_limit_w = tx_tseq ? 16'(SYNC_INTERVAL_TSEQ - 1) :
                                         16'(SYNC_INTERVAL_TS - 1);

    // SKP Ordered Set: 20 x 0xCC + 0x33 + 3 LFSR bytes (LSB first: Sym0=CC..Sym19=CC,
    // Sym20=33, Sym21={~lfsr[22], lfsr[22:16]}, Sym22=lfsr[15:8], Sym23=lfsr[7:0]).
    wire [191:0] skp_payload_w = {
        lfsr_state_w[7:0],
        lfsr_state_w[15:8],
        {~lfsr_state_w[22], lfsr_state_w[22:16]},
        GEN2_SYM_SKPEND,
        {20{GEN2_SYM_SKP}}
    };

    // Priority selection when enable && dc_s_ready_w.
    logic sel_sync_w, sel_skp_w, sel_sds_w, sel_data_w, sel_ts_w;
    logic fire_w;

    always_comb begin
        sel_sync_w = 1'b0;
        sel_skp_w  = 1'b0;
        sel_sds_w  = 1'b0;
        sel_data_w = 1'b0;
        sel_ts_w   = 1'b0;

        if (enable) begin
            // Remember the mode of the last accepted SYNC, not the last clock:
            // transitions must open with SYNC even when dc_s_ready_w is low.
            if (tx_os_mode_w && (sync_zero_q || training_mode_w != sync_mode_q)) begin
                sel_sync_w = 1'b1;
            end else if ((skp_pend_q != 2'd0) && skp_allowed_q) begin
                sel_skp_w  = 1'b1;
            end else if (tx_data && !sds_sent_q) begin
                sel_sds_w  = 1'b1;
            end else if (tx_data && sds_sent_q) begin
                sel_data_w = 1'b1;
            end else if (tx_os_mode_w) begin
                sel_ts_w   = 1'b1;
            end
        end

        fire_w = enable && dc_s_ready_w &&
                 (sel_sync_w || sel_skp_w || sel_sds_w || sel_data_w || sel_ts_w);

        // Scrambler inputs.
        scr_init_w = fire_w && sel_sync_w;
        scr_ce_w   = fire_w && (sel_sds_w || sel_data_w || sel_ts_w);
        scr_mask_w = sel_data_w ? 16'hFFFF :
                     sel_ts_w   ? 16'hFFFE : 16'h0000;
        scr_in_w   = sel_sync_w ? GEN2_SYNC_PAYLOAD :
                     sel_sds_w  ? GEN2_SDS_PAYLOAD  :
                     sel_data_w ? (s_valid ? s_data : GEN2_IDLE_PAYLOAD) :
                                  ts_payload_w;

        // DC balance inputs.
        dc_s_valid_w  = fire_w;
        dc_s_hdr_w    = sel_data_w ? GEN2_HDR_DATA : GEN2_HDR_CTRL;
        dc_s_data_w   = sel_skp_w  ? skp_payload_w : {64'd0, scr_out_w};
        dc_s_skp_w    = sel_skp_w;
        dc_s_ts_w     = sel_ts_w;
        dc_s_dc_rst_w = sel_sds_w || sel_data_w;
    end

    always_ff @(posedge clk) begin
        if (rst || !enable) begin
            sync_mode_q   <= 3'b000;
            sync_cnt_q    <= 16'd0;
            sync_zero_q   <= 1'b1;
            sds_sent_q    <= 1'b0;
            skp_y_q       <= 7'd0;
            skp_pend_q    <= 2'd0;
            skp_allowed_q <= 1'b1;
        end else begin
            // Hold SKP counter at 0 during TSEQ (restarts in Polling.Active).
            if (tx_tseq && !tx_data) begin
                skp_y_q    <= 7'd0;
                skp_pend_q <= 2'd0;
            end

            if (fire_w) begin
                // SYNC / SDS tracking.
                if (sel_sync_w) begin
                    // Count the TS ordered sets *between* SYNCs, not SYNC itself.
                    sync_mode_q <= training_mode_w;
                    sync_cnt_q  <= 16'd0;
                    sync_zero_q <= 1'b0;
                    sds_sent_q  <= 1'b0;
                end else if (sel_sds_w) begin
                    sds_sent_q  <= 1'b1;
                    sync_cnt_q  <= 16'd0;
                    sync_zero_q <= 1'b1;
                end else if (sel_ts_w) begin
                    sds_sent_q <= 1'b0;
                    if (sync_cnt_q >= sync_limit_w) begin
                        sync_cnt_q  <= 16'd0;
                        sync_zero_q <= 1'b1;
                    end else begin
                        sync_cnt_q <= sync_cnt_q + 16'd1;
                    end
                end

                // SKP scheduling (1 SKP per 40 non-SKP blocks, never mid-packet).
                // USB 3.2 6.4.3: transmitter may buffer up to 3 SKP Ordered Sets
                // when deferred across a full 1024B packet (66 blocks).
                if (sel_skp_w) begin
                    if (skp_pend_q != 2'd0) begin
                        skp_pend_q <= skp_pend_q - 2'd1;
                    end
                end else begin
                    skp_allowed_q <= sel_sync_w || sel_sds_w ||
                                     (sel_ts_w && !tx_tseq) ||
                                     (sel_data_w && (!s_valid || s_last));
                    if (!(tx_tseq && !tx_data)) begin
                        if (skp_y_q >= 7'(SKP_INTERVAL - 1)) begin
                            skp_y_q <= 7'd0;
                            if (skp_pend_q < 2'd3) begin
                                skp_pend_q <= skp_pend_q + 2'd1;
                            end
                        end else begin
                            skp_y_q <= skp_y_q + 7'd1;
                        end
                    end
                end
            end
        end
    end

    assign s_ready         = fire_w && sel_data_w;
    assign tx_os_pulse     = fire_w && sel_ts_w;
    assign tx_idle_pulse   = fire_w && sel_data_w && !s_valid;
    assign skp_pending_out = (skp_pend_q != 2'd0);

endmodule


module usb3_gen2_rx #(
    parameter int DW   = 80,
    parameter int N_TS = 8
) (
    input  wire         clk,
    input  wire         rst,

    input  wire          s_valid,
    input  wire [DW-1:0] s_data,

    // Descrambled 128-bit Data Block stream (valid only when data_stream=1).
    output wire         m_valid,
    output wire [127:0] m_data,
    output wire         data_stream,

    // Ordered Set & alignment status (rx_clk domain).
    output wire         aligned,
    output wire         locked,
    output wire         polarity,
    output wire         align_err,
    output wire         rx_tseq,
    output wire         rx_ts1,
    output wire         rx_ts2,
    output wire [7:0]   rx_ts_link_cfg,
    output wire         rx_sds,
    output wire         rx_sync,
    output wire         rx_skp,
    output wire [15:0]  blk_count,
    output wire [15:0]  hdr_err_count
);
    import usb3_pkg::*;

    wire         aln_v_w;
    wire [3:0]   aln_hdr_w;
    wire [127:0] aln_data_w;
    wire         aln_sync_w;
    wire         aln_herr_w;
    wire         aln_aligned_w, aln_locked_w, aln_pol_w, aln_err_w;
    wire         aln_skp_w;
    wire [5:0]   aln_skp_cnt_w;
    wire [22:0]  aln_skp_lfsr_w;

    usb3_gen2_block_aligner #(
        .DW (DW)
    ) u_aligner (
        .clk          (clk),
        .rst          (rst),
        .s_valid      (s_valid),
        .s_data       (s_data),
        .m_valid      (aln_v_w),
        .m_header     (aln_hdr_w),
        .m_data       (aln_data_w),
        .m_sync       (aln_sync_w),
        .m_header_err (aln_herr_w),
        .aligned      (aln_aligned_w),
        .locked       (aln_locked_w),
        .polarity     (aln_pol_w),
        .align_err    (aln_err_w),
        .skp_valid    (aln_skp_w),
        .skp_count    (aln_skp_cnt_w),
        .skp_lfsr     (aln_skp_lfsr_w)
    );

    wire is_ctrl_w = (aln_hdr_w == GEN2_HDR_CTRL);
    wire is_sync_w = aln_v_w && is_ctrl_w && aln_sync_w;
    wire is_sds_w  = aln_v_w && is_ctrl_w && !aln_sync_w && (aln_data_w[7:0] == GEN2_SYM_SDS);

    wire [15:0] desc_mask_w = !is_ctrl_w ? 16'hFFFF :
                              (is_sync_w || is_sds_w) ? 16'h0000 : 16'hFFFE;
    wire        desc_ce_w   = aln_v_w && !is_sync_w;
    wire [127:0] desc_data_w;

    usb3_gen2_scrambler #(
        .SEED (GEN2_LFSR_SEED)
    ) u_descrambler (
        .clk           (clk),
        .rst           (rst),
        .init          (is_sync_w),
        .ce            (desc_ce_w),
        .scramble_mask (desc_mask_w),
        .data_in       (aln_data_w),
        .data_out      (desc_data_w),
        .state_out     ()
    );

    // Register descrambled block before TS matching and output.
    logic         d_v_q;
    logic         d_ctl_q;
    logic         d_sync_q;
    logic         d_sds_q;
    logic [127:0] d_data_q;

    logic         data_stream_q;
    logic [3:0]   tseq_cnt_q, ts1_cnt_q, ts2_cnt_q;
    logic         rx_tseq_q, rx_ts1_q, rx_ts2_q;
    logic [7:0]   link_cfg_q;
    logic [15:0]  blk_cnt_q, herr_cnt_q;

    // Match TS1/TS2/TSEQ on Symbols 0..13 (Symbols 14..15 are DC balance).
    function automatic logic match_ts(
        input logic [127:0] blk,
        input logic [7:0]   id,
        input logic         check_cfg_zero
    );
        logic ok;
        begin
            ok = (blk[7:0]   == id) &&
                 (blk[15:8]  == id) &&
                 (blk[23:16] == id) &&
                 (blk[31:24] == id) &&
                 (blk[39:32] == 8'h00) &&
                 (!check_cfg_zero || (blk[47:40] == 8'h00));
            for (int i = 6; i < 14; i++) begin
                ok = ok && (blk[i*8 +: 8] == id);
            end
            match_ts = ok;
        end
    endfunction

    wire m_tseq_w = d_v_q && d_ctl_q && !d_sync_q && match_ts(d_data_q, GEN2_SYM_TSEQ, 1'b1);
    wire m_ts1_w  = d_v_q && d_ctl_q && !d_sync_q && match_ts(d_data_q, GEN2_SYM_TS1,  1'b0);
    wire m_ts2_w  = d_v_q && d_ctl_q && !d_sync_q && match_ts(d_data_q, GEN2_SYM_TS2,  1'b0);

    always_ff @(posedge clk) begin
        if (rst) begin
            d_v_q         <= 1'b0;
            d_ctl_q       <= 1'b0;
            d_sync_q      <= 1'b0;
            d_sds_q       <= 1'b0;
            d_data_q      <= 128'd0;
            data_stream_q <= 1'b0;
            tseq_cnt_q    <= 4'd0;
            ts1_cnt_q     <= 4'd0;
            ts2_cnt_q     <= 4'd0;
            rx_tseq_q     <= 1'b0;
            rx_ts1_q      <= 1'b0;
            rx_ts2_q      <= 1'b0;
            link_cfg_q    <= 8'd0;
            blk_cnt_q     <= 16'd0;
            herr_cnt_q    <= 16'd0;
        end else begin
            d_v_q    <= aln_v_w;
            d_ctl_q  <= is_ctrl_w;
            d_sync_q <= is_sync_w;
            d_sds_q  <= is_sds_w;
            d_data_q <= desc_data_w;

            rx_tseq_q <= 1'b0;
            rx_ts1_q  <= 1'b0;
            rx_ts2_q  <= 1'b0;

            if (aln_v_w) begin
                blk_cnt_q <= blk_cnt_q + 16'd1;
                if (aln_herr_w) begin
                    herr_cnt_q <= herr_cnt_q + 16'd1;
                end
            end

            // Data stream enters on SDS and exits on any other control block or align error.
            if (aln_err_w) begin
                data_stream_q <= 1'b0;
            end else if (d_v_q && d_ctl_q) begin
                data_stream_q <= d_sds_q;
            end

            // Consecutive TS detection (SYNC and SKP do not reset counts).
            if (aln_err_w) begin
                tseq_cnt_q <= 4'd0;
                ts1_cnt_q  <= 4'd0;
                ts2_cnt_q  <= 4'd0;
            end else if (d_v_q && !d_sync_q) begin
                if (m_tseq_w) begin
                    if (tseq_cnt_q == 4'(N_TS - 1)) begin
                        rx_tseq_q  <= 1'b1;
                        tseq_cnt_q <= 4'd0;
                    end else begin
                        tseq_cnt_q <= tseq_cnt_q + 4'd1;
                    end
                end else begin
                    tseq_cnt_q <= 4'd0;
                end

                if (m_ts1_w) begin
                    link_cfg_q <= d_data_q[47:40];
                    if (ts1_cnt_q == 4'(N_TS - 1)) begin
                        rx_ts1_q  <= 1'b1;
                        ts1_cnt_q <= 4'd0;
                    end else begin
                        ts1_cnt_q <= ts1_cnt_q + 4'd1;
                    end
                end else begin
                    ts1_cnt_q <= 4'd0;
                end

                if (m_ts2_w) begin
                    link_cfg_q <= d_data_q[47:40];
                    if (ts2_cnt_q == 4'(N_TS - 1)) begin
                        rx_ts2_q  <= 1'b1;
                        ts2_cnt_q <= 4'd0;
                    end else begin
                        ts2_cnt_q <= ts2_cnt_q + 4'd1;
                    end
                end else begin
                    ts2_cnt_q <= 4'd0;
                end
            end
        end
    end

    assign m_valid        = d_v_q && !d_ctl_q && data_stream_q;
    assign m_data         = d_data_q;
    assign data_stream    = data_stream_q;
    assign aligned        = aln_aligned_w;
    assign locked         = aln_locked_w;
    assign polarity       = aln_pol_w;
    assign align_err      = aln_err_w;
    assign rx_tseq        = rx_tseq_q;
    assign rx_ts1         = rx_ts1_q;
    assign rx_ts2         = rx_ts2_q;
    assign rx_ts_link_cfg = link_cfg_q;
    assign rx_sds         = d_v_q && d_sds_q;
    assign rx_sync        = d_v_q && d_sync_q;
    assign rx_skp         = aln_skp_w;
    assign blk_count      = blk_cnt_q;
    assign hdr_err_count  = herr_cnt_q;

endmodule

`default_nettype wire

// ===== rtl/gen2/usb3_gen2_framing.sv =====
//==============================================================================
// Module Name  : usb3_gen2_framing (usb3_gen2_link_tx and usb3_gen2_link_rx)
// Description  : USB 3.2 Gen 2 (10 Gbps) byte-level packet framer & parser
//                bridging the 32-bit K-code Link Layer interface (sys_clk) to
//                128-bit Data Blocks (tx_clk / rx_clk).
//                - usb3_gen2_link_tx:
//                  * Translates Gen 1 K-code framing (SHP/SDP/END/EDB/SLC/EPF)
//                    into Gen 2 byte framing (9Ah/95h/96h/65h/69h/4Bh/36h).
//                  * Inserts the 4-byte Length Field Replica ({len, len}) after
//                    every non-deferred Data Packet Header (DW0[4:0]==5'h08)
//                    and keeps DPH+DPP contiguous as one atomic transmission
//                    unit (no Idle symbols inside a unit, USB 3.2 7.2.1.2.3).
//                  * Gray CDC publishes complete units, or a buffered prefix
//                    for the board's guaranteed-rate full Bulk IN source.
//                  * Respects skp_pending at unit boundaries so Gen2TX can
//                    insert SKP Ordered Sets between packets.
//                - usb3_gen2_link_rx:
//                  * Parses an unaligned 16-byte window, skips Logical Idle,
//                    matches 3 of 4 framing symbols, and compares both length
//                    replicas with fallback to the DPH length.
//                  * Reconstructs Gen 1 32-bit K-code framing words for the
//                    shared Link Layer and routes LGOOD/LCRD/LBAD Link Commands
//                    directly to the fast source_lc bypass FIFO (with CRC-5
//                    voting across both 16-bit copies).
// Clock Domain : sys_clk <-> tx_clk / rx_clk (nominally 125 MHz, asynchronous).
// Reset Type   : rst, active-high synchronous per domain.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_link_tx #(
    parameter bit WIDE_BULK = 1'b0,
    // Opt in only for the continuous, two-word BRAM source at 125 MHz.
    // Arbitrarily stalled stream sources must use store-and-forward.
    parameter bit EARLY_BULK_IN = 1'b0
) (
    input  wire         sys_clk,
    input  wire         sys_rst,
    input  wire         tx_clk,
    input  wire         tx_rst,

    // Link Layer TX interface (sys_clk, Symbol 0 in [7:0]).
    input  wire         s_valid,
    output wire         s_ready,
    input  wire [31:0]  s_data,
    input  wire [3:0]   s_ctrl,
    input  wire         flush,

    // Fast Link Command TX bypass (sys_clk): LGOOD/LCRD/LBAD/LRTY queued
    // independently of any 1024B DPP being stored in u_tx_unit_fifo, and
    // emitted in tx_clk ahead of buffered packets at unit boundaries so
    // LGOOD never violates the host's 3.0 us PENDING_HP_TIMER (usb3_pipe 5.13).
    input  wire         s_lc_valid,
    output wire         s_lc_ready,
    input  wire [31:0]  s_lc_data,

    // SKP pending feedback from usb3_gen2_tx (tx_clk).
    input  wire         skp_pending,

    // 128-bit Data Block output to usb3_gen2_tx (tx_clk).
    output wire         m_valid,
    input  wire         m_ready,
    output wire [127:0] m_data,
    output wire         m_last,

    // A full second payload word shares s_valid/s_ready with s_data.
    input  wire         s_hi_valid = 1'b0,
    input  wire [31:0]  s_hi_data  = 32'd0,
    // Aligned endpoint-RAM max packets only. All lanes share one handshake.
    input  wire         s_quad_valid = 1'b0,
    input  wire [63:0]  s_quad_data = 64'd0
);
    import usb3_pkg::*;

    // Map a 32-bit Gen 1 link word (data + ctrl) into Gen 2 bytes.
    function automatic logic [31:0] map_gen2_word(
        input logic [31:0] d,
        input logic [3:0]  c,
        input logic        is_dph_start
    );
        logic [31:0] o;
        begin
            for (int i = 0; i < 4; i++) begin
                logic [7:0] b;
                b = d[i*8 +: 8];
                if (c[i]) begin
                    case (b)
                        SYM_SHP: o[i*8 +: 8] = is_dph_start ? GEN2_SYM_DPHP : GEN2_SYM_SHP;
                        SYM_SDP: o[i*8 +: 8] = GEN2_SYM_SDP;
                        SYM_EDB: o[i*8 +: 8] = GEN2_SYM_EDB;
                        SYM_END: o[i*8 +: 8] = GEN2_SYM_END;
                        SYM_SLC: o[i*8 +: 8] = GEN2_SYM_SLC;
                        SYM_EPF: o[i*8 +: 8] = GEN2_SYM_EPF;
                        default: o[i*8 +: 8] = b;
                    endcase
                end else begin
                    o[i*8 +: 8] = b;
                end
            end
            map_gen2_word = o;
        end
    endfunction

    // -------------------------------------------------------------------------
    // sys_clk domain: pack Gen 2 unit chunks into 128-bit Data Blocks directly
    // (16 B/block, tail padded with 0x5A, last=1 on final block of each atomic
    // unit), then push complete 128-bit blocks into an async FIFO to tx_clk.
    // Units are released via a Gray counter. Most wait for their last block.
    // -------------------------------------------------------------------------
    localparam logic [2:0] TX_IDLE      = 3'd0;
    localparam logic [2:0] TX_HP_START  = 3'd1;
    localparam logic [2:0] TX_HP_BODY   = 3'd2;
    localparam logic [2:0] TX_DPP_START = 3'd4;
    localparam logic [2:0] TX_DPP_BODY  = 3'd5;
    localparam logic [2:0] TX_LC_BODY   = 3'd6;

    logic [2:0]  tx_st_q;
    logic [1:0]  hp_idx_q;
    logic        is_dph_q;
    logic [15:0] dph_len_q;
    logic [31:0] saved_w0_q;
    logic [3:0]  saved_c0_q;

    // Up to 12 residual bytes plus a complete 16-byte payload beat.
    logic [223:0] sys_acc_q;
    logic [4:0]   sys_fill_q;
    logic         sys_ending_q;

    // Four-phase flush: reset BOTH pointers of both FIFOs, the publication
    // counters and the TX prefetch queues. Draining one entry per clock is
    // not sufficient for a short Recovery. Hold the request even if tx_clk
    // stops, and do not accept a new unit until TX has left reset. A second
    // flush during release needs no new request: no write was possible.
    logic flush_req_q;
    (* ASYNC_REG = "TRUE" *) logic flush_s1_q, flush_s2_q;
    (* ASYNC_REG = "TRUE" *) logic ack_s1_q, ack_s2_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            flush_req_q <= 1'b1;
            ack_s1_q <= 1'b0;
            ack_s2_q <= 1'b0;
        end else begin
            ack_s1_q <= flush_s2_q;
            ack_s2_q <= ack_s1_q;
            if (flush_req_q) begin
                if (ack_s2_q && !flush) flush_req_q <= 1'b0;
            end else if (flush && !ack_s2_q) flush_req_q <= 1'b1;
        end
    end
    always_ff @(posedge tx_clk) begin
        if (tx_rst) begin
            flush_s1_q <= 1'b0;
            flush_s2_q <= 1'b0;
        end else begin
            flush_s1_q <= flush_req_q;
            flush_s2_q <= flush_s1_q;
        end
    end
    wire wr_reset_w = sys_rst || flush || flush_req_q || ack_s2_q;
    wire rd_reset_w = tx_rst || flush_s2_q;
    // Stop accepting input immediately, but hold the Gray write pointers
    // steady until TX is in reset. A jump to zero can change multiple bits.
    wire wr_ptr_reset_w = sys_rst || ack_s2_q;

    wire         fifo_full_w;
    wire         sys_blk_full_w = (sys_fill_q >= 5'd16);
    wire         sys_blk_pad_w  = sys_ending_q && (sys_fill_q != 5'd0) && !sys_blk_full_w;
    // Suppress writes and publication throughout the flush handshake.
    // Safety guard: if sys_ending_q asserts with sys_fill_q==0, emit an IDLE
    // terminator block with last=1 so sys_ending_q never stalls permanently.
    wire         sys_blk_end0_w = sys_ending_q && (sys_fill_q == 5'd0);
    wire         fifo_wr_en_w   = !wr_reset_w && (sys_blk_full_w || sys_blk_pad_w || sys_blk_end0_w) && !fifo_full_w;
    wire         sys_blk_last_w = sys_blk_pad_w || sys_blk_end0_w || (sys_ending_q && (sys_fill_q == 5'd16));

    logic [127:0] fifo_wr_blk_w;
    always_comb begin
        for (int b = 0; b < 16; b++) begin
            if (5'(b) < sys_fill_q) begin
                fifo_wr_blk_w[b*8 +: 8] = sys_acc_q[b*8 +: 8];
            end else begin
                fifo_wr_blk_w[b*8 +: 8] = GEN2_SYM_IDLE;
            end
        end
    end
    wire [128:0] fifo_wr_data_w = {sys_blk_last_w, fifo_wr_blk_w};

    // Accept at most 8 bytes when <=16 bytes remain after a concurrent write.
    wire [4:0] sys_fill_after_wr_w = fifo_wr_en_w ?
                                     (sys_blk_full_w ? (sys_fill_q - 5'd16) : 5'd0) :
                                     sys_fill_q;
    // CRITICAL: Wait until sys_ending_q is 0 (previous atomic unit completely
    // flushed to FIFO) BEFORE accepting a new chunk, so a new LC/HP can NEVER
    // overwrite/mix with sys_ending_q's final block AND wait for !fifo_full_w
    // when sys_fill_after_wr_w >= 16! Also note: if sys_fill_q==16 && sys_ending_q==1
    // and fifo_wr_en_w==1 (sys_blk_last_w==1), next_fill=0, so chunk_space_w is safe
    // ONLY if we also check `!(fifo_wr_en_w && sys_blk_last_w)` OR keep sys_ending_q
    // cleanly separated! Even simpler and 100% bug-free: require `!sys_ending_q`
    // (1-cycle boundary between units is negligible vs 10G 125MHz budget, and
    // eliminates any same-cycle sys_ending_q clear/set race!).
    wire       chunk_space_w = !sys_ending_q && (sys_fill_after_wr_w <= 5'd16);

    wire is_shp_w = (s_ctrl == 4'b1111) && (s_data == FRAMING_SHP);
    wire is_slc_w = (s_ctrl == 4'b1111) && (s_data == FRAMING_SLC);
    wire is_edb_w = (s_ctrl == 4'b1111) && (s_data == FRAMING_EDB);

    // Detect EPF byte position inside a DPP word (only valid on K-symbols).
    logic       epf_hit_w;
    logic [2:0] epf_bytes_w;
    always_comb begin
        epf_hit_w   = 1'b0;
        epf_bytes_w = 3'd4;
        if (s_ctrl[0] && (s_data[7:0] == SYM_EPF)) begin
            epf_hit_w = 1'b1; epf_bytes_w = 3'd1;
        end else if (s_ctrl[1] && (s_data[15:8] == SYM_EPF)) begin
            epf_hit_w = 1'b1; epf_bytes_w = 3'd2;
        end else if (s_ctrl[2] && (s_data[23:16] == SYM_EPF)) begin
            epf_hit_w = 1'b1; epf_bytes_w = 3'd3;
        end else if (s_ctrl[3] && (s_data[31:24] == SYM_EPF)) begin
            epf_hit_w = 1'b1; epf_bytes_w = 3'd4;
        end
    end

    logic        s_ready_w;
    logic        chunk_en_w;
    logic [31:0] chunk_data_w;
    logic [2:0]  chunk_bytes_w;
    logic        chunk_last_w;
    // Use both internal lanes for framing, too. SHP is retained until DW0
    // identifies the packet type, and the length replica precedes SDP/EDB.
    wire payload_pair_w = WIDE_BULK && (tx_st_q == TX_DPP_BODY) && s_hi_valid &&
                          (s_ctrl == 4'h0) && (dph_len_q >= 16'd8);
    wire payload_quad_w = payload_pair_w && s_quad_valid && (dph_len_q >= 16'd16);
    wire payload_space_w = chunk_space_w && (!payload_quad_w || sys_fill_after_wr_w <= 5'd12);
    wire chunk_pair_w = payload_pair_w || tx_st_q == TX_HP_START || tx_st_q == TX_DPP_START;
    wire [31:0] chunk_high_w = tx_st_q == TX_HP_START ? s_data :
                               tx_st_q == TX_DPP_START ? map_gen2_word(s_data, s_ctrl, 1'b0) : s_hi_data;

    always_comb begin
        s_ready_w     = 1'b0;
        chunk_en_w    = 1'b0;
        chunk_data_w  = 32'd0;
        chunk_bytes_w = 3'd4;
        chunk_last_w  = 1'b0;

        if (!wr_reset_w) begin
            case (tx_st_q)
                TX_IDLE: begin
                    if (is_shp_w) begin
                        s_ready_w = 1'b1;
                    end else if (is_slc_w) begin
                        s_ready_w     = chunk_space_w;
                        chunk_en_w    = s_valid && chunk_space_w;
                        chunk_data_w  = map_gen2_word(s_data, s_ctrl, 1'b0);
                        chunk_bytes_w = 3'd4;
                        chunk_last_w  = 1'b0;
                    end else begin
                        s_ready_w = 1'b1;
                    end
                end

                TX_HP_START: begin
                    s_ready_w     = chunk_space_w;
                    chunk_en_w    = s_valid && chunk_space_w;
                    chunk_data_w  = map_gen2_word(saved_w0_q, saved_c0_q, (s_data[4:0] == TYPE_DP));
                    chunk_bytes_w = 3'd4;
                    chunk_last_w  = 1'b0;
                end

                TX_HP_BODY: begin
                    s_ready_w     = chunk_space_w;
                    chunk_en_w    = s_valid && chunk_space_w;
                    chunk_data_w  = s_data;
                    chunk_bytes_w = 3'd4;
                    chunk_last_w  = (hp_idx_q == 2'd3) && !is_dph_q;
                end

                TX_DPP_START: begin
                    s_ready_w     = chunk_space_w;
                    chunk_en_w    = s_valid && chunk_space_w;
                    chunk_data_w  = {dph_len_q, dph_len_q};
                    chunk_bytes_w = 3'd4;
                    chunk_last_w  = is_edb_w;
                end

                TX_DPP_BODY: begin
                    s_ready_w     = payload_space_w;
                    chunk_en_w    = s_valid && payload_space_w;
                    chunk_data_w  = map_gen2_word(s_data, s_ctrl, 1'b0);
                    chunk_bytes_w = epf_bytes_w;
                    chunk_last_w  = epf_hit_w;
                end

                TX_LC_BODY: begin
                    s_ready_w     = chunk_space_w;
                    chunk_en_w    = s_valid && chunk_space_w;
                    chunk_data_w  = s_data;
                    chunk_bytes_w = 3'd4;
                    chunk_last_w  = 1'b1;
                end

                default: s_ready_w = 1'b1;
            endcase
        end
    end

    assign s_ready = s_ready_w;

    // One publication per unit. An EP1 IN max packet has 67 blocks including
    // header, length replica, SDP, CRC and END. After 33 paired beats the
    // accumulator has seen 28+264=292 B; the 18th full block can be committed.
    // The remaining 95 beats + CRC/END + pad write need at most 98 clocks,
    // versus ~109 clocks to the final block on the wire. This margin covers
    // clock tolerance, pointer synchronization and the two-entry prefetch.
    // A blocked FIFO can only delay consumption here: it holds 256 blocks,
    // much more than one packet. Do not release if any early beat was narrow.
    // A four-word RAM source can outrun the 80-bit gearbox. Publish on
    // block 7 (28 + 6*16 = 124 bytes staged); 58 payload clocks remain.
    // Up to 256 one-block units plus two prefetched entries can be pending.
    // An 8-bit counter aliases 256 outstanding units with an empty queue.
    logic [8:0] units_wr_bin_q, units_wr_gray_q;
    logic full_in_q, published_q;
    wire publish_prefix_w = EARLY_BULK_IN && WIDE_BULK && full_in_q &&
                            !published_q && tx_st_q == TX_DPP_BODY &&
                            (dph_len_q == 16'd760 || (dph_len_q == 16'd928 && s_valid && payload_quad_w)) &&
                            fifo_wr_en_w && !sys_blk_last_w;
    wire unit_done_wr_w = publish_prefix_w || (fifo_wr_en_w && sys_blk_last_w && !published_q);

    always_ff @(posedge sys_clk) begin
        if (wr_reset_w || (fifo_wr_en_w && sys_blk_last_w)) begin
            full_in_q <= 1'b0;
            published_q <= 1'b0;
        end else begin
            if (tx_st_q == TX_HP_BODY && hp_idx_q == 2'd1 && chunk_en_w)
                full_in_q <= is_dph_q && s_data[31:16] == 16'd1024 && s_data[11:7] == 5'b00011;
            if (tx_st_q == TX_DPP_BODY && chunk_en_w && !chunk_pair_w)
                full_in_q <= 1'b0;
            if (publish_prefix_w) published_q <= 1'b1;
        end
    end

    always_ff @(posedge sys_clk) begin
        if (wr_ptr_reset_w) begin
            units_wr_bin_q  <= '0;
            units_wr_gray_q <= '0;
        end else if (unit_done_wr_w) begin
            logic [8:0] nxt;
            nxt = units_wr_bin_q + 9'd1;
            units_wr_bin_q  <= nxt;
            units_wr_gray_q <= nxt ^ (nxt >> 1);
        end
    end

    always_ff @(posedge sys_clk) begin
        if (wr_reset_w) begin
            tx_st_q         <= TX_IDLE;
            hp_idx_q        <= 2'd0;
            is_dph_q        <= 1'b0;
            dph_len_q       <= 16'd0;
            saved_w0_q      <= 32'd0;
            saved_c0_q      <= 4'd0;
            sys_acc_q       <= '0;
            sys_fill_q      <= 5'd0;
            sys_ending_q    <= 1'b0;
        end else begin
            logic [223:0] next_acc;
            logic [4:0]   next_fill;

            // Note: keep TX accumulator aligned cleanly on 4-byte boundaries
            // per atomic unit (sys_ending_q flushes last block before next unit).

            begin : pack_unit
                next_acc  = fifo_wr_en_w ? (sys_blk_full_w ? {128'd0, sys_acc_q[223:128]} : '0) : sys_acc_q;
                next_fill = sys_fill_after_wr_w;

                if (fifo_wr_en_w && sys_blk_last_w) begin
                    sys_ending_q <= 1'b0;
                end

                if (chunk_en_w) begin
                    // Only the final EPF beat can be short. All insertions are
                    // word aligned; fill masks unused bytes on the padded write.
                    if (payload_quad_w) begin
                        // 28 header bytes leave 12 bytes at every quad beat.
                        next_acc[223:96] = {s_quad_data,s_hi_data,s_data};
                        next_fill = 5'd28;
                    end else begin
                        next_acc[next_fill[4:2]*32 +: 32] = chunk_data_w;
                        if (chunk_pair_w) next_acc[next_fill[4:2]*32 + 32 +: 32] = chunk_high_w;
                        next_fill = next_fill + (chunk_pair_w ? 5'd8 : {2'd0, chunk_bytes_w});
                    end
                    if (chunk_last_w) begin
                        sys_ending_q <= 1'b1;
                    end
                end

                sys_acc_q  <= next_acc;
                sys_fill_q <= next_fill;

                case (tx_st_q)
                    TX_IDLE: begin
                        if (s_valid && is_shp_w) begin
                            saved_w0_q <= s_data;
                            saved_c0_q <= s_ctrl;
                            tx_st_q    <= TX_HP_START;
                        end else if (s_valid && is_slc_w && chunk_space_w) begin
                            tx_st_q <= TX_LC_BODY;
                        end
                    end
                    TX_HP_START: begin
                        if (s_valid && chunk_space_w) begin
                            is_dph_q <= (s_data[4:0] == TYPE_DP);
                            hp_idx_q <= 2'd1;
                            tx_st_q  <= TX_HP_BODY;
                        end
                    end
                    TX_HP_BODY: begin
                        if (s_valid && chunk_space_w) begin
                            if (hp_idx_q == 2'd1) dph_len_q <= s_data[31:16];
                            if (hp_idx_q == 2'd3) begin
                                hp_idx_q <= 2'd0;
                                tx_st_q  <= is_dph_q ? TX_DPP_START : TX_IDLE;
                            end else begin
                                hp_idx_q <= hp_idx_q + 2'd1;
                            end
                        end
                    end
                    TX_DPP_START: begin
                        if (s_valid && chunk_space_w) begin
                            tx_st_q <= is_edb_w ? TX_IDLE : TX_DPP_BODY;
                        end
                    end
                    TX_DPP_BODY: begin
                        if (chunk_en_w) begin
                            if (WIDE_BULK) begin
                                dph_len_q <= (dph_len_q < 16'd4) ? 16'd0 :
                                             dph_len_q - (payload_quad_w ? 16'd16 : chunk_pair_w ? 16'd8 : 16'd4);
                            end
                            if (epf_hit_w) tx_st_q <= TX_IDLE;
                        end
                    end
                    TX_LC_BODY: begin
                        if (s_valid && chunk_space_w) tx_st_q <= TX_IDLE;
                    end
                    default: tx_st_q <= TX_IDLE;
                endcase
            end
        end
    end

    // 256-entry x 129-bit (4096 B) async block FIFO: holds >= 3 full 1024 B DPH+DPP units
    // so back-to-back Bulk IN packets + LCs never stall the TX framer.
    wire         fifo_rd_en_w;
    wire [128:0] fifo_rd_data_w;
    wire         fifo_rd_valid_w;
    wire         fifo_rd_empty_w;

    usb3_async_fifo #(
        .DATA_WIDTH (129),
        .ADDR_WIDTH (8)
    ) u_tx_unit_fifo (
        .wr_clk   (sys_clk),
        .wr_rst   (wr_ptr_reset_w),
        .wr_en    (fifo_wr_en_w),
        .wr_data  (fifo_wr_data_w),
        .wr_full  (fifo_full_w),
        .rd_clk   (tx_clk),
        .rd_rst   (rd_reset_w),
        .rd_en    (fifo_rd_en_w),
        .rd_data  (fifo_rd_data_w),
        .rd_valid (fifo_rd_valid_w),
        .rd_empty (fifo_rd_empty_w)
    );

    // 32-entry x 32-bit fast Link Command async FIFO (sys_clk -> tx_clk).
    // Each 32-bit entry is a complete 16B Gen 2 Data Block:
    //   {8x GEN2_SYM_IDLE, s_lc_data[31:0], GEN2_SYM_EPF, 3x GEN2_SYM_SLC}
    // Emitted with strict priority over u_tx_unit_fifo at packet boundaries!
    // Share the main FIFO's flush handshake so initial advertisements survive.
    wire        lc_fifo_full_w;
    wire        lc_fifo_rd_en_w;
    wire [31:0] lc_fifo_rd_data_w;
    wire        lc_fifo_rd_valid_w;
    wire        lc_fifo_rd_empty_w;

    assign s_lc_ready = !wr_reset_w && !lc_fifo_full_w;

    usb3_async_fifo #(
        .DATA_WIDTH (32),
        .ADDR_WIDTH (5)
    ) u_tx_lc_fifo (
        .wr_clk   (sys_clk),
        .wr_rst   (wr_ptr_reset_w),
        .wr_en    (s_lc_valid && s_lc_ready),
        .wr_data  (s_lc_data),
        .wr_full  (lc_fifo_full_w),
        .rd_clk   (tx_clk),
        .rd_rst   (rd_reset_w),
        .rd_en    (lc_fifo_rd_en_w),
        .rd_data  (lc_fifo_rd_data_w),
        .rd_valid (lc_fifo_rd_valid_w),
        .rd_empty (lc_fifo_rd_empty_w)
    );

    // -------------------------------------------------------------------------
    // tx_clk domain: release pre-packed 128-bit blocks back-to-back per unit
    // (16 B/cycle capability vs 9.7 B/cycle at line rate).
    // -------------------------------------------------------------------------
    (* ASYNC_REG = "TRUE" *) logic [8:0] units_wr_s1_q, units_wr_s2_q;
    logic [8:0]   units_rd_bin_q;
    logic         pf_valid_q, pf2_valid_q;
    logic [128:0] pf_data_q,  pf2_data_q;
    logic         lc_pf_valid_q, lc_pf2_valid_q;
    logic [31:0]  lc_pf_data_q,  lc_pf2_data_q;
    logic         in_unit_q;
    logic         skp_hold_q;

    // Only equality matters. Compare in Gray code without an extra three
    // cycles of delay; pf_valid_q still guards the actual FIFO read latency.
    wire [8:0] units_rd_gray_w = units_rd_bin_q ^ (units_rd_bin_q >> 1);
    wire       have_unit_w   = (units_wr_s2_q != units_rd_gray_w);

    // Priority at unit boundaries (when !in_unit_q):
    //   1. Pending SKP Ordered Sets (gated via !skp_hold_q && !skp_pending)
    //   2. Fast Link Command bypass (lc_pf_valid_q: LGOOD/LCRD/LBAD)
    //   3. Main unit FIFO (pf_valid_q && have_unit_w)
    wire can_emit_lc_w = !rd_reset_w && !in_unit_q && lc_pf_valid_q &&
                         !skp_hold_q && !skp_pending;
    wire out_fire_lc_w = can_emit_lc_w && m_ready;
    wire lc_pf_pop_w   = out_fire_lc_w;

    // Account for in-flight read latency (1 cycle between rd_en and rd_valid):
    // rd_valid_q is high whenever rd_en was asserted on the previous cycle, so
    // comparing against < 2 without tracking pending rd_en can over-fetch by 1!
    // Wait: usb3_async_fifo sets rd_valid <= rd_en on posedge rd_clk, so
    // fifo_rd_valid_w IS the in-flight item from last cycle's rd_en!
    // Thus pf_occ_w = pf_valid_q + pf2_valid_q + fifo_rd_valid_w - pf_pop_w
    // is exact (<= 2), EXCEPT when pf_valid_q==1 && pf2_valid_q==1 && rd_valid==1
    // && pf_pop_w==0, which cannot happen because rd_en was gated by occ < 2!
    wire [2:0] lc_pf_occ_w = {2'd0, lc_pf_valid_q} + {2'd0, lc_pf2_valid_q} +
                             {2'd0, lc_fifo_rd_valid_w} - {2'd0, lc_pf_pop_w};
    assign lc_fifo_rd_en_w = !lc_fifo_rd_empty_w && (lc_pf_occ_w < 3'd2);

    // CRITICAL: Also gate the START of a new unit with `!skp_pending` (not just
    // `skp_hold_q`)! Because `skp_pending` can assert AFTER the previous unit
    // finished (or while idle), gating on `!skp_pending` guarantees usb3_gen2_tx
    // emits all pending SKP Ordered Sets BEFORE starting the next 66-block
    // 1024B packet — preventing host elasticity-buffer underflow/overflow and
    // eliminating mid-transfer host-initiated TS1 Recovery!
    wire can_emit_w    = !rd_reset_w && pf_valid_q &&
                         (in_unit_q || (have_unit_w && !lc_pf_valid_q && !skp_hold_q && !skp_pending));
    wire out_fire_w    = can_emit_w && m_ready;
    wire pf_pop_w      = out_fire_w;

    wire [2:0] pf_occ_w = {2'd0, pf_valid_q} + {2'd0, pf2_valid_q} +
                          {2'd0, fifo_rd_valid_w} - {2'd0, pf_pop_w};
    assign fifo_rd_en_w = !fifo_rd_empty_w && (pf_occ_w < 3'd2);

    always_ff @(posedge tx_clk) begin
        if (rd_reset_w) begin
            units_wr_s1_q     <= '0;
            units_wr_s2_q     <= '0;
            units_rd_bin_q    <= '0;
            pf_valid_q        <= 1'b0;
            pf2_valid_q       <= 1'b0;
            pf_data_q         <= 129'd0;
            pf2_data_q        <= 129'd0;
            lc_pf_valid_q     <= 1'b0;
            lc_pf2_valid_q    <= 1'b0;
            lc_pf_data_q      <= 32'd0;
            lc_pf2_data_q     <= 32'd0;
            in_unit_q         <= 1'b0;
            skp_hold_q        <= 1'b0;
        end else begin
            units_wr_s1_q     <= units_wr_gray_q;
            units_wr_s2_q     <= units_wr_s1_q;

            case ({fifo_rd_valid_w, pf_pop_w})
                2'b10: begin
                    if (!pf_valid_q) begin
                        pf_valid_q <= 1'b1;
                        pf_data_q  <= fifo_rd_data_w;
                    end else begin
                        pf2_valid_q <= 1'b1;
                        pf2_data_q  <= fifo_rd_data_w;
                    end
                end
                2'b01: begin
                    if (pf2_valid_q) begin
                        pf_valid_q  <= 1'b1;
                        pf_data_q   <= pf2_data_q;
                        pf2_valid_q <= 1'b0;
                    end else begin
                        pf_valid_q <= 1'b0;
                    end
                end
                2'b11: begin
                    if (pf2_valid_q) begin
                        pf_valid_q  <= 1'b1;
                        pf_data_q   <= pf2_data_q;
                        pf2_valid_q <= 1'b1;
                        pf2_data_q  <= fifo_rd_data_w;
                    end else begin
                        pf_valid_q <= 1'b1;
                        pf_data_q  <= fifo_rd_data_w;
                    end
                end
                default: ;
            endcase

            case ({lc_fifo_rd_valid_w, lc_pf_pop_w})
                2'b10: begin
                    if (!lc_pf_valid_q) begin
                        lc_pf_valid_q <= 1'b1;
                        lc_pf_data_q  <= lc_fifo_rd_data_w;
                    end else begin
                        lc_pf2_valid_q <= 1'b1;
                        lc_pf2_data_q  <= lc_fifo_rd_data_w;
                    end
                end
                2'b01: begin
                    if (lc_pf2_valid_q) begin
                        lc_pf_valid_q  <= 1'b1;
                        lc_pf_data_q   <= lc_pf2_data_q;
                        lc_pf2_valid_q <= 1'b0;
                    end else begin
                        lc_pf_valid_q <= 1'b0;
                    end
                end
                2'b11: begin
                    if (lc_pf2_valid_q) begin
                        lc_pf_valid_q  <= 1'b1;
                        lc_pf_data_q   <= lc_pf2_data_q;
                        lc_pf2_valid_q <= 1'b1;
                        lc_pf2_data_q  <= lc_fifo_rd_data_w;
                    end else begin
                        lc_pf_valid_q <= 1'b1;
                        lc_pf_data_q  <= lc_fifo_rd_data_w;
                    end
                end
                default: ;
            endcase

            // Release SKP hold once SKP is no longer pending.
            if (!skp_pending) begin
                skp_hold_q <= 1'b0;
            end

            if (out_fire_lc_w) begin
                in_unit_q <= 1'b0;
                if (skp_pending) begin
                    skp_hold_q <= 1'b1;
                end
            end else if (out_fire_w) begin
                if (pf_data_q[128]) begin
                    in_unit_q      <= 1'b0;
                    units_rd_bin_q <= units_rd_bin_q + 9'd1;
                    if (skp_pending) begin
                        skp_hold_q <= 1'b1;
                    end
                end else begin
                    in_unit_q <= 1'b1;
                end
            end
        end
    end

    wire [127:0] lc_blk_w = {
        {8{GEN2_SYM_IDLE}},
        lc_pf_data_q,
        GEN2_SYM_EPF,
        {3{GEN2_SYM_SLC}}
    };
    assign m_valid = can_emit_lc_w || can_emit_w;
    assign m_data  = can_emit_lc_w ? lc_blk_w : pf_data_q[127:0];
    assign m_last  = can_emit_lc_w ? 1'b1     : pf_data_q[128];

endmodule


module usb3_gen2_link_rx #(
    parameter bit WIDE_BULK = 1'b0
) (
    input  wire         rx_clk,
    input  wire         rx_rst,
    input  wire         sys_clk,
    input  wire         sys_rst,

    // Descrambled 128-bit Data Blocks from usb3_gen2_rx (rx_clk).
    input  wire         s_valid,
    input  wire [127:0] s_data,
    input  wire         data_stream,

    // Gating from LTSSM (sys_clk).
    input  wire         rx_ready,

    // Main Link Layer RX interface (sys_clk, Symbol 0 in [7:0]).
    output wire         m_valid,
    output wire [31:0]  m_data,
    output wire [3:0]   m_ctrl,

    // Fast Link Command bypass (LGOOD / LCRD / LBAD) to Link Layer (sys_clk).
    output wire         lc_valid,
    input  wire         lc_ready,
    output wire [31:0]  lc_data,

    // Diagnostic counters (rx_clk).
    output wire [15:0]  framing_err_count,
    output wire [15:0]  framing_corr_count,

    // Only complete EP2 OUT payload pairs may use the high word.
    output wire         m_hi_valid,
    output wire [31:0]  m_hi_data
);
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    // Check if a 16-bit LC copy is a fast-path LGOOD/LCRD/LBAD command.
    function automatic logic is_fast_lc16(input logic [15:0] c);
        logic [10:0] info;
        begin
            info = c[10:0];
            is_fast_lc16 = ((info & 11'h7F0) == LCMD_LGOOD) ||
                           ((info & 11'h7F8) == LCMD_LCRD)  ||
                           (info == LCMD_LBAD);
        end
    endfunction

    function automatic logic check_lc_crc5(input logic [15:0] c);
        check_lc_crc5 = (crc5_11(c[10:0]) == c[15:11]);
    endfunction

    // 10 Gb/s at 125 MHz: 20 blocks per 33 clocks. Buffer complete blocks
    // in a shallow synchronous FIFO. Only its two prefetched head blocks feed
    // the byte aligner; FIFO depth does not increase the width of that mux.
    localparam int MAIN_W = 2 + 1 + 2 + 4*36; // epoch, pair, last word index, words 3..0
    localparam logic [2:0] RX_IDLE      = 3'd0;
    localparam logic [2:0] RX_HP_BODY   = 3'd1;
    localparam logic [2:0] RX_DPH_REP   = 3'd2;
    localparam logic [2:0] RX_DPP_START = 3'd3;
    localparam logic [2:0] RX_DPP_BODY  = 3'd4;

    // Small DPPs take several parsing cycles even if their payload is empty.
    // Absorb bursts of short packets released from a previously stalled link.
    // The head/next window is unchanged: an empty FIFO adds no extra stages.
    localparam int BLOCK_AW = WIDE_BULK ? 7 : 4;
    logic [127:0] block_mem [0:(1<<BLOCK_AW)-1];
    logic [BLOCK_AW-1:0] blk_wr_q, blk_rd_q;
    logic [BLOCK_AW:0] blk_count_q;
    logic [127:0] head_q, next_q;
    logic [15:0] head_idle_q, next_idle_q;
    logic head_v_q, next_v_q;
    logic [3:0] offset_q;
    logic [4:0] consume_bytes_w;
    wire [4:0] advance_w = {1'b0, offset_q} + consume_bytes_w;
    wire pop_head_w = advance_w[4];
    wire refill_w = (blk_count_q != 0) && (!next_v_q || pop_head_w);
    wire push_w = s_valid && (!blk_count_q[BLOCK_AW] || refill_w);
    wire [127:0] refill_data_w = block_mem[blk_rd_q];
    wire [15:0] refill_idle_w;
    for (genvar i = 0; i < 16; i++) begin : g_idle
        assign refill_idle_w[i] = (refill_data_w[8*i +: 8] == GEN2_SYM_IDLE);
    end

    // An unaligned 16-byte window spans at most two blocks. Never consume
    // the invalid part of a partially populated window (including at EOF).
    wire [4:0] avail_w = next_v_q ? 5'd16 :
                         head_v_q ? (5'd16 - {1'b0, offset_q}) : 5'd0;
    wire [127:0] window_w = {next_q, head_q} >> {offset_q, 3'b000};
    wire [31:0] w0_w = window_w[31:0];
    wire [31:0] w1_w = window_w[63:32];
    wire [15:0] idle_mask_w = {next_idle_q, head_idle_q} >> offset_q;
    logic [4:0] idle_skip_w;
    always_comb begin
        idle_skip_w = avail_w;
        for (int j = 15; j >= 0; j--) begin
            if ((j < avail_w) && !idle_mask_w[j]) idle_skip_w = 5'(j);
        end
    end

    always_ff @(posedge rx_clk) begin
        if (rx_rst || !data_stream) begin
            blk_wr_q    <= '0;
            blk_rd_q    <= '0;
            blk_count_q <= '0;
            offset_q    <= '0;
            head_v_q    <= 1'b0;
            next_v_q    <= 1'b0;
        end else begin
            if (push_w) begin
                block_mem[blk_wr_q] <= s_data;
                blk_wr_q <= blk_wr_q + 1'b1;
            end
            if (refill_w) blk_rd_q <= blk_rd_q + 1'b1;
            case ({push_w, refill_w})
                2'b10: blk_count_q <= blk_count_q + 1'b1;
                2'b01: blk_count_q <= blk_count_q - 1'b1;
                default: ;
            endcase
            offset_q <= advance_w[3:0];
            if (pop_head_w && next_v_q) begin
                head_q      <= next_q;
                head_idle_q <= next_idle_q;
                next_v_q    <= refill_w;
            end else if (!head_v_q || pop_head_w) begin
                head_v_q    <= refill_w;
                head_q      <= refill_data_w;
                head_idle_q <= refill_idle_w;
            end else if (refill_w) begin
                next_v_q <= 1'b1;
            end
            if (refill_w) begin
                next_q      <= refill_data_w;
                next_idle_q <= refill_idle_w;
            end
        end
    end

    // Match at least three of {symbol, symbol, symbol, EPF}.
    function automatic logic framing_match(input logic [31:0] word_in, input logic [7:0] sym);
        logic a, b, c, d;
        begin
            a = word_in[7:0]   == sym;
            b = word_in[15:8]  == sym;
            c = word_in[23:16] == sym;
            d = word_in[31:24] == GEN2_SYM_EPF;
            framing_match = (a && b && (c || d)) || (c && d && (a || b));
        end
    endfunction
    wire shp_w  = framing_match(w0_w, GEN2_SYM_SHP);
    wire dphp_w = framing_match(w0_w, GEN2_SYM_DPHP);
    wire slc_w  = framing_match(w0_w, GEN2_SYM_SLC);
    wire sdp_w  = framing_match(w0_w, GEN2_SYM_SDP);
    wire edb_w  = framing_match(w0_w, GEN2_SYM_EDB);
    wire corrected_w = w0_w != {GEN2_SYM_EPF, {3{w0_w[7:0]}}};

    logic [2:0] rx_st_q, rx_st_next_w;
    logic is_dph_q;
    logic [10:0] dph_hlen_q;
    logic dpp_wide_q;
    logic [31:0] dph_rep_q;
    logic [11:0] dpp_rem_q; // includes CRC32 and 4-byte trailer
    logic [15:0] err_cnt_q, corr_cnt_q;
    logic rx_ds_d_q;
    logic [1:0] rx_epoch_bin_q, rx_epoch_gray_q;
    logic main_wr_en_q, lc_wr_en_q;
    logic [MAIN_W-1:0] main_wr_data_q;
    logic [33:0] lc_wr_data_q;
    wire main_wr_full_w, lc_wr_full_w;
    // Hold a pending write if full rises after it was staged. The parser
    // may replace the staged entry only when the FIFO actually accepts it.
    wire main_free_w = !main_wr_en_q || !main_wr_full_w;
    wire lc_free_w   = !lc_wr_en_q   || !lc_wr_full_w;

    // Classify on a registered LC, independently of the window shifter.
    logic lc_buf_v_q;
    logic [31:0] lc_buf_q;
    wire [15:0] lc_c0_w = lc_buf_q[15:0];
    wire [15:0] lc_c1_w = lc_buf_q[31:16];
    wire lc_is_fast_w =
        (is_fast_lc16(lc_c0_w) && ((lc_c0_w == lc_c1_w) || check_lc_crc5(lc_c0_w))) ||
        (is_fast_lc16(lc_c1_w) && check_lc_crc5(lc_c1_w));
    wire lc_fast_fire_w = lc_buf_v_q && lc_is_fast_w && lc_free_w;
    wire lc_slow_pend_w = lc_buf_v_q && !lc_is_fast_w;
    wire lc_slow_fire_w = lc_slow_pend_w && main_free_w;
    wire lc_buf_free_w  = !lc_buf_v_q || lc_fast_fire_w || lc_slow_fire_w;

    // Translate END/EDB and EPF at byte granularity. A non-word-aligned
    // trailer can straddle two outputs; unused high lanes must be zero.
    logic [35:0] tail_word_w;
    always_comb begin
        tail_word_w = '0;
        for (int j = 0; j < 4; j++) begin
            if (dpp_rem_q > j + 4) begin
                tail_word_w[8*j +: 8] = w0_w[8*j +: 8];
            end else if (dpp_rem_q > j) begin
                tail_word_w[32+j] = 1'b1;
                tail_word_w[8*j +: 8] = (dpp_rem_q == j+1) ? SYM_EPF :
                    ((w0_w[8*j +: 8] == GEN2_SYM_EDB) ? SYM_EDB : SYM_END);
            end
        end
    end

    wire [143:0] data_words_w = {4'h0, window_w[127:96], 4'h0, window_w[95:64],
                                  4'h0, w1_w, 4'h0, w0_w};
    logic main_emit_w, main_pair_w, lc_load_w, inc_err_w, inc_corr_w;
    logic [145:0] main_entry_w;
    always_comb begin
        consume_bytes_w = '0;
        rx_st_next_w = rx_st_q;
        main_emit_w = 1'b0;
        main_pair_w = 1'b0;
        main_entry_w = '0;
        lc_load_w = 1'b0;
        inc_err_w = 1'b0;
        inc_corr_w = 1'b0;
        if (lc_slow_pend_w) begin
            // Preserve ordering even if the main FIFO is temporarily full.
            main_emit_w = lc_slow_fire_w;
            main_entry_w = {2'd1, 72'd0, 4'h0, lc_buf_q, 4'hF, FRAMING_SLC};
        end else case (rx_st_q)
            RX_IDLE: begin
                if (idle_skip_w != 0) begin
                    consume_bytes_w = idle_skip_w;
                end else if (avail_w >= 4) begin
                    if (shp_w || dphp_w || edb_w) begin
                        if (main_free_w) begin
                            consume_bytes_w = 5'd4;
                            main_emit_w = 1'b1;
                            main_entry_w = {2'd0, 108'd0, 4'hF, edb_w ? FRAMING_EDB : FRAMING_SHP};
                            rx_st_next_w = edb_w ? RX_IDLE : RX_HP_BODY;
                            inc_corr_w = corrected_w;
                        end
                    end else if (slc_w) begin
                        if (avail_w >= 8 && lc_buf_free_w) begin
                            consume_bytes_w = 5'd8;
                            lc_load_w = 1'b1;
                            inc_corr_w = corrected_w;
                        end
                    end else begin
                        consume_bytes_w = 5'd1;
                        inc_err_w = 1'b1;
                    end
                end
            end
            RX_HP_BODY: begin
                if (avail_w == 16 && main_free_w) begin
                    consume_bytes_w = 5'd16;
                    main_emit_w = 1'b1;
                    main_entry_w = {2'd3, data_words_w};
                    rx_st_next_w = (is_dph_q && w0_w[4:0] == TYPE_DP) ? RX_DPH_REP : RX_IDLE;
                end
            end
            RX_DPH_REP: begin
                if (avail_w >= 4) begin
                    consume_bytes_w = 5'd4;
                    rx_st_next_w = RX_DPP_START;
                end
            end
            RX_DPP_START: begin
                if (avail_w >= 4 && main_free_w) begin
                    if (sdp_w || edb_w) begin
                        consume_bytes_w = 5'd4;
                        main_emit_w = 1'b1;
                        main_entry_w = {2'd0, 108'd0, 4'hF, edb_w ? FRAMING_EDB : FRAMING_SDP};
                        rx_st_next_w = edb_w ? RX_IDLE : RX_DPP_BODY;
                        inc_corr_w = corrected_w;
                    end else begin
                        rx_st_next_w = RX_IDLE;
                        inc_err_w = 1'b1;
                    end
                end
            end
            RX_DPP_BODY: begin
                if (main_free_w) begin
                    // Paired entries must leave both CRC32 and END untouched.
                    // Narrow entries may still include CRC32 as before.
                    if (dpp_rem_q >= (dpp_wide_q ? 12'd24 : 12'd20)) begin
                        if (avail_w == 16) begin
                            consume_bytes_w = 5'd16;
                            main_emit_w = 1'b1;
                            main_pair_w = dpp_wide_q;
                            main_entry_w = {2'd3, data_words_w};
                        end
                    end else if (dpp_rem_q >= (dpp_wide_q ? 12'd16 : 12'd12)) begin
                        if (avail_w >= 8) begin
                            consume_bytes_w = 5'd8;
                            main_emit_w = 1'b1;
                            main_pair_w = dpp_wide_q;
                            main_entry_w = {2'd1, 72'd0, data_words_w[71:0]};
                        end
                    end else if (avail_w >= ((dpp_rem_q >= 4) ? 5'd4 : dpp_rem_q[4:0])) begin
                        consume_bytes_w = (dpp_rem_q >= 4) ? 5'd4 : dpp_rem_q[4:0];
                        main_emit_w = 1'b1;
                        main_entry_w = {2'd0, 108'd0, tail_word_w};
                        if (dpp_rem_q <= 4) rx_st_next_w = RX_IDLE;
                    end
                end
            end
            default: rx_st_next_w = RX_IDLE;
        endcase
    end

    always_ff @(posedge rx_clk) begin
        if (rx_rst) begin
            rx_ds_d_q       <= 1'b0;
            rx_epoch_bin_q  <= '0;
            rx_epoch_gray_q <= '0;
            err_cnt_q       <= '0;
            corr_cnt_q      <= '0;
        end else begin
            rx_ds_d_q <= data_stream;
            if (!data_stream && rx_ds_d_q) begin
                logic [1:0] nxt_ep;
                nxt_ep = rx_epoch_bin_q + 2'd1;
                rx_epoch_bin_q  <= nxt_ep;
                rx_epoch_gray_q <= {nxt_ep[1], nxt_ep[1] ^ nxt_ep[0]};
            end
            // No ready on the wire: report an overrun rather than dropping
            // a block silently if downstream backpressure exhausts buffering.
            if (data_stream && (inc_err_w || (s_valid && !push_w))) err_cnt_q <= err_cnt_q + 1'b1;
            if (data_stream && inc_corr_w) corr_cnt_q <= corr_cnt_q + 1'b1;
        end
        if (rx_rst || !data_stream) begin
            rx_st_q      <= RX_IDLE;
            lc_buf_v_q   <= 1'b0;
            main_wr_en_q <= 1'b0;
            lc_wr_en_q   <= 1'b0;
            dpp_wide_q   <= 1'b0;
            dpp_rem_q    <= '0;
        end else begin
            rx_st_q <= rx_st_next_w;
            if (main_free_w) begin
                main_wr_en_q <= main_emit_w;
                main_wr_data_q <= {rx_epoch_bin_q, main_pair_w, main_entry_w};
            end
            if (lc_free_w) begin
                lc_wr_en_q <= lc_fast_fire_w;
                lc_wr_data_q <= {rx_epoch_bin_q, lc_buf_q};
            end
            if (lc_buf_free_w) begin
                lc_buf_v_q <= lc_load_w;
                if (lc_load_w) lc_buf_q <= w1_w;
            end
            case (rx_st_q)
                RX_IDLE: if (rx_st_next_w == RX_HP_BODY) is_dph_q <= dphp_w;
                RX_HP_BODY: if (main_emit_w) begin
                    dph_hlen_q <= w1_w[26:16];
                    dpp_wide_q <= WIDE_BULK && (w1_w[11:8] == 4'd2) && !w1_w[7];
                end
                RX_DPH_REP: if (consume_bytes_w != 0) dph_rep_q <= w0_w;
                RX_DPP_START: begin
                    if (rx_st_next_w == RX_DPP_BODY) begin
                        logic [10:0] len_eff;
                        len_eff = (dph_rep_q[15:0] == dph_rep_q[31:16]) ? dph_rep_q[10:0] : dph_hlen_q;
                        dpp_rem_q <= {1'b0, len_eff} + 12'd8;
                    end
                end
                RX_DPP_BODY: dpp_rem_q <= dpp_rem_q - {7'd0, consume_bytes_w};
                default: ;
            endcase
        end
    end

    // Synchronize data_stream & Gray stream epoch to sys_clk.
    (* ASYNC_REG = "TRUE" *) logic       ds_s1_q, ds_s2_q;
    (* ASYNC_REG = "TRUE" *) logic [1:0] ep_s1_q, ep_s2_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ds_s1_q <= 1'b0; ds_s2_q <= 1'b0;
            ep_s1_q <= 2'd0; ep_s2_q <= 2'd0;
        end else begin
            ds_s1_q <= data_stream;     ds_s2_q <= ds_s1_q;
            ep_s1_q <= rx_epoch_gray_q; ep_s2_q <= ep_s1_q;
        end
    end
    wire [1:0] cur_epoch_w = {ep_s2_q[1], ep_s2_q[1] ^ ep_s2_q[0]};

    // -------------------------------------------------------------------------
    // Main RX FIFO: 1024 entries of up to four 36-bit words (16 KiB payload).
    // -------------------------------------------------------------------------
    wire        main_rd_en_w;
    wire [MAIN_W-1:0] main_rd_data_w;
    wire        main_rd_valid_w;
    wire        main_rd_empty_w;

    usb3_async_fifo #(
        .DATA_WIDTH (MAIN_W),
        .ADDR_WIDTH (10)
    ) u_rx_main_fifo (
        .wr_clk   (rx_clk),
        .wr_rst   (rx_rst),
        .wr_en    (main_wr_en_q),
        .wr_data  (main_wr_data_q),
        .wr_full  (main_wr_full_w),
        .rd_clk   (sys_clk),
        .rd_rst   (sys_rst),
        .rd_en    (main_rd_en_w),
        .rd_data  (main_rd_data_w),
        .rd_valid (main_rd_valid_w),
        .rd_empty (main_rd_empty_w)
    );

    // -------------------------------------------------------------------------
    // Fast Link Command Bypass Async FIFO: 32 x 34-bit (LUTRAM), rx_clk -> sys_clk
    // -------------------------------------------------------------------------
    wire        lc_fifo_rd_en_w;
    wire [33:0] lc_fifo_rd_data_w;
    wire        lc_fifo_rd_valid_w;
    wire        lc_fifo_rd_empty_w;

    usb3_async_fifo #(
        .DATA_WIDTH (34),
        .ADDR_WIDTH (5)
    ) u_rx_lc_fifo (
        .wr_clk   (rx_clk),
        .wr_rst   (rx_rst),
        .wr_en    (lc_wr_en_q),
        .wr_data  (lc_wr_data_q),
        .wr_full  (lc_wr_full_w),
        .rd_clk   (sys_clk),
        .rd_rst   (sys_rst),
        .rd_en    (lc_fifo_rd_en_w),
        .rd_data  (lc_fifo_rd_data_w),
        .rd_valid (lc_fifo_rd_valid_w),
        .rd_empty (lc_fifo_rd_empty_w)
    );

    // -------------------------------------------------------------------------
    // Clean 2-entry FWFT prefetch queues in sys_clk for both u_rx_main_fifo and
    // u_rx_lc_fifo (matches proven usb3_gen2_link_tx prefetch pattern!).
    // - Any entry whose 2-bit epoch != cur_epoch_w (or while !ds_s2_q) is
    //   instantly popped & discarded so stale pre-Recovery data NEVER leaks.
    // - Fresh entries arriving while rx_ready==0 / lc_ready==0 (e.g. during
    //   ST_REC_IDLE before u0 rises) are preserved losslessly in pf0/pf1!
    // -------------------------------------------------------------------------
    logic [1:0]  main_idx_q;
    logic        mpf0_v_q, mpf1_v_q;
    logic [MAIN_W-1:0] mpf0_d_q, mpf1_d_q;

    // Keep the entry (including epoch) in pf0 until its last word has
    // transferred. A Recovery discards even a partially unpacked entry.
    wire mpf0_stale_w = mpf0_v_q && (!ds_s2_q || (mpf0_d_q[MAIN_W-1 -: 2] != cur_epoch_w));
    wire mpf0_fresh_w = mpf0_v_q && !mpf0_stale_w;
    // A paired entry starts at index 0 or 2 and always ends on an odd word.
    wire mpf0_pair_w = WIDE_BULK && mpf0_d_q[146];
    wire [1:0] beat_last_idx_w = main_idx_q | {1'b0, mpf0_pair_w};
    wire m_take_pf0_w = m_valid && (beat_last_idx_w == mpf0_d_q[145:144]);
    wire mpf_pop_w    = mpf0_stale_w || m_take_pf0_w;
    wire [2:0] mpf_occ_w = {2'd0, mpf0_v_q} + {2'd0, mpf1_v_q} +
                           {2'd0, main_rd_valid_w} - {2'd0, mpf_pop_w};
    assign main_rd_en_w = !main_rd_empty_w && (mpf_occ_w < 3'd2);

    logic        lpf0_v_q, lpf1_v_q;
    logic [33:0] lpf0_d_q, lpf1_d_q;

    wire lpf0_stale_w = lpf0_v_q && (!ds_s2_q || (lpf0_d_q[33:32] != cur_epoch_w));
    wire lpf0_fresh_w = lpf0_v_q && !lpf0_stale_w;
    wire lpf_pop_w    = lpf0_stale_w || (lc_valid && lc_ready);
    wire [2:0] lpf_occ_w = {2'd0, lpf0_v_q} + {2'd0, lpf1_v_q} +
                           {2'd0, lc_fifo_rd_valid_w} - {2'd0, lpf_pop_w};
    assign lc_fifo_rd_en_w = !lc_fifo_rd_empty_w && (lpf_occ_w < 3'd2);

    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            main_idx_q      <= '0;
            mpf0_v_q        <= 1'b0;
            mpf1_v_q        <= 1'b0;
            mpf0_d_q        <= '0;
            mpf1_d_q        <= '0;
            lpf0_v_q        <= 1'b0;
            lpf1_v_q        <= 1'b0;
            lpf0_d_q        <= 34'd0;
            lpf1_d_q        <= 34'd0;
        end else begin
            // Main 2-entry prefetch queue.
            case ({main_rd_valid_w, mpf_pop_w})
                2'b10: begin
                    if (!mpf0_v_q) begin
                        mpf0_v_q <= 1'b1;
                        mpf0_d_q <= main_rd_data_w;
                    end else begin
                        mpf1_v_q <= 1'b1;
                        mpf1_d_q <= main_rd_data_w;
                    end
                end
                2'b01: begin
                    if (mpf1_v_q) begin
                        mpf0_v_q <= 1'b1;
                        mpf0_d_q <= mpf1_d_q;
                        mpf1_v_q <= 1'b0;
                    end else begin
                        mpf0_v_q <= 1'b0;
                    end
                end
                2'b11: begin
                    if (mpf1_v_q) begin
                        mpf0_v_q <= 1'b1;
                        mpf0_d_q <= mpf1_d_q;
                        mpf1_v_q <= 1'b1;
                        mpf1_d_q <= main_rd_data_w;
                    end else begin
                        mpf0_v_q <= 1'b1;
                        mpf0_d_q <= main_rd_data_w;
                    end
                end
                default: ;
            endcase

            if (mpf_pop_w) main_idx_q <= 2'd0;
            else if (m_valid) main_idx_q <= beat_last_idx_w + 1'b1;

            // Fast LC 2-entry prefetch queue.
            case ({lc_fifo_rd_valid_w, lpf_pop_w})
                2'b10: begin
                    if (!lpf0_v_q) begin
                        lpf0_v_q <= 1'b1;
                        lpf0_d_q <= lc_fifo_rd_data_w;
                    end else begin
                        lpf1_v_q <= 1'b1;
                        lpf1_d_q <= lc_fifo_rd_data_w;
                    end
                end
                2'b01: begin
                    if (lpf1_v_q) begin
                        lpf0_v_q <= 1'b1;
                        lpf0_d_q <= lpf1_d_q;
                        lpf1_v_q <= 1'b0;
                    end else begin
                        lpf0_v_q <= 1'b0;
                    end
                end
                2'b11: begin
                    if (lpf1_v_q) begin
                        lpf0_v_q <= 1'b1;
                        lpf0_d_q <= lpf1_d_q;
                        lpf1_v_q <= 1'b1;
                        lpf1_d_q <= lc_fifo_rd_data_w;
                    end else begin
                        lpf0_v_q <= 1'b1;
                        lpf0_d_q <= lc_fifo_rd_data_w;
                    end
                end
                default: ;
            endcase
        end
    end

    assign m_valid            = rx_ready && mpf0_fresh_w;
    assign {m_ctrl, m_data}   = mpf0_d_q[36*main_idx_q +: 36];
    assign m_hi_valid         = m_valid && mpf0_pair_w;
    assign m_hi_data          = WIDE_BULK ? (main_idx_q[1] ? mpf0_d_q[139:108] : mpf0_d_q[67:36]) : 32'd0;
    assign lc_valid           = rx_ready && lpf0_fresh_w;
    assign lc_data            = lpf0_d_q[31:0];
    assign framing_err_count  = err_cnt_q;
    assign framing_corr_count = corr_cnt_q;

endmodule

`default_nettype wire

// ===== rtl/gen2/usb3_gen2_pipe.sv =====
//==============================================================================
// Module Name  : usb3_gen2_pipe
// Description  : USB 3.2 Gen 2x1 (10 Gbps, 128b/132b) PIPE top module.
//                Integrates:
//                - usb3_gen2_link_tx  : 32-bit K-code packets -> 128b blocks
//                - usb3_gen2_tx       : SYNC/SKP/SDS/TS/Data + DC Balance + 80b Gearbox
//                - usb3_gen2_rx       : 80b Block Aligner + Descrambler + TS detect
//                - usb3_gen2_link_rx  : 128b blocks -> 32-bit K-code + fast source_lc
//                - Grouped sys -> tx LTSSM command CDC (2-cycle stability check)
//                - Pulse CDCs for ts_tx_done (tx->sys) and rx_ts1/rx_ts2 (rx->sys)
//                - Gen 2 Logical Idle handshake (1x 16B 0x5A block received, then
//                  1x 16B 0x5A block transmitted)
// Clock Domain : sys_clk, tx_clk, recovered rx_clk (nominally 125 MHz, asynchronous).
// Reset Type   : sys_rst / tx_rst / rx_rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_pipe #(
    parameter int DW        = 80,
    parameter int TSEQ_SETS = 524288,
    parameter int TS_SETS   = 16,
    parameter bit WIDE_BULK = 1'b0,
    parameter bit EARLY_BULK_IN = 1'b0
) (
    input  wire        sys_clk,
    input  wire        sys_rst,
    input  wire        tx_clk,
    input  wire        tx_rst,
    input  wire        rx_clk,
    input  wire        rx_rst,

    // Active enable (1 when Gen 2x1 10 Gbps mode is active).
    input  wire        gen2_active,

    // LTSSM control (sys_clk).
    input  wire        ts_tx_tseq,
    input  wire        ts_tx_ts1,
    input  wire        ts_tx_ts2,
    input  wire        ts_tx_ts2_reset,
    input  wire        ts_tx_ts2_loopback,
    input  wire        idle_handshake,
    input  wire        tx_ready,
    input  wire        rx_ready,

    // LTSSM status (sys_clk).
    output wire        ts_tx_done,
    output wire        ts_rx_ts1,
    output wire        ts_rx_ts2,
    output wire [7:0]  ts_rx_ts2_link_cfg,
    output wire        idle_handshake_done,
    output wire        rx_aligned_sys,
    output wire        rx_locked_sys,
    output wire        rx_errors_sys,

    // Link Layer TX (sys_clk, Symbol 0 in [7:0]).
    input  wire        link_tx_valid,
    output wire        link_tx_ready,
    input  wire [31:0] link_tx_data,
    input  wire [3:0]  link_tx_ctrl,
    // Fast Link Command TX bypass (sys_clk, optional; default 0 if unused).
    input  wire        link_tx_lc_valid = 1'b0,
    output wire        link_tx_lc_ready,
    input  wire [31:0] link_tx_lc_data  = 32'd0,

    // Link Layer RX (sys_clk, Symbol 0 in [7:0]).
    output wire        link_rx_valid,
    output wire [31:0] link_rx_data,
    output wire [3:0]  link_rx_ctrl,

    // Fast Link Command bypass RX (sys_clk, Symbol 0 in [7:0]).
    output wire        link_lc_valid,
    input  wire        link_lc_ready,
    output wire [31:0] link_lc_data,

    // DW-bit raw transceiver interface (tx_clk / rx_clk: 80-bit @ 125 MHz or 40-bit @ 250 MHz).
    output wire          raw_tx_valid,
    output wire [DW-1:0] raw_tx_data,
    input  wire          raw_rx_valid,
    input  wire [DW-1:0] raw_rx_data,

    // Diagnostics (rx_clk / sys_clk).
    output wire [15:0] dbg_rx_blk_cnt,
    output wire [15:0] dbg_rx_hdr_err_cnt,
    output wire [15:0] dbg_rx_frm_err_cnt,

    // Optional second payload word, transferred with the low word (sys_clk).
    input  wire        link_tx_hi_valid = 1'b0,
    input  wire [31:0] link_tx_hi_data  = 32'd0,
    output wire        link_rx_hi_valid,
    output wire [31:0] link_rx_hi_data,
    output wire        rx_stream_active_sys,
    input  wire        link_tx_quad_valid = 1'b0,
    input  wire [63:0] link_tx_quad_data = 64'd0
);
    import usb3_pkg::*;

    // -------------------------------------------------------------------------
    // Grouped LTSSM -> tx_clk command CDC (prevents single-bit skew glitches).
    // cmd = {gen2_active, ts2_lb, ts2_rst, idle_hs|tx_ready, ts2, ts1, tseq, any_en}
    // -------------------------------------------------------------------------
    wire tx_ts_any_w = ts_tx_tseq | ts_tx_ts1 | ts_tx_ts2;
    wire [7:0] cmd_sys_w = {
        gen2_active,
        ts_tx_ts2_loopback,
        ts_tx_ts2_reset,
        idle_handshake | tx_ready,
        ts_tx_ts2,
        ts_tx_ts1,
        ts_tx_tseq,
        gen2_active & (tx_ts_any_w | idle_handshake | tx_ready)
    };

    logic [7:0] cmd_sys_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) cmd_sys_q <= 8'd0;
        else         cmd_sys_q <= cmd_sys_w;
    end

    (* ASYNC_REG = "TRUE" *) logic [7:0] cmd_s1_q, cmd_s2_q;
    logic [7:0] cmd_d_q, cmd_cur_q, cmd_cur_d_q;

    always_ff @(posedge tx_clk) begin
        if (tx_rst) begin
            cmd_s1_q    <= 8'd0;
            cmd_s2_q    <= 8'd0;
            cmd_d_q     <= 8'd0;
            cmd_cur_q   <= 8'd0;
            cmd_cur_d_q <= 8'd0;
        end else begin
            cmd_s1_q <= cmd_sys_q;
            cmd_s2_q <= cmd_s1_q;
            cmd_d_q  <= cmd_s2_q;
            if (cmd_s2_q == cmd_d_q) begin
                cmd_cur_q <= cmd_s2_q;
            end
            cmd_cur_d_q <= cmd_cur_q;
        end
    end

    wire       tx_en_w       = cmd_cur_q[0];
    wire       tx_tseq_w     = cmd_cur_q[1];
    wire       tx_ts1_w      = cmd_cur_q[2];
    wire       tx_ts2_w      = cmd_cur_q[3];
    wire       tx_data_w     = cmd_cur_q[4];
    wire [7:0] tx_link_cfg_w = {5'b00000, cmd_cur_q[6], 1'b0, cmd_cur_q[5]};

    // -------------------------------------------------------------------------
    // TX Link Framer -> Gen 2 TX Datapath.
    // -------------------------------------------------------------------------
    wire         tx_blk_valid_w, tx_blk_ready_w, tx_blk_last_w;
    wire [127:0] tx_blk_data_w;
    wire         tx_os_pulse_w, tx_idle_pulse_w, skp_pending_w;

    // Local reset pipelines. Hold both sides of the TX FIFOs in reset while
    // operating in Gen 1; the GTX user clocks can stop during a rate change.
    (* max_fanout = 64 *) logic tx_rst_loc_q;
    (* max_fanout = 64 *) logic rx_rst_loc_q;
    (* ASYNC_REG = "TRUE" *) logic g2_rx_en_s1_q, g2_rx_en_s2_q;

    always_ff @(posedge tx_clk) begin
        tx_rst_loc_q <= tx_rst || !cmd_cur_q[7];
    end
    always_ff @(posedge rx_clk) begin
        if (rx_rst) begin
            g2_rx_en_s1_q <= 1'b0;
            g2_rx_en_s2_q <= 1'b0;
            rx_rst_loc_q  <= 1'b1;
        end else begin
            g2_rx_en_s1_q <= gen2_active;
            g2_rx_en_s2_q <= g2_rx_en_s1_q;
            rx_rst_loc_q  <= ~g2_rx_en_s2_q;
        end
    end

    usb3_gen2_link_tx #(
        .WIDE_BULK (WIDE_BULK),
        .EARLY_BULK_IN (EARLY_BULK_IN && DW == 80)
    ) u_link_tx (
        .sys_clk     (sys_clk),
        .sys_rst     (sys_rst || !gen2_active),
        .tx_clk      (tx_clk),
        .tx_rst      (tx_rst_loc_q),
        .s_valid     (link_tx_valid & tx_ready & gen2_active),
        .s_ready     (link_tx_ready),
        .s_data      (link_tx_data),
        .s_ctrl      (link_tx_ctrl),
        .s_hi_valid  (link_tx_hi_valid),
        .s_hi_data   (link_tx_hi_data),
        .s_quad_valid(link_tx_quad_valid),
        .s_quad_data (link_tx_quad_data),
        .flush       (~(tx_ready & gen2_active)),
        .s_lc_valid  (link_tx_lc_valid & tx_ready & gen2_active),
        .s_lc_ready  (link_tx_lc_ready),
        .s_lc_data   (link_tx_lc_data),
        .skp_pending (skp_pending_w),
        .m_valid     (tx_blk_valid_w),
        .m_ready     (tx_blk_ready_w),
        .m_data      (tx_blk_data_w),
        .m_last      (tx_blk_last_w)
    );

    usb3_gen2_tx #(
        .DW (DW)
    ) u_gen2_tx (
        .clk             (tx_clk),
        .rst             (tx_rst_loc_q),
        .enable          (tx_en_w),
        .tx_tseq         (tx_tseq_w),
        .tx_ts1          (tx_ts1_w),
        .tx_ts2          (tx_ts2_w),
        .tx_data         (tx_data_w),
        .link_config     (tx_link_cfg_w),
        .s_valid         (tx_blk_valid_w),
        .s_ready         (tx_blk_ready_w),
        .s_data          (tx_blk_data_w),
        .s_last          (tx_blk_last_w),
        .tx_os_pulse     (tx_os_pulse_w),
        .tx_idle_pulse   (tx_idle_pulse_w),
        .skp_pending_out (skp_pending_w),
        .m_valid         (raw_tx_valid),
        .m_data          (raw_tx_data)
    );

    // Count transmitted Ordered Sets in tx_clk and toggle-sync ts_tx_done to sys_clk.
    logic [19:0] ts_cnt_q;
    logic        ts_done_tog_q;
    wire  [19:0] ts_limit_w = tx_tseq_w ? 20'(TSEQ_SETS - 1) : 20'(TS_SETS - 1);

    always_ff @(posedge tx_clk) begin
        if (tx_rst) begin
            ts_cnt_q      <= 20'd0;
            ts_done_tog_q <= 1'b0;
        end else if (cmd_cur_q[4:0] != cmd_cur_d_q[4:0]) begin
            ts_cnt_q <= 20'd0;
        end else if (tx_os_pulse_w) begin
            if (ts_cnt_q >= ts_limit_w) begin
                ts_cnt_q      <= 20'd0;
                ts_done_tog_q <= ~ts_done_tog_q;
            end else begin
                ts_cnt_q <= ts_cnt_q + 20'd1;
            end
        end
    end

    (* ASYNC_REG = "TRUE" *) logic ts_done_s1_q, ts_done_s2_q;
    logic ts_done_prev_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ts_done_s1_q   <= 1'b0;
            ts_done_s2_q   <= 1'b0;
            ts_done_prev_q <= 1'b0;
        end else begin
            ts_done_s1_q   <= ts_done_tog_q;
            ts_done_s2_q   <= ts_done_s1_q;
            ts_done_prev_q <= ts_done_s2_q;
        end
    end
    assign ts_tx_done = (ts_done_s2_q ^ ts_done_prev_q) & gen2_active;

    // -------------------------------------------------------------------------
    // Gen 2 RX Datapath -> RX Link Framer.
    // -------------------------------------------------------------------------
    wire         rx_blk_valid_w;
    wire [127:0] rx_blk_data_w;
    wire         rx_data_stream_w;
    wire         rx_aligned_w, rx_locked_w, rx_pol_w, rx_align_err_w;
    wire         rx_tseq_w, rx_ts1_w, rx_ts2_w;
    wire [7:0]   rx_link_cfg_w;
    wire         rx_sds_w, rx_sync_w, rx_skp_w;

    usb3_gen2_rx #(
        .DW   (DW),
        .N_TS (8)
    ) u_gen2_rx (
        .clk            (rx_clk),
        .rst            (rx_rst_loc_q),
        .s_valid        (raw_rx_valid & g2_rx_en_s2_q),
        .s_data         (raw_rx_data),
        .m_valid        (rx_blk_valid_w),
        .m_data         (rx_blk_data_w),
        .data_stream    (rx_data_stream_w),
        .aligned        (rx_aligned_w),
        .locked         (rx_locked_w),
        .polarity       (rx_pol_w),
        .align_err      (rx_align_err_w),
        .rx_tseq        (rx_tseq_w),
        .rx_ts1         (rx_ts1_w),
        .rx_ts2         (rx_ts2_w),
        .rx_ts_link_cfg (rx_link_cfg_w),
        .rx_sds         (rx_sds_w),
        .rx_sync        (rx_sync_w),
        .rx_skp         (rx_skp_w),
        .blk_count      (dbg_rx_blk_cnt),
        .hdr_err_count  (dbg_rx_hdr_err_cnt)
    );

    usb3_gen2_link_rx #(
        .WIDE_BULK (WIDE_BULK)
    ) u_link_rx (
        .rx_clk             (rx_clk),
        .rx_rst             (rx_rst_loc_q),
        .sys_clk            (sys_clk),
        .sys_rst            (sys_rst || !gen2_active),
        .s_valid            (rx_blk_valid_w),
        .s_data             (rx_blk_data_w),
        .data_stream        (rx_data_stream_w),
        .rx_ready           (rx_ready & gen2_active),
        .m_valid            (link_rx_valid),
        .m_data             (link_rx_data),
        .m_ctrl             (link_rx_ctrl),
        .m_hi_valid         (link_rx_hi_valid),
        .m_hi_data          (link_rx_hi_data),
        .lc_valid           (link_lc_valid),
        .lc_ready           (link_lc_ready),
        .lc_data            (link_lc_data),
        .framing_err_count  (dbg_rx_frm_err_cnt),
        .framing_corr_count ()
    );

    // Toggle CDC for rx_ts1 / rx_ts2 pulses and MultiReg for link_cfg / aligned / locked.
    logic rx_ts1_tog_q, rx_ts2_tog_q;
    (* ASYNC_REG = "TRUE" *) logic stream_s1_q, stream_s2_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst || !gen2_active) begin
            stream_s1_q <= 1'b0;
            stream_s2_q <= 1'b0;
        end else begin
            stream_s1_q <= rx_data_stream_w;
            stream_s2_q <= stream_s1_q;
        end
    end
    assign rx_stream_active_sys = stream_s2_q;
    always_ff @(posedge rx_clk) begin
        if (rx_rst) begin
            rx_ts1_tog_q <= 1'b0;
            rx_ts2_tog_q <= 1'b0;
        end else begin
            if (rx_ts1_w) rx_ts1_tog_q <= ~rx_ts1_tog_q;
            if (rx_ts2_w) rx_ts2_tog_q <= ~rx_ts2_tog_q;
        end
    end

    (* ASYNC_REG = "TRUE" *) logic rx_ts1_s1_q, rx_ts1_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_ts2_s1_q, rx_ts2_s2_q;
    (* ASYNC_REG = "TRUE" *) logic [7:0] rx_cfg_s1_q, rx_cfg_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_aln_s1_q, rx_aln_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_lck_s1_q, rx_lck_s2_q;
    logic rx_ts1_prev_q, rx_ts2_prev_q;

    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            rx_ts1_s1_q   <= 1'b0; rx_ts1_s2_q   <= 1'b0; rx_ts1_prev_q <= 1'b0;
            rx_ts2_s1_q   <= 1'b0; rx_ts2_s2_q   <= 1'b0; rx_ts2_prev_q <= 1'b0;
            rx_cfg_s1_q   <= 8'd0; rx_cfg_s2_q   <= 8'd0;
            rx_aln_s1_q   <= 1'b0; rx_aln_s2_q   <= 1'b0;
            rx_lck_s1_q   <= 1'b0; rx_lck_s2_q   <= 1'b0;
        end else begin
            rx_ts1_s1_q   <= rx_ts1_tog_q; rx_ts1_s2_q <= rx_ts1_s1_q; rx_ts1_prev_q <= rx_ts1_s2_q;
            rx_ts2_s1_q   <= rx_ts2_tog_q; rx_ts2_s2_q <= rx_ts2_s1_q; rx_ts2_prev_q <= rx_ts2_s2_q;
            rx_cfg_s1_q   <= rx_link_cfg_w; rx_cfg_s2_q <= rx_cfg_s1_q;
            rx_aln_s1_q   <= rx_aligned_w;  rx_aln_s2_q <= rx_aln_s1_q;
            rx_lck_s1_q   <= rx_locked_w;   rx_lck_s2_q <= rx_lck_s1_q;
        end
    end

    assign ts_rx_ts1          = (rx_ts1_s2_q ^ rx_ts1_prev_q) & gen2_active;
    assign ts_rx_ts2          = (rx_ts2_s2_q ^ rx_ts2_prev_q) & gen2_active;
    assign ts_rx_ts2_link_cfg = rx_cfg_s2_q;
    assign rx_aligned_sys     = rx_aln_s2_q;
    assign rx_locked_sys      = rx_lck_s2_q;
    // In Gen 2, sustained loss of block alignment feeds Warm Reset detection.
    assign rx_errors_sys      = ~rx_aln_s2_q;

    // -------------------------------------------------------------------------
    // Gen 2 Logical Idle handshake (USB 3.2 7.5.4.10.2):
    // 1 Logical Idle Data Block (16x 0x5A) received, then 1 Logical Idle Data
    // Block transmitted.
    // -------------------------------------------------------------------------
    (* ASYNC_REG = "TRUE" *) logic ih_rx_s1_q, ih_rx_s2_q;
    logic ih_rx_done_q;
    always_ff @(posedge rx_clk) begin
        if (rx_rst) begin
            ih_rx_s1_q   <= 1'b0;
            ih_rx_s2_q   <= 1'b0;
            ih_rx_done_q <= 1'b0;
        end else begin
            ih_rx_s1_q <= idle_handshake & gen2_active;
            ih_rx_s2_q <= ih_rx_s1_q;
            if (!ih_rx_s2_q) begin
                ih_rx_done_q <= 1'b0;
            end else if (rx_blk_valid_w && (rx_blk_data_w == GEN2_IDLE_PAYLOAD)) begin
                ih_rx_done_q <= 1'b1;
            end
        end
    end

    (* ASYNC_REG = "TRUE" *) logic ih_tx_s1_q, ih_tx_s2_q;
    (* ASYNC_REG = "TRUE" *) logic ih_rx2tx_s1_q, ih_rx2tx_s2_q;
    logic ih_tx_done_q;
    always_ff @(posedge tx_clk) begin
        if (tx_rst) begin
            ih_tx_s1_q    <= 1'b0;
            ih_tx_s2_q    <= 1'b0;
            ih_rx2tx_s1_q <= 1'b0;
            ih_rx2tx_s2_q <= 1'b0;
            ih_tx_done_q  <= 1'b0;
        end else begin
            ih_tx_s1_q    <= idle_handshake & gen2_active;
            ih_tx_s2_q    <= ih_tx_s1_q;
            ih_rx2tx_s1_q <= ih_rx_done_q;
            ih_rx2tx_s2_q <= ih_rx2tx_s1_q;
            if (!ih_tx_s2_q) begin
                ih_tx_done_q <= 1'b0;
            end else if (ih_rx2tx_s2_q && tx_idle_pulse_w) begin
                ih_tx_done_q <= 1'b1;
            end
        end
    end

    (* ASYNC_REG = "TRUE" *) logic ih_r_sys1_q, ih_r_sys2_q;
    (* ASYNC_REG = "TRUE" *) logic ih_t_sys1_q, ih_t_sys2_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ih_r_sys1_q <= 1'b0; ih_r_sys2_q <= 1'b0;
            ih_t_sys1_q <= 1'b0; ih_t_sys2_q <= 1'b0;
        end else begin
            ih_r_sys1_q <= ih_rx_done_q; ih_r_sys2_q <= ih_r_sys1_q;
            ih_t_sys1_q <= ih_tx_done_q; ih_t_sys2_q <= ih_t_sys1_q;
        end
    end

    assign idle_handshake_done = idle_handshake & gen2_active & ih_r_sys2_q & ih_t_sys2_q;

endmodule

`default_nettype wire

// ===== rtl/phy/xc7k/usb3_gtx10g_init.sv =====
//==============================================================================
// Module Name  : usb3_gtx10g_init (usb3_gtx10g_tx_init and usb3_gtx10g_rx_init)
// Description  : Dual-rate (5 Gbps Gen 1 / 10 Gbps Gen 2) reset and dynamic
//                RXCDR_CFG DRP reconfiguration sequencing for Kintex-7 GTXE2
//                with QPLL @ 10.0 GHz.
//                - TX init: QPLL reset, wait QPLLLOCK, 500 ns delay, release
//                  GTTXRESET, assert TXUSERRDY, wait TXRESETDONE.
//                - RX init: waits QPLLLOCK, writes the rate-appropriate 72-bit
//                  SSC-tolerant RXCDR_CFG across DRP 9'h0A8..9'h0AC (preserving
//                  reserved bits [15:8] of 9'h0AC via read-modify-write), then
//                  releases GTRXRESET, asserts RXUSERRDY, and waits RXRESETDONE.
//                - Any change in rate_10g automatically triggers RX DRP reload
//                  and GTRXRESET re-initialization so the CDR locks cleanly at
//                  the newly negotiated 5G or 10G rate with SSC.
// Clock Domain : clk (sys_clk, 125 MHz).
// Reset Type   : rst, active-high synchronous.
// Latency      : Registered deglitched outputs; watchdog-protected FSMs.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gtx10g_tx_init (
    input  wire clk,
    input  wire rst,
    input  wire restart,
    input  wire pll_lock,
    input  wire tx_reset_done,
    output wire pll_reset,
    output wire gttxreset,
    output wire txuserrdy,
    output wire ready
);
    localparam logic [2:0] ST_POWER           = 3'd0;
    localparam logic [2:0] ST_WAIT_PLL        = 3'd1;
    localparam logic [2:0] ST_WAIT_INIT       = 3'd2;
    localparam logic [2:0] ST_WAIT_RESET_DONE = 3'd3;
    localparam logic [2:0] ST_READY           = 3'd4;
    localparam logic [16:0] WATCHDOG_MAX      = 17'd125000; // 1 ms @ 125 MHz

    (* ASYNC_REG = "TRUE" *) logic pll_lock_s1_q, pll_lock_s2_q;
    (* ASYNC_REG = "TRUE" *) logic tx_done_s1_q, tx_done_s2_q;
    logic [2:0]  state_q;
    logic [7:0]  delay_q;
    logic [16:0] watchdog_q;
    logic        pll_reset_q;
    logic        gttxreset_q;
    logic        txuserrdy_q;

    assign pll_reset = pll_reset_q;
    assign gttxreset = gttxreset_q;
    assign txuserrdy = txuserrdy_q;
    assign ready     = (state_q == ST_READY);

    always_ff @(posedge clk) begin
        if (rst) begin
            pll_lock_s1_q <= 1'b0;
            pll_lock_s2_q <= 1'b0;
            tx_done_s1_q  <= 1'b0;
            tx_done_s2_q  <= 1'b0;
            state_q       <= ST_POWER;
            delay_q       <= 8'd0;
            watchdog_q    <= 17'd0;
            pll_reset_q   <= 1'b1;
            gttxreset_q   <= 1'b1;
            txuserrdy_q   <= 1'b0;
        end else begin
            pll_lock_s1_q <= pll_lock;
            pll_lock_s2_q <= pll_lock_s1_q;
            tx_done_s1_q  <= tx_reset_done;
            tx_done_s2_q  <= tx_done_s1_q;

            pll_reset_q <= (state_q == ST_POWER);
            gttxreset_q <= (state_q == ST_POWER) | (state_q == ST_WAIT_PLL) |
                           (state_q == ST_WAIT_INIT);
            txuserrdy_q <= (state_q == ST_WAIT_RESET_DONE) | (state_q == ST_READY);

            if (restart || ((state_q != ST_READY) && (watchdog_q == WATCHDOG_MAX))) begin
                state_q    <= ST_POWER;
                delay_q    <= 8'd0;
                watchdog_q <= 17'd0;
            end else begin
                if (state_q == ST_READY) begin
                    watchdog_q <= 17'd0;
                end else begin
                    watchdog_q <= watchdog_q + 17'd1;
                end
                case (state_q)
                    ST_POWER: begin
                        if (delay_q == 8'd63) begin
                            state_q <= ST_WAIT_PLL;
                            delay_q <= 8'd0;
                        end else begin
                            delay_q <= delay_q + 8'd1;
                        end
                    end
                    ST_WAIT_PLL: begin
                        if (pll_lock_s2_q) begin
                            state_q <= ST_WAIT_INIT;
                            delay_q <= 8'd0;
                        end
                    end
                    ST_WAIT_INIT: begin
                        if (delay_q == 8'd63) begin
                            state_q <= ST_WAIT_RESET_DONE;
                            delay_q <= 8'd0;
                        end else begin
                            delay_q <= delay_q + 8'd1;
                        end
                    end
                    ST_WAIT_RESET_DONE: begin
                        if (tx_done_s2_q) begin
                            state_q <= ST_READY;
                        end
                    end
                    default: begin
                        state_q <= ST_READY;
                    end
                endcase
            end
        end
    end

endmodule


module usb3_gtx10g_rx_init #(
    // Gen 1 (5 Gbps, RXOUT_DIV=2, 8b/10b, SSC 0/-5000 ppm)
    parameter logic [71:0] RXCDR_CFG_GEN1 = 72'h0388008BFF40200008,
    // Gen 2 (10 Gbps, RXOUT_DIV=1, 128b/132b, SSC 0/-5000 ppm @ 33 kHz):
    // Keep the AX7325 top-level baseline; idle trials did not establish a
    // repeatable advantage for the experimental DRP 0x0AB=0x8800 setting.
    parameter logic [71:0] RXCDR_CFG_GEN2  = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2 = 1'b1
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        restart,
    input  wire        cdr_ovrd_en,
    input  wire        rate_10g,
    input  wire        pll_lock,
    input  wire        rx_reset_done,
    input  wire        drp_rdy,
    input  wire [15:0] drp_do,
    output wire        gtrxreset,
    output wire        rxpd,
    output wire        rxuserrdy,
    output wire        drp_busy,
    output wire        drp_en,
    output wire        drp_we,
    output wire [8:0]  drp_addr,
    output wire [15:0] drp_di,
    output wire        ready
);
    // GTXE2_CHANNEL DRP addresses for RXCDR_CFG[71:0] (UG476 Table C-1).
    localparam logic [8:0] ADDR_CDR_A = 9'h0A8; // [15:0]
    localparam logic [8:0] ADDR_CDR_B = 9'h0A9; // [31:16]
    localparam logic [8:0] ADDR_CDR_C = 9'h0AA; // [47:32]
    localparam logic [8:0] ADDR_CDR_D = 9'h0AB; // [63:48]
    localparam logic [8:0] ADDR_CDR_E = 9'h0AC; // [7:0] = RXCDR_CFG[71:64], [15:8] reserved
    localparam logic [8:0] ADDR_DIV   = 9'h088; // [2:0] = RXOUT_DIV (0=/1, 1=/2), [6:4] = TXOUT_DIV
    localparam logic [8:0] ADDR_LPM   = 9'h029; // RX_DFE_LPM_CFG: 16'h0954 (DFE), 16'h0904 (LPM)

    localparam logic [3:0] ST_POWER           = 4'd0;
    localparam logic [3:0] ST_WAIT_INIT       = 4'd1;
    localparam logic [3:0] ST_DRP_WR_A        = 4'd2;
    localparam logic [3:0] ST_DRP_WR_B        = 4'd3;
    localparam logic [3:0] ST_DRP_WR_C        = 4'd4;
    localparam logic [3:0] ST_DRP_WR_D        = 4'd5;
    localparam logic [3:0] ST_DRP_RD_E        = 4'd6;
    localparam logic [3:0] ST_DRP_WR_E        = 4'd7;
    localparam logic [3:0] ST_DRP_WAIT        = 4'd8;
    localparam logic [3:0] ST_WAIT_RESET_DONE = 4'd9;
    localparam logic [3:0] ST_READY           = 4'd10;
    localparam logic [3:0] ST_DRP_RD_DIV      = 4'd11;
    localparam logic [3:0] ST_DRP_WR_DIV      = 4'd12;
    localparam logic [3:0] ST_DRP_WR_LPM      = 4'd13;

    localparam logic [19:0] WATCHDOG_MAX = 20'd500000; // 4 ms @ 125 MHz

    (* ASYNC_REG = "TRUE" *) logic pll_lock_s1_q, pll_lock_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_done_s1_q, rx_done_s2_q;

    logic [3:0]  state_q;
    logic [3:0]  drp_next_q;
    logic        drp_is_read_e_q;
    logic        drp_is_read_div_q;
    logic [7:0]  delay_q;
    logic [19:0] watchdog_q;
    logic        rate_latched_q;
    logic [7:0]  cdr_e_hi_q;
    logic [15:0] div_reg_q;

    logic        gtrxreset_q;
    logic        rxpd_q;
    logic        rxuserrdy_q;
    logic        drp_en_q;
    logic        drp_we_q;
    logic [8:0]  drp_addr_q;
    logic [15:0] drp_di_q;

    // One latched rate drives the whole DRP transaction. A change during a
    // write restarts the sequence before the receiver can assert ready.
    wire [2:0]   rx_div_w  = rate_latched_q ? 3'b000 : 3'b001;
    wire [15:0]  rx_eq_w   = (rate_latched_q && ENABLE_DFE_GEN2) ? 16'h0954 : 16'h0904;
    wire [71:0]  cdr_cfg_w = rate_latched_q ? RXCDR_CFG_GEN2 : RXCDR_CFG_GEN1;
    wire         rate_changed_w = (rate_10g != rate_latched_q);

    assign gtrxreset = gtrxreset_q;
    assign rxpd      = rxpd_q;
    assign rxuserrdy = rxuserrdy_q;
    assign drp_en    = drp_en_q;
    assign drp_we    = drp_we_q;
    assign drp_addr  = drp_addr_q;
    assign drp_di    = drp_di_q;
    assign drp_busy  = ((state_q >= ST_DRP_WR_A) && (state_q <= ST_DRP_WAIT)) ||
                       (state_q == ST_DRP_RD_DIV) || (state_q == ST_DRP_WR_DIV) ||
                       (state_q == ST_DRP_WR_LPM);
    assign ready     = (state_q == ST_READY) && !rate_changed_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            pll_lock_s1_q   <= 1'b0;
            pll_lock_s2_q   <= 1'b0;
            rx_done_s1_q    <= 1'b0;
            rx_done_s2_q    <= 1'b0;
            state_q         <= ST_POWER;
            drp_next_q      <= ST_POWER;
            drp_is_read_e_q <= 1'b0;
            drp_is_read_div_q <= 1'b0;
            delay_q         <= 8'd0;
            watchdog_q      <= 20'd0;
            rate_latched_q  <= 1'b0;
            cdr_e_hi_q      <= 8'h00;
            div_reg_q       <= 16'h0011;
            gtrxreset_q     <= 1'b1;
            rxpd_q          <= 1'b1;
            rxuserrdy_q     <= 1'b0;
            drp_en_q        <= 1'b0;
            drp_we_q        <= 1'b0;
            drp_addr_q      <= 9'd0;
            drp_di_q        <= 16'd0;
        end else begin
            pll_lock_s1_q <= pll_lock;
            pll_lock_s2_q <= pll_lock_s1_q;
            rx_done_s1_q  <= rx_reset_done;
            rx_done_s2_q  <= rx_done_s1_q;

            // Default one-cycle DRP pulse cleared.
            drp_en_q <= 1'b0;
            drp_we_q <= 1'b0;

            // Deglitched asynchronous GTX control outputs.
            gtrxreset_q <= (state_q != ST_WAIT_RESET_DONE) && (state_q != ST_READY);
            rxpd_q      <= (state_q == ST_POWER);
            rxuserrdy_q <= (state_q == ST_WAIT_RESET_DONE) || (state_q == ST_READY);

            if (restart || rate_changed_w ||
                ((state_q != ST_READY) && (watchdog_q == WATCHDOG_MAX))) begin
                state_q        <= ST_POWER;
                delay_q        <= 8'd0;
                watchdog_q     <= 20'd0;
                rate_latched_q <= rate_10g;
            end else begin
                if (state_q == ST_READY) begin
                    watchdog_q <= 20'd0;
                end else begin
                    watchdog_q <= watchdog_q + 20'd1;
                end

                case (state_q)
                    ST_POWER: begin
                        rate_latched_q <= rate_10g;
                        state_q        <= ST_WAIT_INIT;
                        delay_q        <= 8'd0;
                    end
                    ST_WAIT_INIT: begin
                        if (pll_lock_s2_q && (delay_q == 8'd63)) begin
                            state_q <= ST_DRP_RD_DIV;
                            delay_q <= 8'd0;
                        end else if (pll_lock_s2_q) begin
                            delay_q <= delay_q + 8'd1;
                        end
                    end
                    ST_DRP_RD_DIV: begin
                        // Read-modify-write 9'h088 so RXOUT_DIV[2:0] matches rate_10g
                        // (000=/1 @ 10G, 001=/2 @ 5G) before GTRXRESET deasserts.
                        drp_en_q          <= 1'b1;
                        drp_we_q          <= 1'b0;
                        drp_addr_q        <= ADDR_DIV;
                        drp_di_q          <= 16'd0;
                        drp_is_read_e_q   <= 1'b0;
                        drp_is_read_div_q <= 1'b1;
                        drp_next_q        <= ST_DRP_WR_DIV;
                        state_q           <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_DIV: begin
                        drp_en_q          <= 1'b1;
                        drp_we_q          <= 1'b1;
                        drp_addr_q        <= ADDR_DIV;
                        drp_di_q          <= {div_reg_q[15:3], rx_div_w};
                        drp_is_read_e_q   <= 1'b0;
                        drp_is_read_div_q <= 1'b0;
                        drp_next_q        <= cdr_ovrd_en ? ST_WAIT_RESET_DONE : ST_DRP_WR_A;
                        state_q           <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_A: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_A;
                        drp_di_q        <= cdr_cfg_w[15:0];
                        drp_is_read_e_q <= 1'b0;
                        drp_is_read_div_q <= 1'b0;
                        drp_next_q      <= ST_DRP_WR_B;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_B: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_B;
                        drp_di_q        <= cdr_cfg_w[31:16];
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_DRP_WR_C;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_C: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_C;
                        drp_di_q        <= cdr_cfg_w[47:32];
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_DRP_WR_D;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_D: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_D;
                        drp_di_q        <= cdr_cfg_w[63:48];
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_DRP_RD_E;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_RD_E: begin
                        // Read-modify-write 9'h0AC so reserved bits [15:8] stay intact.
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b0;
                        drp_addr_q      <= ADDR_CDR_E;
                        drp_di_q        <= 16'd0;
                        drp_is_read_e_q <= 1'b1;
                        drp_next_q      <= ST_DRP_WR_E;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_E: begin
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_CDR_E;
                        drp_di_q        <= {cdr_e_hi_q, cdr_cfg_w[71:64]};
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_DRP_WR_LPM;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WR_LPM: begin
                        // UG476: RX_DFE_LPM_CFG = 16'h0954 for DFE (Gen 2 10G),
                        // 16'h0904 for LPM (Gen 1 5G).
                        drp_en_q        <= 1'b1;
                        drp_we_q        <= 1'b1;
                        drp_addr_q      <= ADDR_LPM;
                        drp_di_q        <= rx_eq_w;
                        drp_is_read_e_q <= 1'b0;
                        drp_next_q      <= ST_WAIT_RESET_DONE;
                        state_q         <= ST_DRP_WAIT;
                    end
                    ST_DRP_WAIT: begin
                        if (drp_rdy) begin
                            if (drp_is_read_e_q) begin
                                cdr_e_hi_q <= drp_do[15:8];
                            end
                            if (drp_is_read_div_q) begin
                                div_reg_q <= drp_do;
                            end
                            state_q <= drp_next_q;
                        end
                    end
                    ST_WAIT_RESET_DONE: begin
                        if (rx_done_s2_q) begin
                            state_q <= ST_READY;
                        end
                    end
                    ST_READY: begin
                        state_q <= ST_READY;
                    end
                    default: begin
                        state_q <= ST_POWER;
                    end
                endcase
            end
        end
    end

endmodule

// RXBUFRESET is asynchronous at the GTX. Drive it with a single registered
// pulse after 65536 stable 125 MHz training cycles (524 us), not a decoded bus.
module usb3_gtx10g_buf_init (
    input wire clk, rst, training,
    output logic buf_reset
);
    logic [16:0] elapsed_q;
    always_ff @(posedge clk) begin
        if (rst || !training) begin
            elapsed_q <= 17'd0;
            buf_reset <= 1'b0;
        end else begin
            if (!(&elapsed_q)) elapsed_q <= elapsed_q + 1'b1;
            buf_reset <= (elapsed_q[16:4] == 13'h1000);
        end
    end
endmodule

`default_nettype wire

// ===== rtl/phy/xc7k/usb3_gtx10g_serdes.sv =====
//==============================================================================
// Module Name  : usb3_gtx10g_serdes
// Description  : Dual-rate Kintex-7 GTXE2 transceiver wrapper for USB 3.2
//                Gen 2x1 (10 Gbps) with Gen 1x1 (5 Gbps) fallback.
//                - GTXE2_COMMON QPLL Upper Band (QPLL_CFG=27'h0680181, N=80,
//                  REFCLK_DIV=1): 125 MHz refclk -> 10.0 GHz VCO.
//                  Supports internal fabric 125 MHz refclk via GTGREFCLK
//                  (USE_FABRIC_REFCLK=1) or dedicated pads (AX7325 default).
//                - 80-bit raw fabric interface; the internal PCS stays 40 bits.
//                  TXRATE selects the TX divider, DRP 088 selects RXOUT_DIV.
//                  Only the GT USRCLK inputs require 250 MHz in Gen 2.
//                - Dynamic DRP reconfiguration of 72-bit SSC-tolerant
//                  RXCDR_CFG (9'h0A8..9'h0AC) upon every 5G <-> 10G rate
//                  change, plus live VIO/DRP debug override port.
// Clock Domain : sys_clk (125 MHz), tx_clk/rx_clk (62.5 MHz @ 5G, 125 MHz @ 10G),
//                oob_clk (15.625 MHz).
// Reset Type   : rst, active-high synchronous in sys_clk.
// Latency      : 1 rx_clk pipeline register on rx_code.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gtx10g_serdes #(
    parameter bit          USE_FABRIC_REFCLK = 1'b0,
    parameter bit          USE_NORTH_REFCLK  = 1'b1,
    parameter logic [71:0] RXCDR_CFG_GEN1    = 72'h0388008BFF40200008,
    parameter logic [71:0] RXCDR_CFG_GEN2    = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2   = 1'b1
) (
    input  wire        sys_clk,
    input  wire        rst,
    input  wire        refclk_p,
    input  wire        refclk_n,
    input  wire        refclk_fabric,
    input  wire        oob_clk,

    input  wire        rate_10g,
    input  wire        rx_eq_training,
    input  wire        tx_polarity,
    input  wire        rx_polarity,
    input  wire        rx_align,
    input  wire        tx_elecidle,
    input  wire        tx_lfps,
    input  wire [19:0] tx_pattern,
    input  wire [79:0] tx_code,
    output wire [79:0] rx_code,
    output wire        rx_elecidle,
    input  wire        rx_reinit,
    input  wire        dbg_disconnect,
    input  wire        dbg_rxcdr_hold,
    input  wire        dbg_cdr_ovrd,
    input  wire        dbg_dfe_en,
    input  wire        dbg_drp_en,
    input  wire        dbg_drp_we,
    input  wire [8:0]  dbg_drp_addr,
    input  wire [15:0] dbg_drp_di,
    output wire [15:0] dbg_drp_do,
    output wire        dbg_drp_rdy,

    output wire        tx_p,
    output wire        tx_n,
    input  wire        rx_p,
    input  wire        rx_n,

    output wire        tx_clk,
    output wire        rx_clk,
    output wire        pll_lock,
    output wire        tx_init_done,
    output wire        rx_init_done,
    output wire        phy_ready,
    output wire        rx_realign,
    output wire [2:0]  rx_bufstatus,
    output wire        rx_cdrlock
);
    logic refclk_gt, refclk_gtg;
    logic qpll_clk, qpll_refclk, qpll_lock, qpll_reset;
    logic tx_gttxreset, tx_userrdy;
    logic rx_gtrxreset, rx_rxpd, rx_userrdy;
    logic init_drp_busy, init_drp_en, init_drp_we;
    logic [8:0]  init_drp_addr;
    logic [15:0] init_drp_di;
    logic        gt_drp_en, gt_drp_we;
    logic [8:0]  gt_drp_addr;
    logic [15:0] gt_drp_di, drp_do;
    logic        drp_rdy;
    logic txoutclk_raw, rxoutclk_raw;
    logic tx_clk_int, rx_clk_int;
    wire tx_pcs_clk, rx_pcs_clk, tx_clocks_ok, rx_clocks_ok;
    wire tx_fsm_done, rx_fsm_done;
    logic tx_reset_done, rx_reset_done;
    logic [63:0] gt_rxdata;
    logic [7:0]  gt_rxcharisk, gt_rxdisperr;
    logic rx_elecidle_raw;
    logic rx_realign_raw;
    logic [2:0] rx_bufstatus_raw;
    logic rx_cdrlock_raw;
    wire [79:0] tx_code_eff, rx_code_w;
    wire [63:0] gt_txdata;
    wire [7:0] gt_txmode, gt_txval;
    logic [79:0] rx_code_q;

    // Synchronize sys_clk controls to tx_clk and rx_clk domains.
    (* ASYNC_REG = "TRUE" *) logic tx_lfps_s1_q, tx_lfps_s2_q;
    (* ASYNC_REG = "TRUE" *) logic tx_pat_bit_s1_q, tx_pat_bit_s2_q;
    (* ASYNC_REG = "TRUE" *) logic tx_ei_s1_q, tx_ei_s2_q;
    (* ASYNC_REG = "TRUE" *) logic tx_rate_s1_q, tx_rate_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_align_s1_q, rx_align_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_pol_s1_q, rx_pol_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_rate_s1_q, rx_rate_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_dfe_s1_q, rx_dfe_s2_q;

    always_ff @(posedge tx_clk_int) begin
        tx_lfps_s1_q    <= tx_lfps;
        tx_lfps_s2_q    <= tx_lfps_s1_q;
        tx_pat_bit_s1_q <= tx_pattern[0];
        tx_pat_bit_s2_q <= tx_pat_bit_s1_q;
        tx_ei_s1_q      <= tx_elecidle | dbg_disconnect;
        tx_ei_s2_q      <= tx_ei_s1_q;
        tx_rate_s1_q    <= rate_10g;
        tx_rate_s2_q    <= tx_rate_s1_q;
    end

    always_ff @(posedge rx_clk_int) begin
        rx_align_s1_q <= rx_align;
        rx_align_s2_q <= rx_align_s1_q;
        rx_pol_s1_q   <= rx_polarity;
        rx_pol_s2_q   <= rx_pol_s1_q;
        rx_rate_s1_q  <= rate_10g;
        rx_rate_s2_q  <= rx_rate_s1_q;
        rx_dfe_s1_q   <= dbg_dfe_en;
        rx_dfe_s2_q   <= rx_dfe_s1_q;
    end

    assign tx_code_eff = tx_lfps_s2_q ? {80{tx_pat_bit_s2_q}} : tx_code;

    // Reference clock selection: internal fabric 125 MHz via GTGREFCLK or
    // external dedicated MGTREFCLK0 pads via IBUFDS_GTE2.
    generate
        if (USE_FABRIC_REFCLK) begin : g_fabric_refclk
            assign refclk_gt  = 1'b0;
            assign refclk_gtg = refclk_fabric;
        end else begin : g_pad_refclk
            IBUFDS_GTE2 u_refclk_buf (
                .CEB (1'b0),
                .I   (refclk_p),
                .IB  (refclk_n),
                .O   (refclk_gt)
            );
            assign refclk_gtg = 1'b0;
        end
    endgenerate

    // GTXE2_COMMON QPLL Upper Band: 125 MHz * 80 / 1 = 10.0 GHz VCO ->
    // 10.0 Gbps at OUT_DIV=1 (Gen 2) and 5.0 Gbps at OUT_DIV=2 (Gen 1).
    // QPLLREFCLKSEL:
    //   3'b111 = GTGREFCLK (internal fabric clock, USE_FABRIC_REFCLK=1)
    //   3'b001 = GTREFCLK0 (dedicated MGTREFCLK0 via IBUFDS_GTE2; per UG476
    //            Table 2-6, when only one dedicated reference clock drives
    //            GTXE2_COMMON, connect it to GTREFCLK0 with QPLLREFCLKSEL=3'b001
    //            and let Vivado map local or north/south routing automatically,
    //            or connect GTSOUTHREFCLK1 with 3'b110 for Quad above -> below).
    //            Using GTREFCLK0 + 3'b001 is Xilinx's recommended single-clock
    //            form; Vivado swaps the pin AND updates QPLLREFCLKSEL in bitgen.
    localparam logic [2:0] QPLL_REFSEL_P =
        USE_FABRIC_REFCLK ? 3'b111 : 3'b001;
    GTXE2_COMMON #(
        .SIM_QPLLREFCLK_SEL       (QPLL_REFSEL_P),
        .SIM_RESET_SPEEDUP        ("FALSE"),
        .SIM_VERSION              ("4.0"),
        .BIAS_CFG                 (64'h0000040000001000),
        .COMMON_CFG               (32'h00000000),
        .QPLL_CFG                 (27'h0680181),       // bit[6]=0 -> Upper Band (9.8-12.5 GHz)
        .QPLL_CLKOUT_CFG          (4'b0000),
        .QPLL_COARSE_FREQ_OVRD    (6'b010000),
        .QPLL_COARSE_FREQ_OVRD_EN (1'b0),
        .QPLL_CP                  (10'b0000011111),
        .QPLL_CP_MONITOR_EN       (1'b0),
        .QPLL_DMONITOR_SEL        (1'b0),
        .QPLL_FBDIV               (10'b0100100000),    // N = 80
        .QPLL_FBDIV_MONITOR_EN    (1'b0),
        .QPLL_FBDIV_RATIO         (1'b1),
        .QPLL_INIT_CFG            (24'h000006),
        .QPLL_LOCK_CFG            (16'h21E8),
        .QPLL_LPF                 (4'b1101),
        .QPLL_REFCLK_DIV          (1)
    ) u_qpll (
        .BGBYPASSB      (1'b1),
        .BGMONITORENB   (1'b1),
        .BGPDB          (1'b1),
        .BGRCALOVRD     (5'b11111),
        .DRPADDR        (8'd0),
        .DRPCLK         (sys_clk),
        .DRPDI          (16'd0),
        .DRPEN          (1'b0),
        .DRPWE          (1'b0),
        .GTGREFCLK      (refclk_gtg),
        .GTNORTHREFCLK0 (1'b0),
        .GTNORTHREFCLK1 (1'b0),
        .GTREFCLK0      (refclk_gt),
        .GTREFCLK1      (1'b0),
        .GTSOUTHREFCLK0 (1'b0),
        .GTSOUTHREFCLK1 (1'b0),
        .PMARSVD        (8'd0),
        .QPLLLOCKDETCLK (sys_clk),
        .QPLLLOCKEN     (1'b1),
        .QPLLOUTRESET   (1'b0),
        .QPLLPD         (1'b0),
        .QPLLREFCLKSEL  (QPLL_REFSEL_P),
        .QPLLRESET      (qpll_reset),
        .QPLLRSVD1      (16'd0),
        .QPLLRSVD2      (5'b11111),
        .RCALENB        (1'b1),
        .DRPDO          (),
        .DRPRDY         (),
        .QPLLDMONITOR   (),
        .QPLLFBCLKLOST  (),
        .QPLLLOCK       (qpll_lock),
        .QPLLOUTCLK     (qpll_clk),
        .QPLLOUTREFCLK  (qpll_refclk),
        .QPLLREFCLKLOST (),
        .REFCLKOUTMONITOR ()
    );

    usb3_gtx10g_tx_init u_tx_init (
        .clk           (sys_clk),
        .rst           (rst),
        .restart       (1'b0),
        .pll_lock      (qpll_lock),
        .tx_reset_done (tx_reset_done),
        .pll_reset     (qpll_reset),
        .gttxreset     (tx_gttxreset),
        .txuserrdy     (tx_userrdy),
        .ready         (tx_fsm_done)
    );

    usb3_gtx10g_rx_init #(
        .RXCDR_CFG_GEN1 (RXCDR_CFG_GEN1),
        .RXCDR_CFG_GEN2 (RXCDR_CFG_GEN2),
        .ENABLE_DFE_GEN2(ENABLE_DFE_GEN2)
    ) u_rx_init (
        .clk           (sys_clk),
        .rst           (rst),
        .restart       (rx_reinit),
        .cdr_ovrd_en   (dbg_cdr_ovrd),
        .rate_10g      (rate_10g),
        .pll_lock      (qpll_lock),
        .rx_reset_done (rx_reset_done),
        .drp_rdy       (drp_rdy),
        .drp_do        (drp_do),
        .gtrxreset     (rx_gtrxreset),
        .rxpd          (rx_rxpd),
        .rxuserrdy     (rx_userrdy),
        .drp_busy      (init_drp_busy),
        .drp_en        (init_drp_en),
        .drp_we        (init_drp_we),
        .drp_addr      (init_drp_addr),
        .drp_di        (init_drp_di),
        .ready         (rx_fsm_done)
    );

    // Never feed RX from the TX or board clock: host SSC must be tracked.
    // The buffers isolate the PMA outputs from the two independent CMTs.
    // TXRATE is sampled by the old TXUSRCLK2 before resetting its MMCM.
    // Keep the rate synchronizer running independently of tx_init_done.
    (* ASYNC_REG = "TRUE" *) logic tx_rate_ack1_q, tx_rate_ack2_q;
    always_ff @(posedge sys_clk) begin
        tx_rate_ack1_q <= tx_rate_s2_q;
        tx_rate_ack2_q <= tx_rate_ack1_q;
    end
    usb3_gtx80_clocks u_tx_clocks (
        .sys_clk(sys_clk), .reset(rst || tx_gttxreset),
        .rate(tx_rate_ack2_q), .outclk(txoutclk_raw),
        .pcs_clk(tx_pcs_clk), .fabric_clk(tx_clk_int), .ready(tx_clocks_ok)
    );
    usb3_gtx80_clocks u_rx_clocks (
        .sys_clk(sys_clk), .reset(rst || rx_gtrxreset),
        .rate(rate_10g), .outclk(rxoutclk_raw),
        .pcs_clk(rx_pcs_clk), .fabric_clk(rx_clk_int), .ready(rx_clocks_ok)
    );
    assign tx_init_done = tx_fsm_done && tx_clocks_ok && (tx_rate_ack2_q == rate_10g);
    assign rx_init_done = rx_fsm_done && rx_clocks_ok;

    assign tx_clk       = tx_clk_int;
    assign rx_clk       = rx_clk_int;
    assign pll_lock     = qpll_lock;
    assign phy_ready    = tx_init_done & rx_init_done & qpll_lock;
    assign rx_elecidle  = rx_elecidle_raw;
    assign rx_realign   = rx_realign_raw;
    assign rx_bufstatus = rx_bufstatus_raw;
    assign rx_cdrlock   = rx_cdrlock_raw;

    // Re-center the GTX elastic buffer once the recovered clock has settled.
    // Only during Gen 2 Polling.RxEQ: never reset an active packet or retrigger
    // on a latched RXBUFSTATUS. TSEQ lasts ~6.9 ms at the board settings.
    wire rx_buf_reset;
    usb3_gtx10g_buf_init u_buf_init (
        .clk(sys_clk), .rst(rst),
        .training(rate_10g && rx_eq_training && rx_init_done),
        .buf_reset(rx_buf_reset)
    );

    // Mux DRP between RX rate-switch RXCDR_CFG loader and live VIO debug port.
    assign gt_drp_en   = init_drp_busy ? init_drp_en   : dbg_drp_en;
    assign gt_drp_we   = init_drp_busy ? init_drp_we   : dbg_drp_we;
    assign gt_drp_addr = init_drp_busy ? init_drp_addr : dbg_drp_addr;
    assign gt_drp_di   = init_drp_busy ? init_drp_di   : dbg_drp_di;
    assign dbg_drp_do  = drp_do;
    assign dbg_drp_rdy = (~init_drp_busy) & drp_rdy;

    // Raw 8b/10b bypass: the two sideband bits extend each lane to 10 bits.
    // Lane zero is earliest on the wire (including in Gen 1 fallback).
    for (genvar lane = 0; lane < 8; lane++) begin : g_raw_lane
        assign gt_txdata[lane*8 +: 8] = tx_code_eff[lane*10 +: 8];
        assign gt_txval[lane] = tx_code_eff[lane*10 + 8];
        assign gt_txmode[lane] = tx_code_eff[lane*10 + 9];
        assign rx_code_w[lane*10 +: 10] = {gt_rxdisperr[lane], gt_rxcharisk[lane],
                                          gt_rxdata[lane*8 +: 8]};
    end

    always_ff @(posedge rx_clk_int) begin
        rx_code_q <= rx_code_w;
    end
    assign rx_code = rx_code_q;

    GTXE2_CHANNEL #(
        .SIM_CPLLREFCLK_SEL             (3'b001),
        .SIM_RECEIVER_DETECT_PASS       ("TRUE"),
        .SIM_RESET_SPEEDUP              ("FALSE"),
        .SIM_TX_EIDLE_DRIVE_LEVEL       ("X"),
        .SIM_VERSION                    ("4.0"),

        // CPLL unused (powered down); channel runs off QPLL.
        .CPLL_CFG                       (24'hBC07DC),
        .CPLL_FBDIV                     (4),
        .CPLL_FBDIV_45                  (5),
        .CPLL_INIT_CFG                  (24'h00001E),
        .CPLL_LOCK_CFG                  (16'h01E8),
        .CPLL_REFCLK_DIV                (1),

        // Two 40-bit internal PCS words per 80-bit fabric transfer.
        .TXOUT_DIV                      (2),
        .RXOUT_DIV                      (2),
        .TX_CLK25_DIV                   (5),
        .RX_CLK25_DIV                   (5),
        .TX_CLKMUX_PD                   (1'b1),
        .RX_CLKMUX_PD                   (1'b1),
        .TX_DATA_WIDTH                  (80),
        .TX_INT_DATAWIDTH               (1),
        .RX_DATA_WIDTH                  (80),
        .RX_INT_DATAWIDTH               (1),
        .TX_XCLK_SEL                    ("TXOUT"),
        .RX_XCLK_SEL                    ("RXREC"),
        .OUTREFCLK_SEL_INV              (2'b11),

        // Reset timing.
        .TXPCSRESET_TIME                (5'b00001),
        .RXPCSRESET_TIME                (5'b00001),
        .TXPMARESET_TIME                (5'b00001),
        .RXPMARESET_TIME                (5'b00011),
        .RXBUFRESET_TIME                (5'b00001),
        .RXCDRFREQRESET_TIME            (5'b00001),
        .RXCDRPHRESET_TIME              (5'b00001),
        .RXISCANRESET_TIME              (5'b00001),
        .RXDFELPMRESET_TIME             (7'b0001111),

        // Comma alignment on any byte (enabled only in Gen 1; disabled in Gen 2).
        .ALIGN_COMMA_DOUBLE             ("FALSE"),
        .ALIGN_COMMA_ENABLE             (10'b1111111111),
        .ALIGN_COMMA_WORD               (1),
        .ALIGN_MCOMMA_DET               ("TRUE"),
        .ALIGN_MCOMMA_VALUE             (10'b1010000011),
        .ALIGN_PCOMMA_DET               ("TRUE"),
        .ALIGN_PCOMMA_VALUE             (10'b0101111100),
        .DEC_MCOMMA_DETECT              ("TRUE"),
        .DEC_PCOMMA_DETECT              ("TRUE"),
        .DEC_VALID_COMMA_ONLY           ("TRUE"),
        .SHOW_REALIGN_COMMA             ("TRUE"),
        .RXSLIDE_AUTO_WAIT              (7),
        .RXSLIDE_MODE                   ("OFF"),

        // Clock correction & channel bonding disabled (handled in fabric).
        .CBCC_DATA_SOURCE_SEL           ("DECODED"),
        .CHAN_BOND_KEEP_ALIGN           ("FALSE"),
        .CHAN_BOND_MAX_SKEW             (1),
        .CHAN_BOND_SEQ_1_1              (10'b0000000000),
        .CHAN_BOND_SEQ_1_2              (10'b0000000000),
        .CHAN_BOND_SEQ_1_3              (10'b0000000000),
        .CHAN_BOND_SEQ_1_4              (10'b0000000000),
        .CHAN_BOND_SEQ_1_ENABLE         (4'b1111),
        .CHAN_BOND_SEQ_2_1              (10'b0000000000),
        .CHAN_BOND_SEQ_2_2              (10'b0000000000),
        .CHAN_BOND_SEQ_2_3              (10'b0000000000),
        .CHAN_BOND_SEQ_2_4              (10'b0000000000),
        .CHAN_BOND_SEQ_2_ENABLE         (4'b1111),
        .CHAN_BOND_SEQ_2_USE            ("FALSE"),
        .CHAN_BOND_SEQ_LEN              (1),
        .CLK_CORRECT_USE                ("FALSE"),
        .CLK_COR_KEEP_IDLE              ("FALSE"),
        .CLK_COR_MAX_LAT                (10),
        .CLK_COR_MIN_LAT                (8),
        .CLK_COR_PRECEDENCE             ("TRUE"),
        .CLK_COR_REPEAT_WAIT            (0),
        .CLK_COR_SEQ_1_1                (10'b0100000000),
        .CLK_COR_SEQ_1_2                (10'b0000000000),
        .CLK_COR_SEQ_1_3                (10'b0000000000),
        .CLK_COR_SEQ_1_4                (10'b0000000000),
        .CLK_COR_SEQ_1_ENABLE           (4'b1111),
        .CLK_COR_SEQ_2_1                (10'b0100000000),
        .CLK_COR_SEQ_2_2                (10'b0000000000),
        .CLK_COR_SEQ_2_3                (10'b0000000000),
        .CLK_COR_SEQ_2_4                (10'b0000000000),
        .CLK_COR_SEQ_2_ENABLE           (4'b1111),
        .CLK_COR_SEQ_2_USE              ("FALSE"),
        .CLK_COR_SEQ_LEN                (1),
        .FTS_DESKEW_SEQ_ENABLE          (4'b1111),
        .FTS_LANE_DESKEW_CFG            (4'b1111),
        .FTS_LANE_DESKEW_EN             ("FALSE"),

        // Elastic buffers enabled; auto-reset on dynamic rate change.
        .TXBUF_EN                       ("TRUE"),
        .TXBUF_RESET_ON_RATE_CHANGE     ("TRUE"),
        .RXBUF_EN                       ("TRUE"),
        .RXBUF_ADDR_MODE                ("FAST"),
        .RXBUF_EIDLE_HI_CNT             (4'b1000),
        .RXBUF_EIDLE_LO_CNT             (4'b0000),
        .RXBUF_RESET_ON_CB_CHANGE       ("TRUE"),
        .RXBUF_RESET_ON_COMMAALIGN      ("FALSE"),
        .RXBUF_RESET_ON_EIDLE           ("FALSE"),
        .RXBUF_RESET_ON_RATE_CHANGE     ("TRUE"),
        .RXBUF_THRESH_OVFLW             (61),
        .RXBUF_THRESH_OVRD              ("FALSE"),
        .RXBUF_THRESH_UNDFLW            (4),
        .RX_BUFFER_CFG                  (6'b000000),
        .RX_DEFER_RESET_BUF_EN          ("TRUE"),
        .RX_DISPERR_SEQ_MATCH           ("TRUE"),

        // SSC-tolerant CDR & LPM/DFE equalizer settings (initial Gen 1;
        // dynamically updated via DRP to RXCDR_CFG_GEN2 when switching to 10G).
        .RXCDR_CFG                      (RXCDR_CFG_GEN1),
        .RXCDR_FR_RESET_ON_EIDLE        (1'b0),
        .RXCDR_HOLD_DURING_EIDLE        (1'b1),
        .RXCDR_LOCK_CFG                 (6'b010101),
        .RXCDR_PH_RESET_ON_EIDLE        (1'b0),
        .RX_DFE_LPM_CFG                 (16'h0904),
        .RX_DFE_LPM_HOLD_DURING_EIDLE   (1'b1),
        .RXLPM_HF_CFG                   (14'b00000011110000),
        .RXLPM_LF_CFG                   (14'b00000011110000),
        .RX_DFE_GAIN_CFG                (23'h020FEA),
        .RX_DFE_H2_CFG                  (12'b000000000000),
        .RX_DFE_H3_CFG                  (12'b000001000000),
        .RX_DFE_H4_CFG                  (11'b00011110000),
        .RX_DFE_H5_CFG                  (11'b00011100000),
        .RX_DFE_KL_CFG                  (13'b0000011111110),
        .RX_DFE_KL_CFG2                 (32'h301148AC),
        .RX_DFE_UT_CFG                  (17'b10001111000000000),
        .RX_DFE_VP_CFG                  (17'b00011111100000011),
        .RX_DFE_XYD_CFG                 (13'b0000000000000),
        .RX_OS_CFG                      (13'b0000010000000),
        .RX_BIAS_CFG                    (12'b000000000100),
        .RX_CM_SEL                      (2'b11),
        .RX_CM_TRIM                     (3'b010),
        .PMA_RSV                        (32'h00018480),
        .PMA_RSV2                       (16'h2050),
        .PMA_RSV3                       (2'b00),
        .PMA_RSV4                       (32'h00000000),
        .TERM_RCAL_CFG                  (5'b10000),
        .TERM_RCAL_OVRD                 (1'b0),

        // OOB / LFPS detector powered up (bit 8) and clocked from CLKRSVD[0] (bit 3).
        .PCS_PCIE_EN                    ("FALSE"),
        .PCS_RSVD_ATTR                  (48'h0000_0000_0108),
        .RXOOB_CFG                      (7'b0000110),
        .RX_SIG_VALID_DLY               (10),
        .SAS_MAX_COM                    (64),
        .SAS_MIN_COM                    (36),
        .SATA_BURST_SEQ_LEN             (4'b0101),
        .SATA_BURST_VAL                 (3'b100),
        .SATA_CPLL_CFG                  ("VCO_3000MHZ"),
        .SATA_EIDLE_VAL                 (3'b100),
        .SATA_MAX_BURST                 (8),
        .SATA_MAX_INIT                  (21),
        .SATA_MAX_WAKE                  (7),
        .SATA_MIN_BURST                 (4),
        .SATA_MIN_INIT                  (12),
        .SATA_MIN_WAKE                  (4),

        // TX electrical / swing / misc settings.
        .TX_DRIVE_MODE                  ("DIRECT"),
        .TX_DEEMPH0                     (5'b00000),
        .TX_DEEMPH1                     (5'b00000),
        .TX_EIDLE_ASSERT_DELAY          (3'b110),
        .TX_EIDLE_DEASSERT_DELAY        (3'b100),
        .TX_LOOPBACK_DRIVE_HIZ          ("FALSE"),
        .TX_MAINCURSOR_SEL              (1'b0),
        .TX_MARGIN_FULL_0               (7'b1001110),
        .TX_MARGIN_FULL_1               (7'b1001001),
        .TX_MARGIN_FULL_2               (7'b1000101),
        .TX_MARGIN_FULL_3               (7'b1000010),
        .TX_MARGIN_FULL_4               (7'b1000000),
        .TX_MARGIN_LOW_0                (7'b1000110),
        .TX_MARGIN_LOW_1                (7'b1000100),
        .TX_MARGIN_LOW_2                (7'b1000010),
        .TX_MARGIN_LOW_3                (7'b1000000),
        .TX_MARGIN_LOW_4                (7'b1000000),
        .TX_PREDRIVER_MODE              (1'b0),
        .TX_QPI_STATUS_EN               (1'b0),
        .TX_RXDETECT_CFG                (14'h1832),
        .TX_RXDETECT_REF                (3'b100),
        .TXGEARBOX_EN                   ("FALSE"),
        .RXGEARBOX_EN                   ("FALSE"),
        .GEARBOX_MODE                   (3'b000),
        .TXDLY_CFG                      (16'h001F),
        .TXDLY_LCFG                     (9'h030),
        .TXDLY_TAP_CFG                  (16'h0000),
        .TXPHDLY_CFG                    (24'h084020),
        .TXPH_CFG                       (16'h0780),
        .TXPH_MONITOR_SEL               (5'b00000),
        .RXDLY_CFG                      (16'h001F),
        .RXDLY_LCFG                     (9'h030),
        .RXDLY_TAP_CFG                  (16'h0000),
        .RXPHDLY_CFG                    (24'h084020),
        .RXPH_CFG                       (24'h000000),
        .RXPH_MONITOR_SEL               (5'b00000),
        .RX_DDI_SEL                     (6'b000000),
        .RX_DEBUG_CFG                   (12'b000000000000),
        .RXPRBS_ERR_LOOPBACK            (1'b0),
        .PD_TRANS_TIME_FROM_P2          (12'h03C),
        .PD_TRANS_TIME_NONE_P2          (8'h3C),
        .PD_TRANS_TIME_TO_P2            (8'h64),
        .TRANS_TIME_RATE                (8'h0E),
        .DMONITOR_CFG                   (24'h000A00),
        .ES_CONTROL                     (6'b000000),
        .ES_ERRDET_EN                   ("FALSE"),
        .ES_EYE_SCAN_EN                 ("TRUE"),
        .ES_HORZ_OFFSET                 (12'h000),
        .ES_PMA_CFG                     (10'b0000000000),
        .ES_PRESCALE                    (5'b00000),
        .ES_QUALIFIER                   (80'h00000000000000000000),
        .ES_QUAL_MASK                   (80'h00000000000000000000),
        .ES_SDATA_MASK                  (80'h00000000000000000000),
        .ES_VERT_OFFSET                 (9'b000000000),
        .TST_RSV                        (32'h00000000),
        .UCODEER_CLR                    (1'b0)
    ) u_gtx (
        // QPLL selected for both TX and RX; CPLL powered down.
        .CPLLLOCKDETCLK                 (sys_clk),
        .CPLLLOCKEN                     (1'b0),
        .CPLLPD                         (1'b1),
        .CPLLREFCLKSEL                  (3'b001),
        .CPLLRESET                      (1'b0),
        .GTGREFCLK                      (1'b0),
        .GTNORTHREFCLK0                 (1'b0),
        .GTNORTHREFCLK1                 (1'b0),
        .GTREFCLK0                      (1'b0),
        .GTREFCLK1                      (1'b0),
        .GTSOUTHREFCLK0                 (1'b0),
        .GTSOUTHREFCLK1                 (1'b0),
        .QPLLCLK                        (qpll_clk),
        .QPLLREFCLK                     (qpll_refclk),
        .TXSYSCLKSEL                    (2'b11),
        .RXSYSCLKSEL                    (2'b11),

        // DRP port (shared between rate-switch RXCDR_CFG loader & debug).
        .DRPADDR                        (gt_drp_addr),
        .DRPCLK                         (sys_clk),
        .DRPDI                          (gt_drp_di),
        .DRPEN                          (gt_drp_en),
        .DRPWE                          (gt_drp_we),

        // OOB clock on CLKRSVD[0].
        .CLKRSVD                        ({3'b000, oob_clk}),

        // Reset & general control.
        .CFGRESET                       (1'b0),
        .GTRESETSEL                     (1'b0),
        .GTRSVD                         (16'd0),
        .GTRXRESET                      (rx_gtrxreset),
        .GTTXRESET                      (tx_gttxreset),
        .LOOPBACK                       (3'b000),
        .PCSRSVDIN                      (16'd0),
        .PCSRSVDIN2                     (5'd0),
        .PMARSVDIN                      (5'd0),
        .PMARSVDIN2                     (5'd0),
        .RESETOVRD                      (1'b0),
        .SETERRSTATUS                   (1'b0),
        .TSTIN                          (20'hFFFFF),

        // Eye scan.
        .EYESCANMODE                    (1'b0),
        .EYESCANRESET                   (1'b0),
        .EYESCANTRIGGER                 (1'b0),

        // RX path: 80-bit raw (8b/10b bypassed), dynamic /2 (5G) vs /1 (10G).
        .GTXRXN                         (rx_n),
        .GTXRXP                         (rx_p),
        .RX8B10BEN                      (1'b0),
        .RXBUFRESET                     (rx_buf_reset),
        .RXCDRFREQRESET                 (1'b0),
        .RXCDRHOLD                      (dbg_rxcdr_hold),
        .RXCDROVRDEN                    (1'b0),
        .RXCDRRESET                     (1'b0),
        .RXCDRRESETRSV                  (1'b0),
        .RXCHBONDEN                     (1'b0),
        .RXCHBONDI                      (5'd0),
        .RXCHBONDLEVEL                  (3'd0),
        .RXCHBONDMASTER                 (1'b0),
        .RXCHBONDSLAVE                  (1'b0),
        .RXCOMMADETEN                   (~rx_rate_s2_q),
        .RXDDIEN                        (1'b0),
        .RXDFEAGCHOLD                   (1'b0),
        .RXDFEAGCOVRDEN                 (1'b0),
        .RXDFECM1EN                     (1'b0),
        .RXDFELFHOLD                    (1'b0),
        .RXDFELFOVRDEN                  (1'b0),
        .RXDFELPMRESET                  (1'b0),
        .RXDFETAP2HOLD                  (1'b0),
        .RXDFETAP2OVRDEN                (1'b0),
        .RXDFETAP3HOLD                  (1'b0),
        .RXDFETAP3OVRDEN                (1'b0),
        .RXDFETAP4HOLD                  (1'b0),
        .RXDFETAP4OVRDEN                (1'b0),
        .RXDFETAP5HOLD                  (1'b0),
        .RXDFETAP5OVRDEN                (1'b0),
        .RXDFEUTHOLD                    (1'b0),
        .RXDFEUTOVRDEN                  (1'b0),
        .RXDFEVPHOLD                    (1'b0),
        .RXDFEVPOVRDEN                  (1'b0),
        .RXDFEVSEN                      (1'b0),
        .RXDFEXYDEN                     (1'b1),
        .RXDFEXYDHOLD                   (1'b0),
        .RXDFEXYDOVRDEN                 (1'b0),
        .RXDLYBYPASS                    (1'b1),
        .RXDLYEN                        (1'b0),
        .RXDLYOVRDEN                    (1'b0),
        .RXDLYSRESET                    (1'b0),
        .RXELECIDLEMODE                 (2'b00),
        .RXGEARBOXSLIP                  (1'b0),
        .RXLPMEN                        (~((ENABLE_DFE_GEN2 | rx_dfe_s2_q) & rx_rate_s2_q)),
        .RXLPMHFHOLD                    (1'b0),
        .RXLPMHFOVRDEN                  (1'b0),
        .RXLPMLFHOLD                    (1'b0),
        .RXLPMLFKLOVRDEN                (1'b0),
        .RXMCOMMAALIGNEN                (rx_align_s2_q & ~rx_rate_s2_q),
        .RXMONITORSEL                   (2'b00),
        .RXOOBRESET                     (1'b0),
        .RXOSHOLD                       (1'b0),
        .RXOSOVRDEN                     (1'b0),
        .RXOUTCLKSEL                    (3'b010),
        .RXPCOMMAALIGNEN                (rx_align_s2_q & ~rx_rate_s2_q),
        .RXPCSRESET                     (1'b0),
        .RXPD                           ({2{rx_rxpd | dbg_disconnect}}),
        .RXPHALIGN                      (1'b0),
        .RXPHALIGNEN                    (1'b0),
        .RXPHDLYPD                      (1'b0),
        .RXPHDLYRESET                   (1'b0),
        .RXPHOVRDEN                     (1'b0),
        .RXPMARESET                     (1'b0),
        .RXPOLARITY                     (rx_pol_s2_q),
        .RXPRBSCNTRESET                 (1'b0),
        .RXPRBSSEL                      (3'b000),
        .RXQPIEN                        (1'b0),
        .RXRATE                         (3'b000),
        .RXSLIDE                        (1'b0),
        .RXUSERRDY                      (rx_userrdy && rx_clocks_ok),
        .RXUSRCLK                       (rx_pcs_clk),
        .RXUSRCLK2                      (rx_clk_int),

        // TX path: 80-bit raw (8b/10b bypassed), dynamic /2 (5G) vs /1 (10G).
        .TX8B10BBYPASS                  (8'b0000_0000),
        .TX8B10BEN                      (1'b0),
        .TXBUFDIFFCTRL                  (3'b100),
        .TXCHARDISPMODE                 (gt_txmode),
        .TXCHARDISPVAL                  (gt_txval),
        .TXCHARISK                      (8'b0000_0000),
        .TXCOMINIT                      (1'b0),
        .TXCOMSAS                       (1'b0),
        .TXCOMWAKE                      (1'b0),
        .TXDATA                         (gt_txdata),
        .TXDEEMPH                       (1'b0),
        .TXDETECTRX                     (1'b0),
        .TXDIFFCTRL                     (4'b1100),
        .TXDIFFPD                       (1'b0),
        .TXDLYBYPASS                    (1'b1),
        .TXDLYEN                        (1'b0),
        .TXDLYHOLD                      (1'b0),
        .TXDLYOVRDEN                    (1'b0),
        .TXDLYSRESET                    (1'b0),
        .TXDLYUPDOWN                    (1'b0),
        .TXELECIDLE                     (tx_ei_s2_q),
        .TXHEADER                       (3'b000),
        .TXINHIBIT                      (1'b0),
        .TXMAINCURSOR                   (7'd0),
        .TXMARGIN                       (3'b000),
        .TXOUTCLKSEL                    (3'b010),
        .TXPCSRESET                     (1'b0),
        .TXPD                           ({2{dbg_disconnect}}),
        .TXPDELECIDLEMODE               (1'b1),
        .TXPHALIGN                      (1'b0),
        .TXPHALIGNEN                    (1'b0),
        .TXPHDLYPD                      (1'b0),
        .TXPHDLYRESET                   (1'b0),
        .TXPHDLYTSTCLK                  (1'b0),
        .TXPHINIT                       (1'b0),
        .TXPHOVRDEN                     (1'b0),
        .TXPISOPD                       (1'b0),
        .TXPMARESET                     (1'b0),
        .TXPOLARITY                     (tx_polarity),
        // USB 3.2 Gen 2 (10 Gbps) standard ~-3 dB TX de-emphasis (CP0/preset)
        // improves host receiver eye opening over passive SFP-to-USB3 cables.
        .TXPOSTCURSOR                   (tx_rate_s2_q ? 5'd10 : 5'd0),
        .TXPOSTCURSORINV                (1'b0),
        .TXPRBSFORCEERR                 (1'b0),
        .TXPRBSSEL                      (3'b000),
        .TXPRECURSOR                    (tx_rate_s2_q ? 5'd3 : 5'd0),
        .TXPRECURSORINV                 (1'b0),
        .TXQPIBIASEN                    (1'b0),
        .TXQPISTRONGPDOWN               (1'b0),
        .TXQPIWEAKPUP                   (1'b0),
        .TXRATE                         (tx_rate_s2_q ? 3'b001 : 3'b010),
        .TXSEQUENCE                     (7'd0),
        .TXSTARTSEQ                     (1'b0),
        .TXSWING                        (1'b0),
        .TXUSERRDY                      (tx_userrdy && tx_clocks_ok),
        .TXUSRCLK                       (tx_pcs_clk),
        .TXUSRCLK2                      (tx_clk_int),

        // Outputs.
        .CPLLLOCK                       (),
        .DRPDO                          (drp_do),
        .DRPRDY                         (drp_rdy),
        .GTXTXN                         (tx_n),
        .GTXTXP                         (tx_p),
        .RXCHARISK                      (gt_rxcharisk),
        .RXDATA                         (gt_rxdata),
        .RXDISPERR                      (gt_rxdisperr),
        .RXBYTEREALIGN                  (rx_realign_raw),
        .RXBUFSTATUS                    (rx_bufstatus_raw),
        .RXCDRLOCK                      (rx_cdrlock_raw),
        .RXELECIDLE                     (rx_elecidle_raw),
        .RXOUTCLK                       (rxoutclk_raw),
        .RXRESETDONE                    (rx_reset_done),
        .TXOUTCLK                       (txoutclk_raw),
        .TXRESETDONE                    (tx_reset_done)
    );

endmodule

// Each PMA clock is 125/250 MHz. A fixed x5 ratio keeps the VCO at
// 625/1250 MHz and produces edge-aligned USRCLK and USRCLK2 outputs.
// Restart on a divider change and qualify LOCKED in the always-on domain.
module usb3_gtx80_clocks (
    input wire sys_clk, reset, rate, outclk,
    output wire pcs_clk, fabric_clk, ready
);
    wire ref_clk, fb, feedback, fast, slow, locked;
    logic previous_rate = 0;
    logic [4:0] settle = '1;
    logic mmcm_reset = 1'b1;
    (* ASYNC_REG = "TRUE" *) logic [2:0] lock_sync = 0;
    always_ff @(posedge sys_clk) begin
        previous_rate <= rate;
        if (reset || previous_rate != rate) settle <= '1;
        else if (settle != 0) settle <= settle - 1'b1;
        mmcm_reset <= reset || previous_rate != rate || settle != 0;
        if (reset || previous_rate != rate || mmcm_reset) lock_sync <= '0;
        else lock_sync <= {lock_sync[1:0], locked};
    end
    assign ready = &lock_sync;
    BUFG u_source (.I(outclk), .O(ref_clk));
    MMCME2_BASE #(
        .CLKIN1_PERIOD(4.0), .DIVCLK_DIVIDE(1), .CLKFBOUT_MULT_F(5.0),
        .CLKOUT0_DIVIDE_F(5.0), .CLKOUT1_DIVIDE(10), .BANDWIDTH("HIGH")
    ) u_mmcm (
        .CLKIN1(ref_clk), .PWRDWN(1'b0), .RST(mmcm_reset),
        .CLKFBIN(feedback), .CLKFBOUT(fb), .LOCKED(locked),
        .CLKOUT0(fast), .CLKOUT1(slow), .CLKFBOUTB(), .CLKOUT0B(),
        .CLKOUT1B(), .CLKOUT2(), .CLKOUT2B(), .CLKOUT3(), .CLKOUT3B(),
        .CLKOUT4(), .CLKOUT5(), .CLKOUT6()
    );
    BUFG u_feedback (.I(fb), .O(feedback));
    BUFG u_pcs (.I(fast), .O(pcs_clk));
    BUFG u_fabric (.I(slow), .O(fabric_clk));
endmodule

`default_nettype wire

// ===== rtl/common/usb3_phy.sv =====
//==============================================================================
// Module Name  : usb3_phy
// Description  : Dual-speed USB 3.2 Gen 2x1 (10 Gbps, 128b/132b) + Gen 1x1
//                (5 Gbps, 8b/10b fallback) device PHY for Kintex-7 GTXE2.
//                - Instantiates usb3_gtx10g_serdes (QPLL @ 10.0 GHz, 80-bit
//                  interface: 62.5 MHz @ 5 Gbps, 125 MHz @ 10 Gbps, dynamic
//                  DRP SSC RXCDR_CFG switch).
//                - Runs SuperSpeedPlus Polling (SCD1/SCD2 + LBPM) when
//                  GEN2_CAPABLE=1; negotiates 10 Gbps with Gen 2 hosts and
//                  falls back cleanly to 5 Gbps with Gen 1 hosts.
//                - Gen 1 datapath: 8-symbol 8b/10b enc/dec (80b @ 62.5 MHz),
//                  16-bit scrambler/descrambler, SKP inserter/filter, COM &
//                  framing word aligners.
//                - Gen 2 datapath: usb3_gen2_pipe (128b/132b block aligner,
//                  23-bit scrambler/descrambler, DC balance, 80b gearbox,
//                  byte-level framing + fast source_lc bypass).
// Clock Domain : sys_clk (125 MHz), tx_clk/rx_clk (62.5 MHz @ 5G, 125 MHz @ 10G),
//                oob_clk (15.625 MHz).
// Reset Type   : sys_rst, active-high synchronous in sys_clk.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_phy #(
    parameter int          TIMER_SCALE       = 1,
    parameter int          TSEQ_SETS_GEN1    = 65536,
    parameter int          TSEQ_SETS_GEN2    = 524288,
    parameter bit          GEN2_CAPABLE      = 1'b1,
    parameter bit          USE_FABRIC_REFCLK = 1'b0,
    parameter bit          USE_NORTH_REFCLK  = 1'b1,
    parameter logic [71:0] RXCDR_CFG_GEN1    = 72'h0388008BFF40200008,
    parameter logic [71:0] RXCDR_CFG_GEN2    = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2   = 1'b1,
    parameter bit          WIDE_BULK         = 1'b0,
    parameter bit          EARLY_BULK_IN     = 1'b0
) (
    input  wire        sys_clk,
    input  wire        sys_rst,
    input  wire        refclk_p,
    input  wire        refclk_n,
    input  wire        refclk_fabric,
    input  wire        oob_clk,

    input  wire        tx_polarity,
    input  wire        rx_polarity,
    output wire        tx_p,
    output wire        tx_n,
    input  wire        rx_p,
    input  wire        rx_n,

    // Link layer TX (first symbol on data[7:0]).
    input  wire        tx_valid,
    output wire        tx_ready,
    input  wire [31:0] tx_data,
    input  wire        tx_hi_valid = 1'b0,
    input  wire [31:0] tx_hi_data = 32'd0,
    input  wire [3:0]  tx_ctrl,
    input  wire        tx_first,
    input  wire        tx_last,
    // Fast TX Link Command bypass (Gen 2).
    input  wire        tx_lc_valid = 1'b0,
    output wire        tx_lc_ready,
    input  wire [31:0] tx_lc_data  = 32'd0,

    // Link layer RX (valid-only main stream + Gen 2 fast source_lc bypass).
    output wire        rx_valid,
    output wire [31:0] rx_data,
    output wire        rx_hi_valid,
    output wire [31:0] rx_hi_data,
    output wire [3:0]  rx_ctrl,
    output wire        rx_lc_valid,
    input  wire        rx_lc_ready,
    output wire [31:0] rx_lc_data,

    // LTSSM / link control and status.
    input  wire        directed_recovery,
    input  wire        link_activity,
    input  wire        lgo_u1,
    input  wire        lgo_u2,
    input  wire        lgo_u3,
    input  wire        lpma,
    input  wire        tx_pending,
    input  wire [7:0]  u2_timeout,
    input  wire        directed_loopback,
    input  wire        loopback_capable,
    input  wire        remote_wakeup_req,
    output wire        phy_ready,
    output wire        gen2_active,
    output wire        u0,
    output wire        recovery,
    output wire        polling_idle,
    output wire        ess_inactive,
    output wire        hot_reset,
    output wire        loopback,
    output wire        compliance,
    output wire        warm_reset,
    output wire [15:0] compliance_ping_count,
    output wire [15:0] rx_error_count,
    output wire        u1,
    output wire        u2,
    output wire        u3,
    output wire [4:0]  ltssm_state,
    output wire [63:0] dbg_phy,
    output wire [21:0] dbg_clk_cnt,
    input  wire [31:0] dbg_ctrl,
    output wire [31:0] dbg_stat,
    output wire        link_reset,
    input  wire        tx_quad_valid = 1'b0,
    input  wire [63:0] tx_quad_data = 64'd0
);
    import usb3_pkg::*;

    function automatic logic [7:0] gray2bin8(input logic [7:0] g);
        logic [7:0] b;
        begin
            b[7] = g[7];
            for (int i = 6; i >= 0; i--) b[i] = b[i+1] ^ g[i];
            gray2bin8 = b;
        end
    endfunction

    // -------------------------------------------------------------------------
    // GTXE2 clocks, resets, and 80-bit line-code interface.
    // -------------------------------------------------------------------------
    logic tx_clk, rx_clk;
    logic tx_path_rst, rx_path_rst;
    logic gt_phy_ready, pll_lock;
    logic tx_init_done, rx_init_done;
    logic [79:0] g1_tx_code_w, g2_tx_code_w, tx_code_mux_w;
    logic        g2_tx_valid_w;
    logic [79:0] rx_code_w;
    logic rx_elecidle_raw;
    logic rx_realign_raw;
    logic [2:0] rx_bufstatus_raw;
    logic rx_cdrlock_raw;
    logic [4:0] ltssm_state_prev_q;
    logic       rx_reinit_w;
    logic       vio_disconnect_w;
    logic       vio_reinit_d_q, vio_reinit_pulse_w;
    logic       vio_drp_go_d_q, vio_drp_en_w;
    logic [15:0] dbg_drp_do_w;
    logic        dbg_drp_rdy_w;
    logic [15:0] dbg_drp_do_q;
    logic [7:0]  dbg_drp_cnt_q;
    (* ASYNC_REG = "TRUE" *) logic       rx_realign_s1_q, rx_realign_s2_q;
    (* ASYNC_REG = "TRUE" *) logic [2:0] rx_bufstatus_s1_q, rx_bufstatus_s2_q;
    (* ASYNC_REG = "TRUE" *) logic       rx_cdrlock_s1_q, rx_cdrlock_s2_q;
    logic [7:0] tx_cyc_bin_q, tx_cyc_gray_q;
    logic [7:0] rx_cyc_bin_q, rx_cyc_gray_q;
    (* ASYNC_REG = "TRUE" *) logic [7:0] tx_cyc_gray_s1_q, tx_cyc_gray_s2_q;
    (* ASYNC_REG = "TRUE" *) logic [7:0] rx_cyc_gray_s1_q, rx_cyc_gray_s2_q;
    logic [7:0]  tx_cyc_last_q, rx_cyc_last_q;
    logic [10:0] tx_cyc_cnt_q, rx_cyc_cnt_q;
    logic [79:0] lb_rd_data_w, lb_code_q;
    logic lb_rd_valid_w, lb_rd_empty_w, lb_wr_full_w;

    // -------------------------------------------------------------------------
    // Training, LFPS, SSP Polling, and LTSSM signals.
    // -------------------------------------------------------------------------
    logic lfps_tx_polling, lfps_rx_polling, lfps_tx_exit;
    logic ltssm_lfps_tx_idle, ltssm_serdes_rx_align;
    logic lfps_rx_u1_exit, lfps_rx_u2_exit, lfps_rx_ping, lfps_rx_reset;
    logic rx_errors_rx, rx_errors_g1_sys, rx_errors_g2_sys, rx_errors_eff_sys;
    logic [4:0] rx_err_hold_q;
    (* ASYNC_REG = "TRUE" *) logic rx_errors_sync1_q, rx_errors_sync2_q;
    logic lfps_tx_g1, lfps_tx_idle_g1;
    logic [19:0] lfps_tx_pattern_g1;
    logic [15:0] lfps_tx_count;
    logic rx_idle_filtered;

    // SSP Polling signals.
    logic ssp_polling_w, ssp_tx_active_w, ssp_tx_lfps_w;
    logic ssp_done_w, ssp_fallback_w, ssp_fail_w, ssp_gen2_w;
    logic [3:0] ssp_state_w;
    logic gen2_active_w;

    // LFPS square wave clock (~20.8 MHz) shared for SSP bursts.
    logic [2:0] ssp_lfps_div_q;
    logic       ssp_lfps_clk_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ssp_lfps_div_q <= 3'd0;
            ssp_lfps_clk_q <= 1'b0;
        end else if (ssp_lfps_div_q == 3'd2) begin
            ssp_lfps_div_q <= 3'd0;
            ssp_lfps_clk_q <= ~ssp_lfps_clk_q;
        end else begin
            ssp_lfps_div_q <= ssp_lfps_div_q + 3'd1;
        end
    end

    wire        lfps_tx_eff      = ssp_tx_active_w ? ssp_tx_lfps_w : lfps_tx_g1;
    wire        lfps_tx_idle_eff = ssp_tx_active_w ? ~ssp_tx_lfps_w : lfps_tx_idle_g1;
    wire [19:0] lfps_tx_pat_eff  = ssp_tx_active_w ? {20{ssp_lfps_clk_q}} : lfps_tx_pattern_g1;

    logic ts_start_tseq, ts_start_ts1, ts_start_ts2;
    logic ts_abort, ts_active_g1, ts_valid_g1, ts_done_g1, ts_first_g1, ts_last_g1;
    logic [31:0] ts_data_g1;
    logic [3:0]  ts_ctrl_g1;
    logic ts_rx_ts1_g1, ts_rx_ts1_inv_g1, ts_rx_ts2_g1;
    logic [7:0] ts_rx_ts2_cfg_g1;
    logic ts_tx_tseq;
    logic ltssm_rx_polarity;
    logic ts_tx_ts2_reset_w, ts_tx_ts2_loopback_w, ts_tx_ts2_scrambling_w;

    // Gen 2 PIPE signals.
    logic g2_ts_tx_done_w, g2_ts_rx_ts1_w, g2_ts_rx_ts2_w;
    logic [7:0] g2_ts_rx_cfg_w;
    logic g2_idle_hs_done_w, g2_rx_aligned_w, g2_rx_locked_w;
    logic g2_link_tx_ready_w;
    logic g2_link_rx_valid_w;
    logic [31:0] g2_link_rx_data_w;
    logic [3:0]  g2_link_rx_ctrl_w;
    logic [15:0] g2_dbg_blk_cnt_w, g2_dbg_herr_cnt_w, g2_dbg_ferr_cnt_w;

    logic idle_handshake, idle_hs_done_g1;
    logic ltssm_tx_ready, ltssm_rx_ready;

    // Select active Gen 1 vs Gen 2 LTSSM feedback.
    wire ts_tx_done_eff      = gen2_active_w ? g2_ts_tx_done_w    : ts_done_g1;
    wire ts_rx_ts1_eff       = gen2_active_w ? g2_ts_rx_ts1_w     : ts_rx_ts1_g1;
    wire ts_rx_ts1_inv_eff   = gen2_active_w ? 1'b0               : ts_rx_ts1_inv_g1;
    wire ts_rx_ts2_eff       = gen2_active_w ? g2_ts_rx_ts2_w     : ts_rx_ts2_g1;
    wire [7:0] ts_rx_cfg_eff = gen2_active_w ? g2_ts_rx_cfg_w     : ts_rx_ts2_cfg_g1;
    wire idle_hs_done_eff    = gen2_active_w ? g2_idle_hs_done_w  : idle_hs_done_g1;
    wire ts_active_eff       = gen2_active_w ? 1'b0               : ts_active_g1;

    // Track Gen 2 TX training state directly from LTSSM state for usb3_gen2_pipe.
    wire g2_ts_tseq_w = (ltssm_state == 5'd2); // ST_POLL_RXEQ
    wire g2_ts_ts1_w  = (ltssm_state == 5'd3) || (ltssm_state == 5'd7); // POLL_ACTIVE / REC_ACTIVE
    wire g2_ts_ts2_w  = (ltssm_state == 5'd4) || (ltssm_state == 5'd8) || (ltssm_state == 5'd14);

    // -------------------------------------------------------------------------
    // Gen 1 link-side datapath (4 symbols @ 125 MHz).
    // -------------------------------------------------------------------------
    logic [31:0] raw_data_w, scr_data_w, pipe_data_w;
    logic [3:0]  raw_ctrl_w, scr_ctrl_w, pipe_ctrl_w;
    logic        raw_first_w, raw_last_w, pipe_valid_w, pipe_first_w, pipe_last_w;
    logic        tx_scrambler_clear_w, tx_scrambler_ce_w;
    logic        skp_s_ready_w;
    logic        dec_error_w;
    logic        dec_valid_w;
    logic        rx_skp_valid_w;
    logic [31:0] rx_skp_data_w;
    logic [3:0]  rx_skp_ctrl_w;
    logic        rx_fifo_full_w, rx_fifo_rd_valid_w, rx_fifo_rd_empty_w;
    logic [35:0] rx_fifo_rd_data_w;
    logic [7:0]  rx_err_bin_q, rx_err_gray_q;
    (* ASYNC_REG = "TRUE" *) logic [7:0] rx_err_gray_sync1_q, rx_err_gray_sync2_q;
    (* keep = "true" *) logic [15:0] rx_error_count_q;
    logic [7:0]  rx_err_bin_next_w, rx_err_bin_sync_w, rx_err_delta_w, rx_err_bin_last_q;
    logic        align_valid_w, align_valid_q;
    logic [31:0] align_data_w, align_data_q;
    logic [3:0]  align_ctrl_w, align_ctrl_q;
    logic [31:0] desc_data_w, desc_data_q;
    logic [3:0]  desc_ctrl_w, desc_ctrl_q;
    logic        desc_valid_q;
    logic        frame_valid_w;
    logic [31:0] frame_data_w;
    logic [3:0]  frame_ctrl_w;

    // -------------------------------------------------------------------------
    // GTXE2 Dual-Speed SerDes wrapper.
    // -------------------------------------------------------------------------
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ltssm_state_prev_q <= 5'd0;
            vio_reinit_d_q     <= 1'b0;
            vio_drp_go_d_q     <= 1'b0;
            dbg_drp_do_q       <= 16'd0;
            dbg_drp_cnt_q      <= 8'd0;
        end else begin
            ltssm_state_prev_q <= ltssm_state;
            vio_reinit_d_q     <= dbg_ctrl[1];
            vio_drp_go_d_q     <= dbg_ctrl[5];
            if (dbg_drp_rdy_w) begin
                dbg_drp_do_q  <= dbg_drp_do_w;
                dbg_drp_cnt_q <= dbg_drp_cnt_q + 8'd1;
            end
        end
    end
    assign vio_disconnect_w   = dbg_ctrl[0];
    assign vio_reinit_pulse_w = dbg_ctrl[1] & ~vio_reinit_d_q;
    assign vio_drp_en_w       = dbg_ctrl[5] & ~vio_drp_go_d_q;
    assign rx_reinit_w        = ((ltssm_state == 5'd0) && (ltssm_state_prev_q != 5'd0)) ||
                                vio_reinit_pulse_w;

    // Synchronize mode selects in their destination domains, including raw echo.
    (* ASYNC_REG = "TRUE" *) logic g2_tx_sel_s1_q, g2_tx_sel_s2_q;
    (* ASYNC_REG = "TRUE" *) logic lb_tx_s1_q, lb_tx_s2_q, lb_rx_s1_q, lb_rx_s2_q;
    always_ff @(posedge tx_clk) begin
        if (tx_path_rst) begin
            g2_tx_sel_s1_q <= 1'b0;
            g2_tx_sel_s2_q <= 1'b0;
        end else begin
            g2_tx_sel_s1_q <= gen2_active_w;
            g2_tx_sel_s2_q <= g2_tx_sel_s1_q;
        end
    end

    always_ff @(posedge tx_clk) begin
        lb_tx_s1_q <= !tx_path_rst && loopback;
        lb_tx_s2_q <= !tx_path_rst && lb_tx_s1_q;
    end
    always_ff @(posedge rx_clk) begin
        lb_rx_s1_q <= !rx_path_rst && loopback;
        lb_rx_s2_q <= !rx_path_rst && lb_rx_s1_q;
    end

    assign tx_code_mux_w = lb_tx_s2_q     ? lb_code_q    :
                           g2_tx_sel_s2_q ? g2_tx_code_w : g1_tx_code_w;

    usb3_gtx10g_serdes #(
        .USE_FABRIC_REFCLK (USE_FABRIC_REFCLK),
        .USE_NORTH_REFCLK  (USE_NORTH_REFCLK),
        .RXCDR_CFG_GEN1    (RXCDR_CFG_GEN1),
        .RXCDR_CFG_GEN2    (RXCDR_CFG_GEN2),
        .ENABLE_DFE_GEN2   (ENABLE_DFE_GEN2)
    ) u_gt (
        .sys_clk        (sys_clk),
        .rst            (sys_rst),
        .refclk_p       (refclk_p),
        .refclk_n       (refclk_n),
        .refclk_fabric  (refclk_fabric),
        .oob_clk        (oob_clk),
        .rate_10g       (gen2_active_w),
        .rx_eq_training (g2_ts_tseq_w),
        .tx_polarity    (tx_polarity),
        .rx_polarity    (rx_polarity ^ ltssm_rx_polarity),
        .rx_align       (ltssm_serdes_rx_align & ~gen2_active_w),
        .tx_elecidle    (lfps_tx_idle_eff),
        .tx_lfps        (lfps_tx_eff),
        .tx_pattern     (lfps_tx_pat_eff),
        .tx_code        (tx_code_mux_w),
        .rx_code        (rx_code_w),
        .rx_elecidle    (rx_elecidle_raw),
        .rx_reinit      (rx_reinit_w),
        .dbg_disconnect (vio_disconnect_w),
        .dbg_rxcdr_hold (dbg_ctrl[4]),
        .dbg_cdr_ovrd   (dbg_ctrl[2]),
        .dbg_dfe_en     (dbg_ctrl[3]),
        .dbg_drp_en     (vio_drp_en_w),
        .dbg_drp_we     (dbg_ctrl[6]),
        .dbg_drp_addr   (dbg_ctrl[15:7]),
        .dbg_drp_di     (dbg_ctrl[31:16]),
        .dbg_drp_do     (dbg_drp_do_w),
        .dbg_drp_rdy    (dbg_drp_rdy_w),
        .tx_p           (tx_p),
        .tx_n           (tx_n),
        .rx_p           (rx_p),
        .rx_n           (rx_n),
        .tx_clk         (tx_clk),
        .rx_clk         (rx_clk),
        .pll_lock       (pll_lock),
        .tx_init_done   (tx_init_done),
        .rx_init_done   (rx_init_done),
        .phy_ready      (gt_phy_ready),
        .rx_realign     (rx_realign_raw),
        .rx_bufstatus   (rx_bufstatus_raw),
        .rx_cdrlock     (rx_cdrlock_raw)
    );

    // Loopback slave 80-bit raw echo FIFO.
    usb3_async_fifo #(
        .DATA_WIDTH (80),
        .ADDR_WIDTH (4)
    ) u_loopback_fifo (
        .wr_clk   (rx_clk),
        .wr_rst   (rx_path_rst),
        .wr_en    (lb_rx_s2_q),
        .wr_data  (rx_code_w),
        .wr_full  (lb_wr_full_w),
        .rd_clk   (tx_clk),
        .rd_rst   (tx_path_rst),
        .rd_en    (~lb_rd_empty_w),
        .rd_data  (lb_rd_data_w),
        .rd_valid (lb_rd_valid_w),
        .rd_empty (lb_rd_empty_w)
    );

    always_ff @(posedge tx_clk) begin
        if (tx_path_rst) lb_code_q <= 80'd0;
        else if (lb_rd_valid_w) lb_code_q <= lb_rd_data_w;
    end

    // Reset synchronizers for transceiver clock domains (local pipeline flops
    // per domain break high-fanout synchronous reset routing).
    logic tx_path_rst_raw_w, rx_path_rst_raw_w;
    (* max_fanout = 64 *) logic tx_path_rst_g1_q, tx_path_rst_g2_q;
    (* max_fanout = 64 *) logic rx_path_rst_g1_q, rx_path_rst_g2_q;

    usb3_reset_sync u_tx_path_rst (
        .clk        (tx_clk),
        .pll_locked (~sys_rst & tx_init_done),
        .rst        (tx_path_rst_raw_w)
    );

    usb3_reset_sync u_rx_path_rst (
        .clk        (rx_clk),
        .pll_locked (~sys_rst & rx_init_done),
        .rst        (rx_path_rst_raw_w)
    );

    always_ff @(posedge tx_clk) begin
        tx_path_rst_g1_q <= tx_path_rst_raw_w;
        tx_path_rst_g2_q <= tx_path_rst_raw_w;
    end
    always_ff @(posedge rx_clk) begin
        rx_path_rst_g1_q <= rx_path_rst_raw_w;
        rx_path_rst_g2_q <= rx_path_rst_raw_w;
    end
    assign tx_path_rst = tx_path_rst_g1_q;
    assign rx_path_rst = rx_path_rst_g1_q;

    assign phy_ready   = gt_phy_ready;
    assign gen2_active = gen2_active_w;

    // -------------------------------------------------------------------------
    // LFPS TX/RX, RX idle filter, and SSP Polling (SCD1/SCD2 + LBPM).
    // -------------------------------------------------------------------------
    usb3_lfps_tx u_lfps_tx (
        .clk         (sys_clk),
        .rst         (sys_rst),
        .enable      (lfps_tx_polling),
        .exit_active (lfps_tx_exit),
        .idle_req    (ltssm_lfps_tx_idle),
        .tx_lfps     (lfps_tx_g1),
        .tx_idle     (lfps_tx_idle_g1),
        .tx_pattern  (lfps_tx_pattern_g1),
        .tx_count    (lfps_tx_count)
    );

    usb3_rx_idle_filter u_rx_idle_filter (
        .clk         (sys_clk),
        .rst         (sys_rst),
        .rx_elecidle (rx_elecidle_raw),
        .rx_idle     (rx_idle_filtered)
    );

    assign rx_errors_eff_sys = gen2_active_w ? rx_errors_g2_sys : rx_errors_g1_sys;

    usb3_lfps_rx u_lfps_rx (
        .clk        (sys_clk),
        .rst        (sys_rst),
        .rx_idle    (rx_idle_filtered),
        .rx_errors  (rx_errors_eff_sys),
        .rx_polling (lfps_rx_polling),
        .rx_u1_exit (lfps_rx_u1_exit),
        .rx_u2_exit (lfps_rx_u2_exit),
        .rx_ping    (lfps_rx_ping),
        .rx_reset   (lfps_rx_reset)
    );

    usb3_ssp_polling #(
        .SYS_CLK_HZ   (125_000_000),
        .TIMER_SCALE  (TIMER_SCALE),
        .GEN2_CAPABLE (GEN2_CAPABLE)
    ) u_ssp_polling (
        .clk         (sys_clk),
        .rst         (sys_rst),
        .start       (ssp_polling_w),
        .rx_idle     (rx_idle_filtered),
        .tx_active   (ssp_tx_active_w),
        .tx_lfps     (ssp_tx_lfps_w),
        .done        (ssp_done_w),
        .ss_fallback (ssp_fallback_w),
        .fail        (ssp_fail_w),
        .gen2        (ssp_gen2_w),
        .state       (ssp_state_w)
    );

    // -------------------------------------------------------------------------
    // Gen 2x1 128b/132b PIPE (parallel to Gen 1 PIPE).
    // -------------------------------------------------------------------------
    wire g2_stream_active_w;
    usb3_gen2_pipe #(
        .DW        (80),
        .WIDE_BULK (WIDE_BULK),
        .EARLY_BULK_IN (EARLY_BULK_IN),
        .TSEQ_SETS (TSEQ_SETS_GEN2),
        .TS_SETS   (16)
    ) u_gen2_pipe (
        .sys_clk             (sys_clk),
        .sys_rst             (sys_rst),
        .tx_clk              (tx_clk),
        .tx_rst              (tx_path_rst_g2_q),
        .rx_clk              (rx_clk),
        .rx_rst              (rx_path_rst_g2_q),
        .gen2_active         (gen2_active_w),
        .ts_tx_tseq          (g2_ts_tseq_w),
        .ts_tx_ts1           (g2_ts_ts1_w),
        .ts_tx_ts2           (g2_ts_ts2_w),
        .ts_tx_ts2_reset     (ts_tx_ts2_reset_w),
        .ts_tx_ts2_loopback  (ts_tx_ts2_loopback_w),
        .idle_handshake      (idle_handshake),
        .tx_ready            (ltssm_tx_ready),
        .rx_ready            (ltssm_rx_ready),
        .ts_tx_done          (g2_ts_tx_done_w),
        .ts_rx_ts1           (g2_ts_rx_ts1_w),
        .ts_rx_ts2           (g2_ts_rx_ts2_w),
        .ts_rx_ts2_link_cfg  (g2_ts_rx_cfg_w),
        .idle_handshake_done (g2_idle_hs_done_w),
        .rx_aligned_sys      (g2_rx_aligned_w),
        .rx_locked_sys       (g2_rx_locked_w),
        .rx_stream_active_sys(g2_stream_active_w),
        .rx_errors_sys       (rx_errors_g2_sys),
        .link_tx_valid       (tx_valid),
        .link_tx_ready       (g2_link_tx_ready_w),
        .link_tx_data        (tx_data),
        .link_tx_hi_valid    (tx_hi_valid && gen2_active_w),
        .link_tx_hi_data     (tx_hi_data),
        .link_tx_quad_valid  (tx_quad_valid && gen2_active_w),
        .link_tx_quad_data   (tx_quad_data),
        .link_tx_ctrl        (tx_ctrl),
        .link_tx_lc_valid    (tx_lc_valid),
        .link_tx_lc_ready    (tx_lc_ready),
        .link_tx_lc_data     (tx_lc_data),
        .link_rx_valid       (g2_link_rx_valid_w),
        .link_rx_data        (g2_link_rx_data_w),
        .link_rx_hi_valid    (rx_hi_valid),
        .link_rx_hi_data     (rx_hi_data),
        .link_rx_ctrl        (g2_link_rx_ctrl_w),
        .link_lc_valid       (rx_lc_valid),
        .link_lc_ready       (rx_lc_ready),
        .link_lc_data        (rx_lc_data),
        .raw_tx_valid        (g2_tx_valid_w),
        .raw_tx_data         (g2_tx_code_w),
        .raw_rx_valid        (1'b1),
        .raw_rx_data         (rx_code_w),
        .dbg_rx_blk_cnt      (g2_dbg_blk_cnt_w),
        .dbg_rx_hdr_err_cnt  (g2_dbg_herr_cnt_w),
        .dbg_rx_frm_err_cnt  (g2_dbg_ferr_cnt_w)
    );

    // -------------------------------------------------------------------------
    // Gen 1 training sequence generator/detector & dual-speed LTSSM.
    // -------------------------------------------------------------------------
    usb3_gen1_training80 #(
        .TSEQ_SETS (TSEQ_SETS_GEN1)
    ) u_ts_gen (
        .clk            (sys_clk),
        .rst            (sys_rst),
        .start_tseq     (ts_start_tseq & ~gen2_active_w),
        .start_ts1      (ts_start_ts1  & ~gen2_active_w),
        .start_ts2      (ts_start_ts2  & ~gen2_active_w),
        .abort          (ts_abort | gen2_active_w),
        .ts2_reset      (ts_tx_ts2_reset_w),
        .ts2_loopback   (ts_tx_ts2_loopback_w),
        .ts2_scrambling (ts_tx_ts2_scrambling_w),
        .tx_ready       (skp_s_ready_w),
        .valid          (ts_valid_g1),
        .data           (ts_data_g1),
        .ctrl           (ts_ctrl_g1),
        .first          (ts_first_g1),
        .last           (ts_last_g1),
        .done           (ts_done_g1),
        .active         (ts_active_g1)
    );

    usb3_ts_detect u_ts_detect (
        .clk             (sys_clk),
        .rst             (sys_rst),
        .valid           (align_valid_q & ~gen2_active_w),
        .data            (align_data_q),
        .ctrl            (align_ctrl_q),
        .rx_ts1          (ts_rx_ts1_g1),
        .rx_ts1_inv      (ts_rx_ts1_inv_g1),
        .rx_ts2          (ts_rx_ts2_g1),
        .rx_ts2_link_cfg (ts_rx_ts2_cfg_g1)
    );

    // VIO-only lab commands: single local Recovery on a rising command;
    // compare baseline vs bounded TS2 retry. Production stub drives zero. The
    // low 16 bits must be zero so these commands cannot issue a DRP access.
    wire lab_recovery_w = (dbg_ctrl == 32'he5010000) || (dbg_ctrl == 32'he5020000);
    logic lab_recovery_d, rec_short_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            lab_recovery_d <= 1'b0;
            rec_short_q <= 1'b0;
        end else begin
            lab_recovery_d <= lab_recovery_w;
            if (u0) rec_short_q <= (dbg_ctrl == 32'he5010000);
        end
    end
    wire lab_recovery_pulse = u0 && gen2_active_w && lab_recovery_w && !lab_recovery_d;

    usb3_ltssm #(
        .SYS_CLK_HZ   (125_000_000),
        .TIMER_SCALE  (TIMER_SCALE),
        .GEN2_CAPABLE (GEN2_CAPABLE)
    ) u_ltssm (
        .clk                   (sys_clk),
        .rst                   (sys_rst | vio_disconnect_w),
        .lfps_tx_count         (lfps_tx_count),
        .lfps_rx_polling       (lfps_rx_polling),
        .lfps_rx_u1_exit       (lfps_rx_u1_exit),
        .lfps_rx_u2_exit       (lfps_rx_u2_exit),
        .rx_idle               (rx_idle_filtered),
        .lfps_rx_ping          (lfps_rx_ping),
        .lfps_rx_reset         (lfps_rx_reset),
        .lfps_tx_burst         (lfps_tx_eff),
        .ts_active             (ts_active_eff),
        .ts_tx_done            (ts_tx_done_eff),
        .ts_rx_ts1             (ts_rx_ts1_eff),
        .ts_rx_ts1_inv         (ts_rx_ts1_inv_eff),
        .ts_rx_ts2             (ts_rx_ts2_eff),
        .ts_rx_ts2_link_cfg    (ts_rx_cfg_eff),
        .idle_handshake_done   (idle_hs_done_eff),
        .phy_ready             (gt_phy_ready & ~rx_reinit_w),
        .ssp_done              (ssp_done_w),
        .ssp_fallback          (ssp_fallback_w),
        .ssp_fail              (ssp_fail_w),
        .ssp_gen2              (ssp_gen2_w),
        .directed_recovery     (directed_recovery || lab_recovery_pulse),
        .rec_ts2_retry         (!rec_short_q),
        .rx_stream_active      (g2_stream_active_w),
        .link_activity         (link_activity),
        .lgo_u1                (lgo_u1),
        .lgo_u2                (lgo_u2),
        .lgo_u3                (lgo_u3),
        .lpma                  (lpma),
        .tx_pending            (tx_pending),
        .u2_timeout            (u2_timeout),
        .directed_loopback     (directed_loopback),
        .loopback_capable      (loopback_capable),
        .remote_wakeup_req     (remote_wakeup_req),
        .lfps_tx_polling       (lfps_tx_polling),
        .lfps_tx_exit          (lfps_tx_exit),
        .lfps_tx_idle          (ltssm_lfps_tx_idle),
        .serdes_rx_align       (ltssm_serdes_rx_align),
        .ts_tx_tseq            (ts_tx_tseq),
        .ts_abort              (ts_abort),
        .ts_start_tseq         (ts_start_tseq),
        .ts_start_ts1          (ts_start_ts1),
        .ts_start_ts2          (ts_start_ts2),
        .ts_tx_ts2_reset       (ts_tx_ts2_reset_w),
        .ts_tx_ts2_loopback    (ts_tx_ts2_loopback_w),
        .ts_tx_ts2_scrambling  (ts_tx_ts2_scrambling_w),
        .idle_handshake        (idle_handshake),
        .tx_ready              (ltssm_tx_ready),
        .rx_ready              (ltssm_rx_ready),
        .u0                    (u0),
        .recovery              (recovery),
        .polling_idle          (polling_idle),
        .ess_inactive          (ess_inactive),
        .hot_reset             (hot_reset),
        .loopback              (loopback),
        .compliance            (compliance),
        .warm_reset            (warm_reset),
        .compliance_ping_count (compliance_ping_count),
        .u1                    (u1),
        .u2                    (u2),
        .u3                    (u3),
        .rx_polarity           (ltssm_rx_polarity),
        .link_reset            (link_reset),
        .ssp_polling           (ssp_polling_w),
        .gen2_active           (gen2_active_w),
        .rx_keep               (),
        .state                 (ltssm_state)
    );

    // -------------------------------------------------------------------------
    // Gen 1 TX: scramble four symbols per sys_clk before packing for the GT.
    // -------------------------------------------------------------------------
    assign tx_scrambler_clear_w = ~(ltssm_tx_ready | idle_handshake) | ts_active_g1 | gen2_active_w;

    always_comb begin
        if (ltssm_tx_ready && tx_valid && !gen2_active_w) begin
            raw_data_w  = tx_data;
            raw_ctrl_w  = tx_ctrl;
            raw_first_w = tx_first;
            raw_last_w  = tx_last;
        end else begin
            raw_data_w  = 32'h0000_0000;
            raw_ctrl_w  = 4'b0000;
            raw_first_w = 1'b0;
            raw_last_w  = 1'b0;
        end
    end

    usb3_scrambler #(
        .INIT_STATE (16'h7DBD)
    ) u_tx_scrambler (
        .clk      (sys_clk),
        .rst      (sys_rst),
        .clear    (tx_scrambler_clear_w),
        .ce       (tx_scrambler_ce_w),
        .enable   (1'b1),
        .data_in  (raw_data_w),
        .ctrl_in  (raw_ctrl_w),
        .data_out (scr_data_w),
        .ctrl_out (scr_ctrl_w)
    );

    assign tx_scrambler_ce_w = ~ts_active_g1 & skp_s_ready_w & ~gen2_active_w;

    always_comb begin
        if (compliance) begin
            pipe_valid_w = 1'b1;
            pipe_data_w  = compliance_ping_count[0] ? 32'hBCBC_BCBC : 32'h4A4A_4A4A;
            pipe_ctrl_w  = compliance_ping_count[0] ? 4'b1111 : 4'b0000;
            pipe_first_w = 1'b0;
            pipe_last_w  = 1'b0;
        end else if (ts_active_g1) begin
            pipe_valid_w = ts_valid_g1;
            pipe_data_w  = ts_data_g1;
            pipe_ctrl_w  = ts_ctrl_g1;
            pipe_first_w = ts_first_g1;
            pipe_last_w  = ts_last_g1;
        end else begin
            pipe_valid_w = 1'b1;
            pipe_data_w  = scr_data_w;
            pipe_ctrl_w  = scr_ctrl_w;
            pipe_first_w = (ltssm_tx_ready && tx_valid) ? tx_first : 1'b0;
            pipe_last_w  = (ltssm_tx_ready && tx_valid) ? tx_last  : 1'b0;
        end
    end

    assign tx_ready = gen2_active_w ? (ltssm_tx_ready & g2_link_tx_ready_w) :
                                      (ltssm_tx_ready & ~ts_active_g1 & skp_s_ready_w);

    // Stop both sides of each Gen 1 FIFO during Gen 2 and GT re-lock.
    // TX and RX resets are independent: an RX-only reinit must not stop TX.
    wire g1_tx_sys_rst = sys_rst || gen2_active_w || !tx_init_done;
    wire g1_rx_sys_rst = sys_rst || gen2_active_w || !rx_init_done;
    wire g1_tx_rst, g1_rx_rst;
    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) u_g1_tx_reset (
        .clk(tx_clk), .pll_locked(!g1_tx_sys_rst), .rst(g1_tx_rst));
    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) u_g1_rx_reset (
        .clk(rx_clk), .pll_locked(!g1_rx_sys_rst), .rst(g1_rx_rst));
    usb3_gen1_tx80 u_g1_tx (
        .sys_clk(sys_clk), .sys_rst(g1_tx_sys_rst),
        .tx_clk(tx_clk), .tx_rst(g1_tx_rst || tx_path_rst),
        .tseq(ts_tx_tseq && ts_active_g1),
        .enable_skp(!ts_tx_tseq && !compliance),
        .s_valid(pipe_valid_w), .s_ready(skp_s_ready_w),
        .s_data(pipe_data_w), .s_ctrl(pipe_ctrl_w),
        .s_first(pipe_first_w), .s_last(pipe_last_w),
        .tx_code(g1_tx_code_w)
    );
    wire [35:0] rx_debug_word;
    usb3_gen1_rx80 u_g1_rx (
        .sys_clk(sys_clk), .sys_rst(g1_rx_sys_rst),
        .rx_clk(rx_clk), .rx_rst(g1_rx_rst || rx_path_rst),
        .rx_code(rx_code_w), .dec_valid(dec_valid_w), .dec_error(dec_error_w),
        .packed_valid(rx_skp_valid_w), .packed_low(rx_debug_word),
        .fifo_full(rx_fifo_full_w), .fifo_empty(rx_fifo_rd_empty_w),
        .m_valid(rx_fifo_rd_valid_w), .m_word(rx_fifo_rd_data_w)
    );
    assign {rx_skp_ctrl_w, rx_skp_data_w} = rx_debug_word;

    // 8b/10b decode-error counter & Warm Reset error activity level (Gen 1).
    assign rx_err_bin_next_w = rx_err_bin_q + ((dec_valid_w && dec_error_w) ? 8'd1 : 8'd0);

    always_ff @(posedge rx_clk) begin
        if (rx_path_rst) begin
            rx_err_bin_q  <= 8'd0;
            rx_err_gray_q <= 8'd0;
            rx_err_hold_q <= 5'd0;
        end else begin
            rx_err_bin_q  <= rx_err_bin_next_w;
            rx_err_gray_q <= rx_err_bin_next_w ^ (rx_err_bin_next_w >> 1);
            if (dec_valid_w && dec_error_w) rx_err_hold_q <= 5'd16;
            else if (rx_err_hold_q != 5'd0) rx_err_hold_q <= rx_err_hold_q - 5'd1;
        end
    end
    assign rx_errors_rx = (rx_err_hold_q != 5'd0);

    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            rx_err_gray_sync1_q <= 8'd0;
            rx_err_gray_sync2_q <= 8'd0;
            rx_err_bin_last_q   <= 8'd0;
            rx_error_count_q    <= 16'd0;
            rx_errors_sync1_q   <= 1'b0;
            rx_errors_sync2_q   <= 1'b0;
        end else begin
            rx_err_gray_sync1_q <= rx_err_gray_q;
            rx_err_gray_sync2_q <= rx_err_gray_sync1_q;
            rx_err_bin_last_q   <= rx_err_bin_sync_w;
            rx_error_count_q    <= rx_error_count_q + {8'd0, rx_err_delta_w};
            rx_errors_sync1_q   <= rx_errors_rx;
            rx_errors_sync2_q   <= rx_errors_sync1_q;
        end
    end

    assign rx_err_bin_sync_w = gray2bin8(rx_err_gray_sync2_q);
    assign rx_err_delta_w    = rx_err_bin_sync_w - rx_err_bin_last_q;
    assign rx_error_count    = rx_error_count_q;
    assign rx_errors_g1_sys  = rx_errors_sync2_q;

    usb3_word_aligner u_word_aligner (
        .clk       (sys_clk),
        .rst       (sys_rst),
        .enable    (~gen2_active_w),
        .in_valid  (rx_fifo_rd_valid_w & ~gen2_active_w),
        .in_data   (rx_fifo_rd_data_w[31:0]),
        .in_ctrl   (rx_fifo_rd_data_w[35:32]),
        .out_valid (align_valid_w),
        .out_data  (align_data_w),
        .out_ctrl  (align_ctrl_w)
    );

    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            align_valid_q <= 1'b0;
            align_data_q  <= 32'd0;
            align_ctrl_q  <= 4'd0;
        end else begin
            align_valid_q <= align_valid_w;
            align_data_q  <= align_data_w;
            align_ctrl_q  <= align_ctrl_w;
        end
    end

    usb3_scrambler #(
        .INIT_STATE (16'hFFFF)
    ) u_rx_descrambler (
        .clk      (sys_clk),
        .rst      (sys_rst),
        .clear    (1'b0),
        .ce       (align_valid_q),
        .enable   (1'b1),
        .data_in  (align_data_q),
        .ctrl_in  (align_ctrl_q),
        .data_out (desc_data_w),
        .ctrl_out (desc_ctrl_w)
    );

    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            desc_valid_q <= 1'b0;
            desc_data_q  <= 32'd0;
            desc_ctrl_q  <= 4'd0;
        end else begin
            desc_valid_q <= align_valid_q;
            desc_data_q  <= desc_data_w;
            desc_ctrl_q  <= desc_ctrl_w;
        end
    end

    usb3_word_aligner #(
        .FRAMING (1'b1)
    ) u_frame_aligner (
        .clk       (sys_clk),
        .rst       (sys_rst),
        .enable    ((ltssm_rx_ready | idle_handshake) & ~gen2_active_w),
        .in_valid  (desc_valid_q),
        .in_data   (desc_data_q),
        .in_ctrl   (desc_ctrl_q),
        .out_valid (frame_valid_w),
        .out_data  (frame_data_w),
        .out_ctrl  (frame_ctrl_w)
    );

    usb3_idle_handshake u_idle_handshake (
        .clk          (sys_clk),
        .rst          (sys_rst),
        .enable       (idle_handshake & ~gen2_active_w),
        .rx_valid     (desc_valid_q),
        .rx_data      (desc_data_q),
        .rx_ctrl      (desc_ctrl_q),
        .tx_idle_sent (idle_handshake & ~ts_active_g1 & skp_s_ready_w & ~gen2_active_w),
        .done         (idle_hs_done_g1)
    );

    // Mux Link Layer RX between Gen 2 and Gen 1 paths.
    assign rx_valid = gen2_active_w ? g2_link_rx_valid_w : (frame_valid_w & ltssm_rx_ready);
    assign rx_data  = gen2_active_w ? g2_link_rx_data_w  : frame_data_w;
    assign rx_ctrl  = gen2_active_w ? g2_link_rx_ctrl_w  : frame_ctrl_w;

    // -------------------------------------------------------------------------
    // Debug probe buses and clock counters.
    // -------------------------------------------------------------------------
    assign dbg_phy[0]     = pll_lock;
    assign dbg_phy[1]     = gt_phy_ready;
    assign dbg_phy[2]     = tx_init_done;
    assign dbg_phy[3]     = rx_init_done;
    assign dbg_phy[4]     = tx_path_rst;
    assign dbg_phy[5]     = rx_path_rst;
    assign dbg_phy[6]     = rx_elecidle_raw;
    assign dbg_phy[7]     = rx_idle_filtered;
    assign dbg_phy[8]     = lfps_rx_polling;
    assign dbg_phy[9]     = gen2_active_w;
    assign dbg_phy[10]    = g2_rx_aligned_w;
    assign dbg_phy[11]    = g2_rx_locked_w;
    assign dbg_phy[12]    = lfps_rx_reset;
    assign dbg_phy[13]    = lfps_tx_polling;
    assign dbg_phy[14]    = lfps_tx_idle_eff;
    assign dbg_phy[15]    = ssp_tx_active_w;
    assign dbg_phy[19:16] = ssp_state_w;
    assign dbg_phy[20]    = ts_rx_ts1_eff;
    assign dbg_phy[21]    = ts_rx_ts2_eff;
    assign dbg_phy[22]    = ts_tx_done_eff;
    assign dbg_phy[23]    = ssp_done_w;
    assign dbg_phy[24]    = ssp_fallback_w;
    assign dbg_phy[25]    = ltssm_tx_ready;
    assign dbg_phy[26]    = ltssm_rx_ready;
    assign dbg_phy[27]    = idle_handshake;
    assign dbg_phy[28]    = idle_hs_done_eff;
    assign dbg_phy[29]    = u0;
    assign dbg_phy[30]    = recovery;
    assign dbg_phy[31]    = polling_idle;
    assign dbg_phy[32]    = ess_inactive;
    assign dbg_phy[33]    = hot_reset;
    assign dbg_phy[34]    = loopback;
    assign dbg_phy[35]    = compliance;
    assign dbg_phy[36]    = warm_reset;
    assign dbg_phy[37]    = link_reset;
    assign dbg_phy[38]    = ltssm_rx_polarity;
    assign dbg_phy[39]    = rx_fifo_full_w;
    assign dbg_phy[40]    = rx_fifo_rd_valid_w;
    assign dbg_phy[41]    = rx_fifo_rd_empty_w;
    assign dbg_phy[42]    = rx_errors_eff_sys;
    assign dbg_phy[43]    = rx_realign_s2_q;
    assign dbg_phy[46:44] = rx_bufstatus_s2_q;
    assign dbg_phy[47]    = rx_cdrlock_s2_q;
    assign dbg_phy[63:48] = gen2_active_w ? g2_dbg_blk_cnt_w : lfps_tx_count;

    assign dbg_clk_cnt = {rx_cyc_cnt_q, tx_cyc_cnt_q};
    assign dbg_stat    = {gt_phy_ready, gen2_active_w, u0, ltssm_state,
                          dbg_drp_cnt_q, dbg_drp_do_q};

    wire [7:0] tx_cyc_next_w = tx_cyc_bin_q + 8'd1;
    wire [7:0] rx_cyc_next_w = rx_cyc_bin_q + 8'd1;
    always_ff @(posedge tx_clk) begin
        if (tx_path_rst) begin
            tx_cyc_bin_q  <= 8'd0;
            tx_cyc_gray_q <= 8'd0;
        end else begin
            tx_cyc_bin_q  <= tx_cyc_next_w;
            tx_cyc_gray_q <= tx_cyc_next_w ^ (tx_cyc_next_w >> 1);
        end
    end
    always_ff @(posedge rx_clk) begin
        if (rx_path_rst) begin
            rx_cyc_bin_q  <= 8'd0;
            rx_cyc_gray_q <= 8'd0;
        end else begin
            rx_cyc_bin_q  <= rx_cyc_next_w;
            rx_cyc_gray_q <= rx_cyc_next_w ^ (rx_cyc_next_w >> 1);
        end
    end
    wire [7:0] tx_cyc_sync_w = gray2bin8(tx_cyc_gray_s2_q);
    wire [7:0] rx_cyc_sync_w = gray2bin8(rx_cyc_gray_s2_q);
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            rx_realign_s1_q   <= 1'b0; rx_realign_s2_q   <= 1'b0;
            rx_bufstatus_s1_q <= 3'd0; rx_bufstatus_s2_q <= 3'd0;
            rx_cdrlock_s1_q   <= 1'b0; rx_cdrlock_s2_q   <= 1'b0;
            tx_cyc_gray_s1_q  <= 8'd0; tx_cyc_gray_s2_q  <= 8'd0;
            rx_cyc_gray_s1_q  <= 8'd0; rx_cyc_gray_s2_q  <= 8'd0;
            tx_cyc_last_q     <= 8'd0; rx_cyc_last_q     <= 8'd0;
            tx_cyc_cnt_q      <= 11'd0; rx_cyc_cnt_q     <= 11'd0;
        end else begin
            rx_realign_s1_q   <= rx_realign_raw;   rx_realign_s2_q   <= rx_realign_s1_q;
            rx_bufstatus_s1_q <= rx_bufstatus_raw; rx_bufstatus_s2_q <= rx_bufstatus_s1_q;
            rx_cdrlock_s1_q   <= rx_cdrlock_raw;   rx_cdrlock_s2_q   <= rx_cdrlock_s1_q;
            tx_cyc_gray_s1_q  <= tx_cyc_gray_q;    tx_cyc_gray_s2_q  <= tx_cyc_gray_s1_q;
            rx_cyc_gray_s1_q  <= rx_cyc_gray_q;    rx_cyc_gray_s2_q  <= rx_cyc_gray_s1_q;
            tx_cyc_last_q     <= tx_cyc_sync_w;
            rx_cyc_last_q     <= rx_cyc_sync_w;
            tx_cyc_cnt_q      <= tx_cyc_cnt_q + {3'd0, tx_cyc_sync_w - tx_cyc_last_q};
            rx_cyc_cnt_q      <= rx_cyc_cnt_q + {3'd0, rx_cyc_sync_w - rx_cyc_last_q};
        end
    end

    usb3_ila_rx u_ila_rx_debug (
        .clk      (rx_clk),
        .rx_code  (rx_code_w[19:0]),
        .rx_flags ({rx_err_bin_q, 1'b0, rx_errors_rx, rx_fifo_full_w,
                    rx_skp_valid_w, dec_valid_w, dec_error_w,
                    g2_tx_valid_w, rx_path_rst, 1'b0}),
        .rx_word  ({rx_skp_ctrl_w, rx_skp_data_w})
    );

endmodule

// The last 16 symbols of every TSEQ are D10.2. Represent this fixed tail
// by a tag on word 3 rather than spending four sys_clk cycles on it. This
// keeps even the longest SKP-free training burst ahead of a faster GT.
module usb3_gen1_training80 #(parameter int TSEQ_SETS = 65536) (
    input wire clk, rst, start_tseq, start_ts1, start_ts2, abort,
    input wire ts2_reset, ts2_loopback, ts2_scrambling, tx_ready,
    output wire valid, first, last, done, active,
    output wire [31:0] data,
    output wire [3:0] ctrl
);
    import usb3_pkg::*;
    logic tseq_q;
    logic [17:0] pos_q;
    wire ts_valid, ts_first, ts_last, ts_done, ts_active;
    wire [31:0] ts_data;
    wire [3:0] ts_ctrl;
    wire final_word = pos_q == 4*TSEQ_SETS-1;
    always_ff @(posedge clk) begin
        if (rst || abort) begin
            tseq_q <= 0;
            pos_q <= 0;
        end else if (start_tseq && !active) begin
            tseq_q <= 1;
            pos_q <= 0;
        end else if (tseq_q && tx_ready) begin
            pos_q <= pos_q + 1'b1;
            if (final_word) tseq_q <= 0;
        end
    end
    // The LTSSM may assert start_ts1 on the final accepted TSEQ word.
    usb3_ts_gen u_ts (
        .clk(clk), .rst(rst), .abort(abort), .start_tseq(1'b0),
        .start_ts1(start_ts1), .start_ts2(start_ts2), .tx_ready(tx_ready),
        .ts2_reset(ts2_reset), .ts2_loopback(ts2_loopback), .ts2_scrambling(ts2_scrambling),
        .valid(ts_valid), .first(ts_first), .last(ts_last), .done(ts_done),
        .active(ts_active), .data(ts_data), .ctrl(ts_ctrl)
    );
    assign active = tseq_q || ts_active;
    assign valid = tseq_q || ts_valid;
    assign first = tseq_q ? pos_q == 0 : ts_first;
    assign last = tseq_q ? final_word : ts_last;
    assign done = tseq_q ? final_word && tx_ready : ts_done;
    assign ctrl = tseq_q ? {3'b0,pos_q[1:0]==0} : ts_ctrl;
    assign data = !tseq_q ? ts_data : pos_q[1] ? (pos_q[0] ? TSEQ_W3 : TSEQ_W2)
                                               : (pos_q[0] ? TSEQ_W1 : TSEQ_W0);
endmodule

// Encode in serial order, using one RD state for both halves. A completed
// pair has a holding slot so FIFO full cannot discard an in-flight codeword.
module usb3_gen1_tx80 (
    input wire sys_clk, sys_rst, tx_clk, tx_rst,
    input wire tseq, enable_skp, s_valid,
    output wire s_ready,
    input wire [31:0] s_data,
    input wire [3:0] s_ctrl,
    input wire s_first, s_last,
    output wire [79:0] tx_code
);
    wire full, empty, rd_valid, rd;
    wire [39:0] code;
    wire [85:0] rd_code;
    logic [1:0] ce_q;
    logic half_q, pending_q;
    logic [42:0] low_q;
    logic [85:0] pair_q;
    assign s_ready = !sys_rst && !full && !pending_q;
    wire fire = s_valid && s_ready;

    // Same 176-word cadence and two-word debt limit as usb3_tx_skp_inserter.
    // Tag the last accepted word before a legal SKP slot. Neither four SKPs
    // nor a D10.2 tail changes RD; inserting them in tx_clk supplies the
    // margin for independent reference clocks without stalling the source.
    logic [7:0] interval_q;
    logic [1:0] debt_q, tag_d, tag_q;
    logic in_packet_q;
    wire due = interval_q == 8'd175;
    wire [1:0] owed = (due && debt_q != 2) ? debt_q + 1'b1 : debt_q;
    wire protected_word = !s_last && (in_packet_q || s_first);
    wire [1:0] tag = tseq && (s_data == usb3_pkg::TSEQ_W3) ? 2'd3 :
                     enable_skp && !protected_word ? owed : 2'd0;
    always_ff @(posedge sys_clk) begin
        if (sys_rst || !enable_skp) begin
            interval_q <= 0;
            debt_q <= 0;
            in_packet_q <= 0;
        end else if (fire) begin
            interval_q <= due ? 0 : interval_q + 1'b1;
            debt_q <= protected_word ? owed : 0;
            in_packet_q <= protected_word;
        end
        tag_d <= tag;
        tag_q <= tag_d;
    end
    usb3_8b10b_enc4 u_encoder (
        .clk(sys_clk), .rst(sys_rst), .ce(fire), .data_in(s_data),
        .ctrl_in(s_ctrl), .code_out(code), .rd_out(rd)
    );
    wire [42:0] entry = {tag_q,rd,code};
    wire pair_valid = ce_q[1] && half_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ce_q <= 0;
            half_q <= 0;
            pending_q <= 0;
        end else begin
            ce_q <= {ce_q[0], fire};
            if (ce_q[1]) begin
                half_q <= !half_q;
                if (!half_q) low_q <= entry;
            end
            if (!full) pending_q <= 0;
            if (pair_valid && (full || pending_q)) begin
                pair_q <= {entry, low_q};
                pending_q <= 1;
            end
        end
    end
    wire read_next;
    usb3_async_fifo #(.DATA_WIDTH(86), .ADDR_WIDTH(4)) u_fifo (
        .wr_clk(sys_clk), .wr_rst(sys_rst), .wr_en(pending_q || pair_valid),
        .wr_data(pending_q ? pair_q : {entry, low_q}), .wr_full(full),
        .rd_clk(tx_clk), .rd_rst(tx_rst), .rd_en(read_next && !empty),
        .rd_data(rd_code), .rd_valid(rd_valid), .rd_empty(empty)
    );
    // Each pair expands into 2..6 words. At most one TSEQ tail occurs per
    // pair, and it cannot coincide with SKPs. Keep up to five extra words.
    localparam logic [39:0] D10_2 = {4{10'h2aa}};
    function automatic logic [39:0] skp_word(input logic rd_in);
        // K28.1 alternates RD, starting at RD after the tagged data word.
        skp_word = rd_in ? {2{10'h27c,10'h183}} : {2{10'h183,10'h27c}};
    endfunction
    wire [1:0] tag0 = rd_code[42:41], tag1 = rd_code[85:84];
    wire [2:0] n0 = tag0 == 3 ? 3'd4 : {1'b0,tag0};
    wire [2:0] n1 = tag1 == 3 ? 3'd4 : {1'b0,tag1};
    wire [39:0] fill0 = tag0 == 3 ? D10_2 : skp_word(rd_code[40]);
    wire [39:0] fill1 = tag1 == 3 ? D10_2 : skp_word(rd_code[83]);
    wire [199:0] upper = {{4{fill1}},rd_code[82:43]};
    logic [239:0] expanded;
    always_comb begin
        case (tag0)
            0: expanded = {upper,rd_code[39:0]};
            1: expanded = {upper[159:0],fill0,rd_code[39:0]};
            2: expanded = {upper[119:0],{2{fill0}},rd_code[39:0]};
            default: expanded = {upper[39:0],{4{fill0}},rd_code[39:0]};
        endcase
    end
    logic [199:0] tail_q;
    logic [2:0] count_q;
    logic [79:0] tx_q;
    wire [279:0] stream = count_q >= 2 ? {80'b0,tail_q} :
                          count_q == 1 ? {expanded,tail_q[39:0]} : {40'b0,expanded};
    wire [2:0] remaining = rd_valid ? count_q+n0+n1 : count_q-3'd2;
    assign read_next = (count_q < 2 && !rd_valid) || remaining < 2;
    always_ff @(posedge tx_clk) begin
        if (tx_rst) begin
            count_q <= 0;
            tx_q <= {2{D10_2}};
        end else if (rd_valid || count_q >= 2) begin
            count_q <= remaining;
            tail_q <= stream[279:80];
            tx_q <= stream[79:0];
        end else begin
            tx_q <= {2{D10_2}};
        end
    end
    assign tx_code = tx_q;
endmodule

// Decode and remove SKPs *before* crossing clocks. A recovered clock may
// outrun sys_clk; filtering after the CDC would lose data even in U0.
module usb3_gen1_rx80 (
    input wire sys_clk, sys_rst, rx_clk, rx_rst,
    input wire [79:0] rx_code,
    output logic dec_valid, dec_error,
    output logic packed_valid,
    output wire [35:0] packed_low,
    output wire fifo_full, fifo_empty,
    output wire m_valid,
    output wire [35:0] m_word
);
    import usb3_8b10b_pkg::*;
    import usb3_pkg::*;
    logic [12:0] lut_q [0:7];
    logic lut_valid_q, rd_q;
    logic [8:0] rd;
    logic [7:0] error;
    logic [8:0] symbol [0:7], symbol_q [0:7];

    // Same disparity recovery as dec4: correct RD using the alternative
    // spelling on disparity error, hold RD on an unknown 10-bit group.
    assign rd[0] = rd_q;
    for (genvar i=0; i<8; i++) begin : g_decode
        wire [12:0] d = lut_q[i];
        assign error[i] = !(rd[i] ? d[2] : d[3]);
        assign rd[i+1] = (d[3:2] == 2'b00) ? rd[i] :
                         (rd[i] ^ error[i]) ? d[0] : d[1];
        assign symbol[i] = error[i] ? {SYM_SUB, 1'b1} : d[12:4];
    end
    always_ff @(posedge rx_clk) begin
        for (int i=0; i<8; i++) begin
            lut_q[i] <= dec_lut(rx_code[i*10 +: 10]);
            symbol_q[i] <= symbol[i];
        end
        if (rx_rst) begin
            lut_valid_q <= 0;
            dec_valid <= 0;
            dec_error <= 0;
            rd_q <= 0;
        end else begin
            lut_valid_q <= 1;
            dec_valid <= lut_valid_q;
            dec_error <= lut_valid_q && |error;
            if (lut_valid_q) rd_q <= rd[8];
        end
    end

    // Compact each half in parallel. Every lane is {byte, K}, not {K, byte}.
    logic [35:0] frag [0:1], frag_q [0:1];
    logic [2:0] count [0:1], count_q [0:1];
    logic frag_valid_q;
    always_comb begin
        for (int h=0; h<2; h++) begin
            frag[h] = 0;
            count[h] = 0;
            for (int j=0; j<4; j++) begin
                if (symbol_q[4*h+j] != {SYM_SKP, 1'b1}) begin
                    frag[h][9*count[h] +: 9] = symbol_q[4*h+j];
                    count[h] = count[h] + 1'b1;
                end
            end
        end
    end
    always_ff @(posedge rx_clk) begin
        frag_valid_q <= !rx_rst && dec_valid;
        for (int h=0; h<2; h++) begin
            frag_q[h] <= frag[h];
            count_q[h] <= count[h];
        end
    end
    // Join the two fragments and the previous 0..7 leftover symbols. Emit
    // only complete pairs; a beat may contain any number of SKPs (0..8).
    logic [62:0] tail_q;
    logic [2:0] used_q;
    wire [3:0] boundary = {1'b0,used_q} + {1'b0,count_q[0]};
    wire [3:0] total = boundary + {1'b0,count_q[1]};
    wire [134:0] joined = {72'b0,tail_q} |
        ({99'b0,frag_q[0]} << (9*used_q)) | ({99'b0,frag_q[1]} << (9*boundary));
    logic [71:0] pair_q;
    always_ff @(posedge rx_clk) begin
        if (rx_rst) begin
            packed_valid <= 0;
            used_q <= 0;
            tail_q <= 0;
        end else begin
            packed_valid <= frag_valid_q && total[3];
            if (frag_valid_q) begin
                used_q <= total[2:0];
                tail_q <= total[3] ? joined[134:72] : joined[62:0];
                for (int i=0; i<8; i++) begin
                    pair_q[(i/4)*36+(i%4)*8 +: 8] <= joined[i*9+1 +: 8];
                    pair_q[(i/4)*36+32+i%4] <= joined[i*9];
                end
            end
        end
    end
    assign packed_low = pair_q[35:0];
    // 262144 raw TSEQ beats x 600 ppm = 158 beats before SKP removal
    // resumes. Allow headroom for pointer synchronization and phase drift.
    wire [71:0] rd_pair;
    wire rd_valid;
    logic high_q;
    usb3_async_fifo #(.DATA_WIDTH(72), .ADDR_WIDTH(8)) u_fifo (
        .wr_clk(rx_clk), .wr_rst(rx_rst), .wr_en(packed_valid),
        .wr_data(pair_q), .wr_full(fifo_full),
        .rd_clk(sys_clk), .rd_rst(sys_rst), .rd_en(!rd_valid && !fifo_empty),
        .rd_data(rd_pair), .rd_valid(rd_valid), .rd_empty(fifo_empty)
    );
    // Registered FIFO data holds through the upper-half cycle; the next
    // request on that cycle presents the next low word without a bubble.
    always_ff @(posedge sys_clk) high_q <= !sys_rst && rd_valid;
    assign m_valid = !sys_rst && (rd_valid || high_q);
    assign m_word = high_q ? rd_pair[71:36] : rd_pair[35:0];
endmodule

`default_nettype wire

// ===== rtl/common/usb3_clockgen.v =====
//==============================================================================
// Module Name  : usb3_clockgen
// Description  : 200 MHz differential board clock to 125 MHz system clock and
//                15.625 MHz OOB sampling clock for the USB3 Gen1x1 device core,
//                using IBUFDS + PLLE2_ADV + BUFG.
// Clock Domain : clk200_p/n (200 MHz) -> clk125 (125 MHz), clk_oob (15.625 MHz).
// Reset Type   : none (reset generated by usb3_reset_sync from PLL lock).
// Latency      : PLL lock after configuration; clk125 phase is not specified.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_clockgen (
    input  wire clk200_p,
    input  wire clk200_n,
    output wire clk125,
    output wire clk_oob,
    output wire locked
);

    wire clk200_w;
    wire clkfb_w;
    wire clkfb_unbuf_w;
    wire clk125_unbuf_w;
    wire clk_oob_unbuf_w;
    wire locked_w;

    // Differential input clock buffer. IOSTANDARD is set by the board XDC.
    IBUFDS u_ibufds_clk200 (
        .I  (clk200_p),
        .IB (clk200_n),
        .O  (clk200_w)
    );

    // 200 MHz -> VCO 1000 MHz -> 125 MHz:
    // DIVCLK_DIVIDE = 2 (PFD 100 MHz), CLKFBOUT_MULT = 10, CLKOUT0_DIVIDE = 8.
    PLLE2_ADV #(
        .BANDWIDTH          ("OPTIMIZED"),
        .COMPENSATION       ("ZHOLD"),
        .DIVCLK_DIVIDE      (2),
        .CLKFBOUT_MULT      (10),
        .CLKFBOUT_PHASE     (0.0),
        .CLKIN1_PERIOD      (5.0),
        .CLKIN2_PERIOD      (5.0),
        .CLKOUT0_DIVIDE     (8),
        .CLKOUT0_DUTY_CYCLE (0.5),
        .CLKOUT0_PHASE      (0.0),
        .CLKOUT1_DIVIDE     (64),
        .CLKOUT1_DUTY_CYCLE (0.5),
        .CLKOUT1_PHASE      (0.0),
        .CLKOUT2_DIVIDE     (8),
        .CLKOUT2_DUTY_CYCLE (0.5),
        .CLKOUT2_PHASE      (0.0),
        .CLKOUT3_DIVIDE     (8),
        .CLKOUT3_DUTY_CYCLE (0.5),
        .CLKOUT3_PHASE      (0.0),
        .CLKOUT4_DIVIDE     (8),
        .CLKOUT4_DUTY_CYCLE (0.5),
        .CLKOUT4_PHASE      (0.0),
        .CLKOUT5_DIVIDE     (8),
        .CLKOUT5_DUTY_CYCLE (0.5),
        .CLKOUT5_PHASE      (0.0),
        .REF_JITTER1        (0.010),
        .REF_JITTER2        (0.010),
        .STARTUP_WAIT       ("FALSE")
    ) u_pll (
        .CLKIN1     (clk200_w),
        .CLKIN2     (1'b0),
        .CLKINSEL   (1'b1),
        .CLKFBIN    (clkfb_w),
        .CLKFBOUT   (clkfb_unbuf_w),
        .CLKOUT0    (clk125_unbuf_w),
        .CLKOUT1    (clk_oob_unbuf_w),
        .CLKOUT2    (),
        .CLKOUT3    (),
        .CLKOUT4    (),
        .CLKOUT5    (),
        .RST        (1'b0),
        .PWRDWN     (1'b0),
        .DADDR      (7'd0),
        .DCLK       (1'b0),
        .DEN        (1'b0),
        .DI         (16'd0),
        .DWE        (1'b0),
        .DO         (),
        .DRDY       (),
        .LOCKED     (locked_w)
    );

    BUFG u_bufg_clk125 (
        .I (clk125_unbuf_w),
        .O (clk125)
    );

    BUFG u_bufg_clkfb (
        .I (clkfb_unbuf_w),
        .O (clkfb_w)
    );

    BUFG u_bufg_clk_oob (
        .I (clk_oob_unbuf_w),
        .O (clk_oob)
    );

    assign locked = locked_w;

endmodule

`default_nettype wire

// ===== rtl/common/usb3_reset_sync.v =====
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

// ===== rtl/common/usb3_bulk_loopback.v =====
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

// ===== rtl/common/usb3_bulk_stream.sv =====
// Dual-rate source/sink application. Each direction advances only on its
// own handshake. No host OUT traffic is required to keep EP1 IN supplied.
`timescale 1ns/1ps
`default_nettype none
module usb3_bulk_stream (
    input wire clk, rst, configured, gen2_active,
    input wire out_valid, out_last,
    input wire [63:0] out_data,
    input wire [7:0] out_keep,
    output wire out_ready,
    input wire in_ready,
    output wire in_valid, in_last,
    output wire [63:0] in_data,
    output wire [7:0] in_keep,
    output wire [127:0] status
);
    // The first beat of each MiB carries its absolute index; the rest is
    // position dependent, so the host can reuse a single immutable reference.
    function automatic logic [63:0] pattern(input logic [31:0] idx);
        logic [31:0] w;
        w = (idx[16:0] == 0) ? idx : {15'd0,idx[16:0]};
        return {~w,w};
    endfunction
    logic [31:0] generated_q, consumed_q;
    logic bad_q;
    assign in_valid = configured && !rst;
    assign in_data = pattern(generated_q);
    assign in_last = &generated_q[6:0];
    assign in_keep = 8'hff;
    assign out_ready = configured && !rst;
    // Flag 2 distinguishes an enabled Gen1 stream from the old gated image.
    assign status = {generated_q, consumed_q, 29'd0, !gen2_active, bad_q, gen2_active, 32'h31444e55};
    always_ff @(posedge clk) begin
        if (rst) begin
            generated_q <= 0;
            consumed_q <= 0;
            bad_q <= 0;
        end else begin
            if (in_valid && in_ready) generated_q <= generated_q + 1'b1;
            if (out_valid && out_ready) begin
                consumed_q <= consumed_q + 1'b1;
                if (out_data != pattern(consumed_q) || out_keep != 8'hff ||
                    out_last != (&consumed_q[6:0])) bad_q <= 1'b1;
            end
        end
    end
endmodule
`default_nettype wire

// ===== rtl/common/usb3_dpp_fifo.sv =====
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

// ===== rtl/common/usb3_link.sv =====
//==============================================================================
// Module Name  : usb3_link
// Description  : USB 3.2 Gen1x1 Link Layer for a USB3 device.
//                - Receives Header Packets (SHP) and Data Packet Payloads (SDP),
//                  validates CRC-16/CRC-5/CRC-32 and DPP END framing.
//                - Consumes Link Management Packets internally and forwards
//                  Transaction Packets / Data Packet Headers to the protocol
//                  layer.
//                - Sends Header Packets, Data Packet Payloads and Link Commands
//                  through the PHY link interface.
//                - Implements the U0 Header Sequence Number advertisement,
//                  LGOOD/LCRD flow control, four-entry RX and TX header buffer
//                  FIFOs; multi-header LBAD/LRTY retry with credit rollback,
//                  LGOOD/LCRD sequence/index checks and Pending-Header/Credit
//                  timeout recovery requests.
//                - Supports Port Capability and Port Configuration Response LMPs.
//                - Sends LUP after 10 us of U0 link inactivity.
//                - Decodes/generates LGO_U1/U2/U3, LAU and LXU for link power
//                  management; accepted LGO_Ux pulses are forwarded to the PHY
//                  after LAU has been transmitted.
//                - Outputs recovery_req for sequence/credit errors and
//                  Pending-Header/Credit timer expirations.
//                - Registers the endpoint DPP payload at the link-layer input
//                  before CRC/tail generation to keep the endpoint RAM read out
//                  of the CRC-to-output path.
//                - Optional second 32-bit payload lane in Gen 2. Both lanes
//                  share a handshake; the high word never contains K symbols.
// Clock Domain : sys_clk (125 MHz).
// Reset Type   : rst or link_reset, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_link #(
    parameter bit WITH_LPM        = 1'b1,
    parameter bit WITH_FAST_TX_LC = 1'b0
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        link_reset,
    input  wire        u0,
    // Runtime SuperSpeedPlus (Gen 2) mode select (0=Gen 1 SS, 1=Gen 2 SSP).
    input  wire        gen2_active,

    // PHY link interface.
    input  wire        phy_rx_valid,
    input  wire [31:0] phy_rx_data,
    input  wire [3:0]  phy_rx_ctrl,
    // Optional fast Link Command bypass from Gen 2 RX framer (tie 0 in Gen 1).
    input  wire        phy_lc_valid,
    output wire        phy_lc_ready,
    input  wire [31:0] phy_lc_data,
    output wire        phy_tx_valid,
    input  wire        phy_tx_ready,
    output wire [31:0] phy_tx_data,
    output wire [3:0]  phy_tx_ctrl,
    output wire        phy_tx_first,
    output wire        phy_tx_last,
    // Fast TX Link Command bypass (Gen 2): concurrently pushes LGOOD/LCRD/LBAD
    // directly into usb3_gen2_link_tx's priority LC FIFO while a 1024B Bulk IN
    // DPP is being streamed, preventing host 3.0 us PENDING_HP_TIMER timeouts!
    output wire        phy_tx_lc_valid,
    input  wire        phy_tx_lc_ready,
    output wire [31:0] phy_tx_lc_data,

    // Protocol RX interface.
    output wire        rx_hp_valid,
    output wire [31:0] rx_hp_dw0,
    output wire [31:0] rx_hp_dw1,
    output wire [31:0] rx_hp_dw2,
    output wire        rx_dpp_valid,
    output wire [31:0] rx_dpp_data,
    output wire [2:0]  rx_dpp_bytes,
    output wire        rx_dpp_last,
    output wire        rx_dpp_done,
    output wire        rx_dpp_ok,
    input  wire        rx_hp_release,

    // Protocol TX interface.
    input  wire        tx_hp_valid,
    output wire        tx_hp_ready,
    output wire        tx_hp_busy,
    input  wire [31:0] tx_hp_dw0,
    input  wire [31:0] tx_hp_dw1,
    input  wire [31:0] tx_hp_dw2,
    input  wire        tx_hp_dpp,
    input  wire        tx_dpp_valid,
    output wire        tx_dpp_ready,
    input  wire [31:0] tx_dpp_data,
    input  wire [2:0]  tx_dpp_bytes,
    input  wire        tx_dpp_last,
    output wire        tx_dpp_done,

    output wire        link_activity,
    output wire        recovery_req,

    // Accepted partner LGO_Ux link commands, forwarded to the PHY LTSSM.
    output wire        lgo_u1,
    output wire        lgo_u2,
    output wire        lgo_u3,
    output wire        lpma,
    output wire        tx_pending,
    output wire [7:0]  u2_timeout,

    // High lane means exactly four additional bytes after a full low word.
    // The existing byte counts describe the low word; last covers both.
    input  wire        phy_rx_hi_valid = 1'b0,
    input  wire [31:0] phy_rx_hi_data = 32'd0,
    output wire        phy_tx_hi_valid,
    output wire [31:0] phy_tx_hi_data,
    output wire        rx_dpp_hi_valid,
    output wire [31:0] rx_dpp_hi_data,
    input  wire        tx_dpp_hi_valid = 1'b0,
    input  wire [31:0] tx_dpp_hi_data = 32'd0,
    // Number of free Type 2 credits kept pending during a sustained OUT burst.
    input  wire [1:0]  t2_hold = 2'd0,
    input  wire        tx_dpp_quad_valid = 1'b0,
    input  wire [63:0] tx_dpp_quad_data = 64'd0,
    output wire        phy_tx_quad_valid,
    output wire [63:0] phy_tx_quad_data
);
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    // -------------------------------------------------------------------------
    // Reset and U0 edge detection.
    // -------------------------------------------------------------------------
    wire rst_l = rst | link_reset;
    logic u0_d_q;
    wire u0_rise = u0 & ~u0_d_q;

    // One-cycle input register for the RX word stream. The word aligner and
    // link-command decoder sit in the same 125 MHz domain; registering here
    // keeps the path from the aligner rotation mux to the link state machines
    // short.
    logic        rx_word_valid_q;
    logic [31:0] rx_word_data_q;
    logic        rx_word_hi_valid_q;
    logic [31:0] rx_word_hi_data_q;
    logic [3:0]  rx_word_ctrl_q;

    always_ff @(posedge clk) begin
        if (rst_l) begin
            u0_d_q <= 1'b0;
        end else begin
            u0_d_q <= u0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst_l) begin
            rx_word_valid_q <= 1'b0;
            rx_word_data_q  <= 32'h0000_0000;
            rx_word_hi_valid_q <= 1'b0;
            rx_word_hi_data_q  <= '0;
            rx_word_ctrl_q  <= 4'b0000;
        end else begin
            // Do not feed pre-U0/Recovery words into the U0 RX parser.
            rx_word_valid_q <= phy_rx_valid & u0;
            rx_word_data_q  <= phy_rx_data;
            rx_word_hi_valid_q <= gen2_active && phy_rx_hi_valid;
            rx_word_hi_data_q <= phy_rx_hi_data;
            rx_word_ctrl_q  <= phy_rx_ctrl;
        end
    end

    // -------------------------------------------------------------------------
    // SuperSpeedPlus (Gen 2) helpers & four-entry TX header buffer FIFO.
    // -------------------------------------------------------------------------
    wire [3:0] seq_mask_w = gen2_active ? 4'hF : 4'h7;

    function automatic logic is_ssp_type2(
        input logic        ssp,
        input logic [31:0] dw0,
        input logic [31:0] dw1
    );
        is_ssp_type2 = ssp && (dw0[4:0] == TYPE_DP) &&
                       ((dw1[14:12] == TT_CONTROL) || (dw1[14:12] == TT_BULK));
    endfunction

    // Stamp SSP Transfer Type into DW1[14:12] for DP and ACK TP when gen2_active=1.
    function automatic logic [31:0] stamp_ssp_tt(
        input logic        ssp,
        input logic [31:0] dw0,
        input logic [31:0] dw1
    );
        logic [2:0] tt;
        begin
            tt = (dw1[11:8] == 4'd0) ? TT_CONTROL : TT_BULK;
            if (ssp && ((dw0[4:0] == TYPE_DP) ||
                        ((dw0[4:0] == TYPE_TP) && (dw1[3:0] == TP_SUB_ACK)))) begin
                stamp_ssp_tt = {dw1[31:15], tt, dw1[11:0]};
            end else begin
                stamp_ssp_tt = dw1;
            end
        end
    endfunction

    // Four-entry TX header buffer FIFO.
    logic [31:0] tx_hp_dw0_mem [0:3];
    logic [31:0] tx_hp_dw1_mem [0:3];
    logic [31:0] tx_hp_dw2_mem [0:3];
    logic        tx_hp_dpp_mem [0:3];
    logic        tx_hp_t2_mem  [0:3];
    logic [3:0]  tx_hp_seq_mem [0:3];
    logic        tx_hp_sent_mem [0:3];
    logic [1:0]  tx_hp_wr_ptr_q, tx_hp_rd_ptr_q, tx_hp_send_ptr_q;
    logic [2:0]  tx_hp_count_q;
    logic [2:0]  tx_hp_unsent_q;
    logic [3:0]  tx_seq_q;
    logic [3:0]  ack_seq_q;
    logic [2:0]  remote_credits_q;
    logic [2:0]  remote_credits_max_q;
    logic        remote_adv_seen_q;
    logic [2:0]  lbad_t1_q;
    logic [1:0]  remote_lcrd_idx_q;
    // SSP Type 2 credit tracking (LCRD2_A..D, lc_info[2]==1).
    logic [2:0]  remote_credits2_q;
    logic [2:0]  remote_credits2_max_q;
    logic        remote_adv2_seen_q;
    logic [2:0]  lbad_t2_q;
    logic [1:0]  remote_lcrd2_idx_q;
    logic        lbad_wait_q;
    logic        recovery_req_q;
    logic        hp_pending_done_q, credit_done_q;
    logic [11:0] hp_pending_timer_q;
    logic [19:0] credit_timer_q;

    logic portcap_pending_q, portcfg_pending_q;
    logic portcap_sent_q;
    logic lgood_pending_q;
    logic [3:0] lgood_fifo_mem [0:7];
    logic [2:0] lgood_wr_ptr_q, lgood_rd_ptr_q;
    logic [3:0] lgood_count_q;
    logic [2:0] lcrd_pending_q;
    logic [1:0] lcrd_idx_q;
    logic [2:0] lcrd2_pending_q;
    logic [1:0] lcrd2_idx_q;
    logic lbad_pending_q, lrty_pending_q, retransmit_pending_q;
    logic lup_pending_q;
    logic lau_pending_q, lxu_pending_q, pm_block_q;
    logic [1:0] lgo_kind_q;
    logic lgo_u1_q, lgo_u2_q, lgo_u3_q;
    logic [10:0] lup_timer_q;
    logic [3:0] lgood_val_q;
    logic [7:0] u2_timeout_q;

    logic adv_received_q;
    logic link_activity_q;

    // RX header state.
    logic [3:0]  rx_seq_q;
    logic [31:0] hdr_dw0_q, hdr_dw1_q, hdr_dw2_q;
    logic [15:0] hdr_crc16_state_q;
    logic        rx_hp_pulse_q;
    // Eight-entry Rx Header Buffer FIFO (4 Type 1 + 4 Type 2 in SSP Gen 2,
    // 4 total in SS Gen 1) so Type 1 and Type 2 credits never collide!
    logic [31:0] rx_hp_dw0_mem [0:7];
    logic [31:0] rx_hp_dw1_mem [0:7];
    logic [31:0] rx_hp_dw2_mem [0:7];
    logic        rx_hp_t2_mem  [0:7];
    logic [2:0]  rx_hp_wr_ptr_q, rx_hp_rd_ptr_q;
    logic [3:0]  rx_hp_count_q;
    logic [2:0]  rx_hp_t1_cnt_q;
    logic [2:0]  rx_hp_t2_cnt_q;
    logic        rx_hp_presented_q;

    logic [15:0] dpp_len_q;
    logic        dpp_expected_q;

    // -------------------------------------------------------------------------
    // RX header parser.
    // -------------------------------------------------------------------------
    localparam logic [3:0] RX_IDLE      = 4'd0;
    localparam logic [3:0] RX_HDR_DW0   = 4'd1;
    localparam logic [3:0] RX_HDR_DW1   = 4'd2;
    localparam logic [3:0] RX_HDR_DW2   = 4'd3;
    localparam logic [3:0] RX_HDR_TAIL  = 4'd4;
    localparam logic [3:0] RX_LC_WORD   = 4'd5;
    localparam logic [3:0] RX_WAIT_DPP  = 4'd6;
    localparam logic [3:0] RX_DPP_WORD  = 4'd7;
    logic [3:0] rx_state_q;
    logic       rx_lc_return_q;

    wire [31:0] rx_hdr_tail_lcw = rx_word_data_q[31:16];
    wire [10:0] rx_hdr_tail_lcw_info = rx_hdr_tail_lcw[10:0];
    wire [4:0]  rx_hdr_tail_lcw_crc = rx_hdr_tail_lcw[15:11];
    wire [15:0] rx_hdr_crc16_expected = crc16_value(hdr_crc16_state_q);
    wire        rx_hdr_crc16_ok = (rx_word_data_q[15:0] == rx_hdr_crc16_expected);
    wire        rx_hdr_lcw_ok = (crc5_11(rx_hdr_tail_lcw_info) == rx_hdr_tail_lcw_crc);
    wire [3:0]  rx_hdr_seq = rx_hdr_tail_lcw_info[3:0] & seq_mask_w;
    wire        rx_hdr_good = rx_hdr_crc16_ok & rx_hdr_lcw_ok;

    wire [4:0]  rx_hdr_type = hdr_dw0_q[4:0];
    wire [3:0]  rx_hdr_lmp_sub = hdr_dw0_q[8:5];
    wire [3:0]  rx_hdr_expected_prev = (rx_seq_q - 4'd1) & seq_mask_w;
    wire        rx_hdr_is_t2 = is_ssp_type2(gen2_active, hdr_dw0_q, hdr_dw1_q);

    // Eight-entry Rx Header Buffer FIFO (4 Type 1 + 4 Type 2 in SSP).
    wire        rx_hp_head_valid = (rx_hp_count_q != 4'd0);
    wire [31:0] rx_hp_head_dw0 = rx_hp_dw0_mem[rx_hp_rd_ptr_q];
    wire [31:0] rx_hp_head_dw1 = rx_hp_dw1_mem[rx_hp_rd_ptr_q];
    wire [31:0] rx_hp_head_dw2 = rx_hp_dw2_mem[rx_hp_rd_ptr_q];
    wire        rx_hp_head_t2  = rx_hp_t2_mem[rx_hp_rd_ptr_q];
    wire        rx_hp_head_lmp = rx_hp_head_valid &&
                                 (rx_hp_head_dw0[4:0] == TYPE_LMP);
    wire        rx_hp_head_link = rx_hp_head_valid &&
                                  ((rx_hp_head_dw0[4:0] == TYPE_LMP) ||
                                   (rx_hp_head_dw0[4:0] == TYPE_ITP));
    wire        lmp_pop = rx_hp_head_valid && rx_hp_head_lmp;
    wire        proto_pop = rx_hp_head_valid && !rx_hp_head_link &&
                            rx_hp_presented_q && rx_hp_release;
    wire        rx_hp_pop_any = rx_hp_head_link | proto_pop;
    wire        rx_hp_full = gen2_active ?
                             (rx_hdr_is_t2 ? (rx_hp_t2_cnt_q == 3'd4) : (rx_hp_t1_cnt_q == 3'd4)) :
                             (rx_hp_count_q == 4'd4);
    // After LBAD, headers already in flight belong to the discarded suffix.
    // Keep parsing in-band Link Commands (especially LRTY), but do not
    // deliver/acknowledge these headers or turn them into sequence errors.
    wire        rx_hdr_tail = (rx_state_q == RX_HDR_TAIL) && rx_word_valid_q && !lbad_wait_q;
    // USB 3.2 7.2.4.1: ALL Header Packets (including ITPs) carry a valid
    // Header Sequence Number, consume an Rx Header Buffer credit, and MUST be
    // acknowledged with LGOOD_n and LCRD_x!
    wire        rx_hdr_accept = rx_hdr_tail && rx_hdr_good &&
                                (rx_hdr_seq == rx_seq_q) && !rx_hp_full;
    wire        rx_hdr_dup = rx_hdr_tail && rx_hdr_good &&
                             (rx_hdr_seq == rx_hdr_expected_prev);
    wire        rx_hdr_seq_err = rx_hdr_tail && rx_hdr_good &&
                                 (rx_hdr_seq != rx_seq_q) &&
                                 (rx_hdr_seq != rx_hdr_expected_prev);
    wire        rx_hdr_bad = rx_hdr_tail && !rx_hdr_good;
    wire        rx_hdr_full_err = rx_hdr_tail && rx_hdr_good && rx_hp_full;
    // USB 3.2 7.2.4.1.13: A retransmitted duplicate header (rx_hdr_dup,
    // seq == rx_seq_q - 1) still consumed an Rx Header Buffer credit at the
    // sender, so we MUST return BOTH LGOOD_n AND LCRD_x (Type 1 or Type 2)!
    // Without returning LCRD for a duplicate header, the host loses 1 credit
    // and its LCRD A/B/C/D index desynchronizes on the next packet!
    wire        lcrd_pop_add  = rx_hp_pop_any && !(gen2_active && rx_hp_head_t2);
    wire        lcrd2_pop_add = rx_hp_pop_any &&  (gen2_active && rx_hp_head_t2);
    wire        lcrd_dup_add  = rx_hdr_dup && !(gen2_active && rx_hdr_is_t2);
    wire        lcrd2_dup_add = rx_hdr_dup &&  (gen2_active && rx_hdr_is_t2);
    wire [1:0]  lcrd_inc_w    = {1'b0, lcrd_pop_add}  + {1'b0, lcrd_dup_add};
    wire [1:0]  lcrd2_inc_w   = {1'b0, lcrd2_pop_add} + {1'b0, lcrd2_dup_add};

    // Link command decode: main RX stream OR fast source_lc bypass (Gen 2).
    // Main RX stream has priority on a same-cycle collision.
    wire        rx_lc_main_valid = (rx_state_q == RX_LC_WORD) && rx_word_valid_q;
    // Keep early post-SDS commands queued through the U0 entry cycle:
    // adv_received_q and the credit counters are reinitialized on that edge.
    wire        rx_lc_fast_valid = u0 && u0_d_q && phy_lc_valid && !rx_lc_main_valid;
    assign      phy_lc_ready     = rx_lc_fast_valid;
    wire        rx_lc_word_valid = rx_lc_main_valid || rx_lc_fast_valid;
    wire [31:0] rx_lc_word_eff   = rx_lc_main_valid ? rx_word_data_q : phy_lc_data;

    wire [15:0] rx_lc_copy   = rx_lc_word_eff[15:0];
    wire [15:0] rx_lc_copy_b = rx_lc_word_eff[31:16];
    wire        rx_lc_ok0    = (crc5_11(rx_lc_copy[10:0])   == rx_lc_copy[15:11]);
    wire        rx_lc_ok1    = (crc5_11(rx_lc_copy_b[10:0]) == rx_lc_copy_b[15:11]);
    wire        rx_lc_ok     = gen2_active ? (rx_lc_ok0 || rx_lc_ok1) :
                                             ((rx_lc_copy == rx_lc_copy_b) && rx_lc_ok0);
    wire [10:0] rx_lc_info   = rx_lc_ok0 ? rx_lc_copy[10:0] : rx_lc_copy_b[10:0];

    wire        rx_lc_lgood = rx_lc_ok &
                              (gen2_active ? ((rx_lc_info & 11'h7F0) == 11'h000) :
                                             ((rx_lc_info & 11'h7F8) == 11'h000));
    wire        rx_lc_lcrd  = rx_lc_ok &
                              (gen2_active ? ((rx_lc_info & 11'h7F8) == 11'h080) :
                                             ((rx_lc_info & 11'h7FC) == 11'h080));
    wire        rx_lc_lcrd_t2 = gen2_active & rx_lc_info[2];
    wire        rx_lc_lcrd1   = rx_lc_lcrd & ~rx_lc_lcrd_t2;
    wire        rx_lc_lcrd2   = rx_lc_lcrd &  rx_lc_lcrd_t2;
    wire        rx_lc_lrty  = rx_lc_ok & (rx_lc_info == LCMD_LRTY);
    wire        rx_lc_lbad  = rx_lc_ok & (rx_lc_info == LCMD_LBAD);
    wire        rx_lc_lgo   = rx_lc_ok & ((rx_lc_info & 11'h7FC) == LCMD_LGO_U) &
                              (rx_lc_info[2:0] != 3'd0);
    wire        rx_lc_lau   = rx_lc_ok & (rx_lc_info == LCMD_LAU);
    wire        rx_lc_lxu   = rx_lc_ok & (rx_lc_info == LCMD_LXU);
    wire        rx_lc_lpma  = rx_lc_ok & (rx_lc_info == LCMD_LPMA);
    wire        rx_lc_ldn   = rx_lc_ok & (rx_lc_info == 11'h580);
    wire        rx_lc_lup   = rx_lc_ok & (rx_lc_info == LCMD_LUP);
    wire [1:0]  rx_lc_lgo_kind = rx_lc_info[1:0];
    wire [3:0]  rx_lc_seq   = rx_lc_info[3:0] & seq_mask_w;

    wire        rx_lc_lgood_ack = rx_lc_word_valid && rx_lc_lgood &&
                                  adv_received_q &&
                                  (rx_lc_seq == ack_seq_q) &&
                                  (tx_hp_count_q != 3'd0) &&
                                  tx_hp_sent_mem[tx_hp_rd_ptr_q];
    wire        rx_lc_lgood_ack_t2 = rx_lc_lgood_ack && tx_hp_t2_mem[tx_hp_rd_ptr_q];
    wire        rx_lc_lgood_ack_t1 = rx_lc_lgood_ack && !tx_hp_t2_mem[tx_hp_rd_ptr_q];

    wire        rx_lc_lcrd_valid = rx_lc_word_valid && rx_lc_lcrd1 &&
                                   (rx_lc_info[1:0] == remote_lcrd_idx_q);
    wire        rx_lc_lcrd_wrap_ok = rx_lc_word_valid && rx_lc_lcrd1 &&
                                     remote_adv_seen_q &&
                                     (rx_lc_info[1:0] == 2'd0) &&
                                     ({1'b0, remote_lcrd_idx_q} == remote_credits_max_q);

    wire        rx_lc_lcrd2_valid = rx_lc_word_valid && rx_lc_lcrd2 &&
                                    (rx_lc_info[1:0] == remote_lcrd2_idx_q);
    wire        rx_lc_lcrd2_wrap_ok = rx_lc_word_valid && rx_lc_lcrd2 &&
                                      remote_adv2_seen_q &&
                                      (rx_lc_info[1:0] == 2'd0) &&
                                      ({1'b0, remote_lcrd2_idx_q} == remote_credits2_max_q);

    wire        rx_lc_lbad_valid = rx_lc_word_valid && rx_lc_lbad;
    wire        rx_lc_lgo_valid = rx_lc_word_valid && rx_lc_lgo;
    wire        rx_lc_lgood_adv = rx_lc_word_valid && rx_lc_lgood &&
                                  !adv_received_q;

    // -------------------------------------------------------------------------
    // DPP parser state and combinational next-state logic.
    // -------------------------------------------------------------------------
    localparam logic [1:0] DPP_PAYLOAD = 2'd0;
    localparam logic [1:0] DPP_TAIL    = 2'd1;
    localparam logic [1:0] DPP_DONE    = 2'd2;

    logic [1:0]  dpp_phase_q;
    logic [10:0] dpp_rem_q;
    logic [31:0] dpp_crc_state_q;
    logic [31:0] dpp_crc_rx_q;
    logic [2:0]  dpp_crc_count_q;
    logic [1:0]  dpp_tail_words_q;
    logic        dpp_ok_q;
    logic        dpp_end_ok_q;

    logic [1:0]  dpp_phase_d;
    logic [10:0] dpp_rem_d;
    logic [31:0] dpp_crc_state_d;
    logic [31:0] dpp_crc_rx_d;
    logic [2:0]  dpp_crc_count_d;
    logic [1:0]  dpp_tail_words_d;
    logic        dpp_ok_d;
    logic        dpp_end_ok_d;
    logic        dpp_done_d;
    logic        dpp_out_valid_d;
    logic [31:0] dpp_out_data_d;
    logic [2:0]  dpp_out_bytes_d;
    logic        dpp_out_last_d;

    // Registered protocol-facing DPP outputs.
    logic        rx_dpp_valid_q;
    logic [31:0] rx_dpp_data_q;
    logic        rx_dpp_hi_valid_q;
    logic [31:0] rx_dpp_hi_data_q;
    wire         rx_pair_w = rx_word_hi_valid_q && (dpp_rem_q >= 11'd8);
    logic [2:0]  rx_dpp_bytes_q;
    logic        rx_dpp_last_q;
    logic        rx_dpp_done_q;
    logic        rx_dpp_ok_q;

    always_comb begin
        dpp_phase_d      = dpp_phase_q;
        dpp_rem_d        = dpp_rem_q;
        dpp_crc_state_d  = dpp_crc_state_q;
        dpp_crc_rx_d     = dpp_crc_rx_q;
        dpp_crc_count_d  = dpp_crc_count_q;
        dpp_tail_words_d = dpp_tail_words_q;
        dpp_ok_d         = dpp_ok_q;
        dpp_end_ok_d     = dpp_end_ok_q;
        dpp_done_d       = 1'b0;
        dpp_out_valid_d  = 1'b0;
        dpp_out_data_d   = 32'h0000_0000;
        dpp_out_bytes_d  = 3'd0;
        dpp_out_last_d   = 1'b0;

        if (rx_state_q == RX_DPP_WORD && rx_word_valid_q) begin
            case (dpp_phase_q)
                DPP_PAYLOAD: begin
                    if (dpp_rem_q >= 11'd4) begin
                        dpp_out_valid_d = 1'b1;
                        dpp_out_data_d  = rx_word_data_q;
                        dpp_out_bytes_d = 3'd4;
                        dpp_out_last_d  = dpp_rem_q == (rx_pair_w ? 11'd8 : 11'd4);
                        dpp_crc_state_d = rx_pair_w ?
                            crc32_8byte(dpp_crc_state_q, {rx_word_hi_data_q,rx_word_data_q}) :
                            crc32_4byte(dpp_crc_state_q, rx_word_data_q);
                        dpp_rem_d       = dpp_rem_q - (rx_pair_w ? 11'd8 : 11'd4);
                        if (dpp_out_last_d) begin
                            dpp_phase_d      = DPP_TAIL;
                            dpp_tail_words_d = 2'd0;
                            dpp_crc_count_d  = 3'd0;
                        end
                    end else begin
                        dpp_out_valid_d = 1'b1;
                        dpp_out_data_d  = rx_word_data_q;
                        dpp_out_bytes_d = dpp_rem_q[2:0];
                        dpp_out_last_d  = 1'b1;
                        case (dpp_rem_q[2:0])
                            3'd1: begin
                                dpp_crc_state_d = crc32_1byte(dpp_crc_state_q,
                                                              rx_word_data_q);
                                dpp_crc_rx_d = {8'h00, rx_word_data_q[31:24],
                                                rx_word_data_q[23:16],
                                                rx_word_data_q[15:8]};
                                dpp_crc_count_d = 3'd3;
                            end
                            3'd2: begin
                                dpp_crc_state_d = crc32_2byte(dpp_crc_state_q,
                                                              rx_word_data_q);
                                dpp_crc_rx_d = {16'h0000, rx_word_data_q[31:24],
                                                rx_word_data_q[23:16]};
                                dpp_crc_count_d = 3'd2;
                            end
                            3'd3: begin
                                dpp_crc_state_d = crc32_3byte(dpp_crc_state_q,
                                                              rx_word_data_q);
                                dpp_crc_rx_d = {24'h000000, rx_word_data_q[31:24]};
                                dpp_crc_count_d = 3'd1;
                            end
                            default: ;
                        endcase
                        dpp_rem_d        = 11'd0;
                        dpp_phase_d      = DPP_TAIL;
                        dpp_tail_words_d = 2'd0;
                    end
                end

                DPP_TAIL: begin
                    if (dpp_tail_words_q == 2'd0) begin
                        // First word after the payload contains the remaining
                        // CRC bytes (or the complete CRC word for aligned data).
                        case (dpp_crc_count_q)
                            3'd0: dpp_crc_rx_d = rx_word_data_q;
                            3'd1: dpp_crc_rx_d = {rx_word_data_q[23:16],
                                                  rx_word_data_q[15:8],
                                                  rx_word_data_q[7:0],
                                                  dpp_crc_rx_q[7:0]};
                            3'd2: dpp_crc_rx_d = {rx_word_data_q[15:8],
                                                  rx_word_data_q[7:0],
                                                  dpp_crc_rx_q[15:0]};
                            3'd3: dpp_crc_rx_d = {rx_word_data_q[7:0],
                                                  dpp_crc_rx_q[23:0]};
                            default: ;
                        endcase
                        // The bytes above the CRC are the first END symbols
                        // for unaligned payloads.
                        case (dpp_crc_count_q)
                            3'd1: if (!(rx_word_data_q[31:24] == SYM_END &&
                                        rx_word_ctrl_q == 4'b1000))
                                dpp_end_ok_d = 1'b0;
                            3'd2: if (!(rx_word_data_q[31:16] == {SYM_END, SYM_END} &&
                                        rx_word_ctrl_q == 4'b1100))
                                dpp_end_ok_d = 1'b0;
                            3'd3: if (!(rx_word_data_q[31:8] ==
                                        {SYM_END, SYM_END, SYM_END} &&
                                        rx_word_ctrl_q == 4'b1110))
                                dpp_end_ok_d = 1'b0;
                            default: ;
                        endcase
                        dpp_tail_words_d = 2'd1;
                    end else if (dpp_tail_words_q == 2'd1) begin
                        // Second tail word completes the DPP. The CRC was
                        // computed over the payload bytes; compare it now.
                        case (dpp_crc_count_q)
                            3'd0: if (!(rx_word_data_q == FRAMING_END &&
                                        rx_word_ctrl_q == 4'b1111))
                                dpp_end_ok_d = 1'b0;
                            3'd1: if (!(rx_word_data_q[23:0] ==
                                        {SYM_EPF, SYM_END, SYM_END} &&
                                        rx_word_ctrl_q == 4'b0111))
                                dpp_end_ok_d = 1'b0;
                            3'd2: if (!(rx_word_data_q[15:0] ==
                                        {SYM_EPF, SYM_END} &&
                                        rx_word_ctrl_q == 4'b0011))
                                dpp_end_ok_d = 1'b0;
                            3'd3: if (!(rx_word_data_q[7:0] == SYM_EPF &&
                                        rx_word_ctrl_q == 4'b0001))
                                dpp_end_ok_d = 1'b0;
                            default: ;
                        endcase
                        dpp_ok_d         = (dpp_crc_rx_q ==
                                            crc32_value(dpp_crc_state_q)) &
                                           dpp_end_ok_d;
                        dpp_done_d       = 1'b1;
                        dpp_phase_d      = DPP_DONE;
                        dpp_tail_words_d = 2'd2;
                    end
                end

                default: ;
            endcase
        end
    end

    // -------------------------------------------------------------------------
    // TX FSM.
    // -------------------------------------------------------------------------
    localparam logic [3:0] TX_IDLE        = 4'd0;
    localparam logic [3:0] TX_LC0         = 4'd1;
    localparam logic [3:0] TX_LC1         = 4'd2;
    localparam logic [3:0] TX_HP0         = 4'd3;
    localparam logic [3:0] TX_HP1         = 4'd4;
    localparam logic [3:0] TX_HP2         = 4'd5;
    localparam logic [3:0] TX_HP3         = 4'd6;
    localparam logic [3:0] TX_HP4         = 4'd7;
    localparam logic [3:0] TX_DPP_SOF     = 4'd8;
    localparam logic [3:0] TX_DPP_DATA    = 4'd9;
    localparam logic [3:0] TX_DPP_TAIL1   = 4'd10;
    localparam logic [3:0] TX_DPP_TAIL2   = 4'd11;
    localparam logic [3:0] TX_DPP_ABORT   = 4'd12;

    logic [3:0]  tx_state_q;
    logic [10:0] lc_info_q;
    logic [15:0] tx_crc16_state_q;
    logic [31:0] tx_crc32_state_q;
    logic [31:0] dpp_tail1_q, dpp_tail2_q;
    logic [3:0]  dpp_ctrl1_q, dpp_ctrl2_q;
    logic [2:0]  dpp_b_q;
    logic        packet_active_q;
    logic        tx_dpp_done_q;

    wire [31:0] tx_hp_cur_dw0 = tx_hp_dw0_mem[tx_hp_send_ptr_q];
    wire [31:0] tx_hp_cur_dw1 = tx_hp_dw1_mem[tx_hp_send_ptr_q];
    wire [31:0] tx_hp_cur_dw2 = tx_hp_dw2_mem[tx_hp_send_ptr_q];
    wire        tx_hp_cur_dpp = tx_hp_dpp_mem[tx_hp_send_ptr_q] &
                                ~tx_hp_sent_mem[tx_hp_send_ptr_q];
    // USB 3.2 7.2.4.1.13: in Gen 2 (SSP), a retransmitted DPH (DL=1) must be
    // followed by a 4-byte DPPABORT (EDB) so the receiver's framing parser stays aligned.
    wire        tx_hp_cur_null = gen2_active & tx_hp_dpp_mem[tx_hp_send_ptr_q] &
                                 tx_hp_sent_mem[tx_hp_send_ptr_q];
    wire        tx_hp_cur_t2  = tx_hp_t2_mem[tx_hp_send_ptr_q];
    wire [3:0]  tx_hp_cur_seq = tx_hp_seq_mem[tx_hp_send_ptr_q] & seq_mask_w;
    wire        tx_hp_cur_dl  = tx_hp_sent_mem[tx_hp_send_ptr_q];

    // Registered PHY TX output stage. This breaks the long combinational
    // protocol -> link -> PHY path while preserving the valid/ready contract.
    logic        tx_out_valid_q;
    logic [31:0] tx_out_data_q;
    logic        tx_out_hi_valid_q;
    logic [31:0] tx_out_hi_data_q;
    logic        tx_out_quad_valid_q;
    logic [63:0] tx_out_quad_data_q;
    logic [3:0]  tx_out_ctrl_q;
    logic        tx_out_first_q;
    logic        tx_out_last_q;
    wire         tx_pipe_ready = ~tx_out_valid_q | phy_tx_ready;
    wire         lup_due = u0 & ~lup_pending_q & (tx_state_q == TX_IDLE) &
                           ~tx_out_valid_q & (lup_timer_q == 11'd1249);
    wire         tx_hp_sent_unacked = (tx_hp_count_q > tx_hp_unsent_q);
    wire         hp_pending_wait = u0 & ~(rx_lc_word_valid & (rx_lc_lgood | rx_lc_lbad)) &
                                   (~adv_received_q | tx_hp_sent_unacked);
    // USB 3.2 7.2.4.1.6: CREDIT_HP_TIMER runs when remote Rx Header Buffer
    // credits are below the partner's advertised capacity (not hardcoded 4:
    // hubs/hosts frequently advertise 2..4 credits). Start the timer only
    // when we have sent a header (or are blocked waiting for a credit) and
    // stop once credits recover to the initial post-U0 advertised level or
    // when no credit is missing.
    wire         credit_missing = (remote_credits_q < remote_credits_max_q) ||
                                  (gen2_active && (remote_credits2_q < remote_credits2_max_q));
    wire         credit_wait = u0 & adv_received_q & ~(rx_lc_word_valid & rx_lc_lcrd) &
                               ((remote_credits_q == 3'd0) ||
                                (gen2_active && (remote_credits2_q == 3'd0)) ||
                                credit_missing);
    wire         tx_lau_exit_w = (tx_state_q == TX_LC1) &&
                                 (lc_info_q == LCMD_LAU) && (lgo_kind_q != 2'd0);
    wire         tx_chain_any_w = u0 & ~retransmit_pending_q & tx_pipe_ready &
                                  (((tx_state_q == TX_LC1) & ~tx_lau_exit_w) |
                                   ((tx_state_q == TX_DPP_TAIL1) & (dpp_b_q == 3'd0)) |
                                   (tx_state_q == TX_DPP_TAIL2) |
                                   (tx_state_q == TX_DPP_ABORT));
    wire         tx_chain_lc_w  = tx_chain_any_w |
                                  (u0 & ~retransmit_pending_q & tx_pipe_ready &
                                   (tx_state_q == TX_HP4) & ~tx_hp_cur_dpp & ~tx_hp_cur_null);
    wire         tx_slot_lc_w   = ((tx_state_q == TX_IDLE) & u0) | tx_chain_lc_w;
    // Fast TX LC bypass (active in Gen 2 whenever phy_tx_lc_ready is high AND
    // !u0_rise so the initial u0_rise LGOOD/LCRD load settles cleanly before
    // fast-path pops begin!).
    // Note: keep LGOOD/LBAD strictly ordered by emitting LGOODs first, then
    // LBAD, then LCRD1/LCRD2 — all concurrently with any active TX DPP!
    wire [3:0]   lgood_head_val = lgood_fifo_mem[lgood_rd_ptr_q] & seq_mask_w;
    wire         tx_use_fast_lc_w = WITH_FAST_TX_LC & gen2_active;
    wire         tx_fast_lc_en_w  = tx_use_fast_lc_w & u0 & ~u0_rise & phy_tx_lc_ready;
    wire         tx_fast_lgood_w = tx_fast_lc_en_w & (lgood_count_q != 4'd0);
    wire         tx_fast_lbad_w  = tx_fast_lc_en_w & (lgood_count_q == 4'd0) & lbad_pending_q;
    wire         tx_fast_lcrd1_w = tx_fast_lc_en_w & (lgood_count_q == 4'd0) & ~lbad_pending_q &
                                   (lcrd_pending_q != 3'd0);
    // Limit the backlog in front of host ACK TPs, not the endpoint NumP.
    // Initial advertisements, LGOOD/LBAD and Type 1 remain unthrottled.
    // The ordinary counter and rotating LCRD2 index are the only accounting:
    // held credits remain pending; the fourth one is always eligible. Release
    // all of them after 4.096 us without a full Bulk OUT header, on any other
    // Type 2 traffic, and on U0 exit. No timer is in the payload data path.
    logic [9:0] burst_timer_q;
    always_ff @(posedge clk) begin
        if (rst || link_reset || !u0 || u0_rise || !gen2_active || t2_hold == 0)
            burst_timer_q <= '0;
        else if (rx_hdr_accept && rx_hdr_is_t2)
            burst_timer_q <= (hdr_dw1_q[31:16] == 16'd1024 &&
                              hdr_dw1_q[11:7] == {4'd2,1'b0}) ? 10'd512 : 10'd0;
        else if (burst_timer_q != 0) burst_timer_q <= burst_timer_q - 1'b1;
    end
    wire [2:0] t2_reserve = (burst_timer_q != 0) ? {1'b0,t2_hold} : 3'd0;
    wire         tx_fast_lcrd2_w = tx_fast_lc_en_w & (lgood_count_q == 4'd0) & ~lbad_pending_q &
                                   (lcrd_pending_q == 3'd0) & (lcrd2_pending_q > t2_reserve);
    wire         tx_fast_lc_fire_w = tx_fast_lgood_w | tx_fast_lbad_w |
                                     tx_fast_lcrd1_w | tx_fast_lcrd2_w;
    wire [10:0]  tx_fast_lc_info_w =
        tx_fast_lgood_w ? (LCMD_LGOOD | {7'd0, lgood_head_val}) :
        tx_fast_lbad_w  ? LCMD_LBAD :
        tx_fast_lcrd1_w ? (LCMD_LCRD | {9'd0, lcrd_idx_q}) :
                          (LCMD_LCRD | {8'd0, 1'b1, lcrd2_idx_q});
    wire [4:0]   tx_fast_lc_crc5_w = crc5_11(tx_fast_lc_info_w);
    assign       phy_tx_lc_valid   = tx_fast_lc_fire_w;
    assign       phy_tx_lc_data    = {tx_fast_lc_crc5_w, tx_fast_lc_info_w,
                                      tx_fast_lc_crc5_w, tx_fast_lc_info_w};

    wire         lcrd_sub = tx_fast_lcrd1_w |
                            (tx_slot_lc_w & ~tx_use_fast_lc_w &
                             ~lrty_pending_q & ~lbad_pending_q &
                             ~lau_pending_q & ~lxu_pending_q &
                             (lgood_count_q == 4'd0) &
                             (lcrd_pending_q != 3'd0));
    wire         lcrd2_sub = tx_fast_lcrd2_w |
                             (tx_slot_lc_w & ~tx_use_fast_lc_w &
                              ~lrty_pending_q & ~lbad_pending_q &
                              ~lau_pending_q & ~lxu_pending_q &
                              (lgood_count_q == 4'd0) &
                              (lcrd_pending_q == 3'd0) &
                              (lcrd2_pending_q != 3'd0));
    wire         lgood_pop = tx_fast_lgood_w |
                             (tx_slot_lc_w & ~tx_use_fast_lc_w &
                              ~lrty_pending_q & ~lbad_pending_q &
                              ~lau_pending_q & ~lxu_pending_q &
                              (lgood_count_q != 4'd0));
    wire         lgood_push = (rx_hdr_accept | rx_hdr_dup) & u0;

    // One-word DPP input register. The endpoint payload memory is registered
    // here before the CRC/tail logic, which keeps the endpoint RAM read out of
    // the link-layer CRC-to-output path.
    logic [31:0] dpp_in_data_q;
    logic [31:0] dpp_in_hi_data_q;
    logic        dpp_in_hi_valid_q;
    logic        dpp_in_quad_valid_q;
    logic [63:0] dpp_in_quad_data_q;
    logic [2:0]  dpp_in_bytes_q;
    logic        dpp_in_last_q;
    logic        dpp_in_valid_q;
    wire         dpp_in_consume = (tx_state_q == TX_DPP_DATA) & tx_pipe_ready &
                                  dpp_in_valid_q;
    wire         dpp_in_load = tx_dpp_valid & (~dpp_in_valid_q | dpp_in_consume);
    assign tx_dpp_ready = ~dpp_in_valid_q | dpp_in_consume;

    logic        tx_mux_valid;
    logic [31:0] tx_mux_data;
    logic [3:0]  tx_mux_ctrl;
    logic        tx_mux_first;
    logic        tx_mux_last;

    wire [10:0] hp_lcw_info = {1'b0, tx_hp_cur_dl, 5'b00000, tx_hp_cur_seq};
    wire [15:0] hp_lcw = {crc5_11(hp_lcw_info), hp_lcw_info};
    wire [31:0] hp_tail_word = {hp_lcw, crc16_value(tx_crc16_state_q)};
    wire [10:0] lc_info_sel =
        lrty_pending_q ? LCMD_LRTY :
        (~tx_use_fast_lc_w & lbad_pending_q) ? LCMD_LBAD :
        lau_pending_q ? LCMD_LAU :
        lxu_pending_q ? LCMD_LXU :
        (lgood_count_q != 4'd0) ? (LCMD_LGOOD | {7'd0, lgood_head_val}) :
        (lcrd_pending_q != 3'd0) ? (LCMD_LCRD | {9'd0, lcrd_idx_q}) :
        (lcrd2_pending_q != 3'd0) ? (LCMD_LCRD | {8'd0, 1'b1, lcrd2_idx_q}) : 11'h000;
    wire        lc_pending_any = lrty_pending_q |
                                 lau_pending_q | lxu_pending_q |
                                 (~tx_use_fast_lc_w & (lbad_pending_q |
                                                       (lgood_count_q != 4'd0) |
                                                       (lcrd_pending_q != 3'd0) |
                                                       (lcrd2_pending_q != 3'd0)));
    wire        lpm_idle = u0 & adv_received_q & ~pm_block_q &
                           (tx_hp_count_q == 3'd0) & ~tx_hp_valid &
                           (rx_hp_count_q == 4'd0) & ~dpp_expected_q &
                           (tx_state_q == TX_IDLE) & ~lc_pending_any &
                           ~lbad_wait_q;
    // In USB 3.2 7.2.4.1.1, a received LGOOD/LCRD/LUP/LDN or header resets
    // the 10 us LUP timer only for TX; LUP is sent whenever TX has been idle
    // for 10 us (already handled by lup_timer_q). Also ensure rx_lc_lcrd is
    // accepted even before adv_received_q if host sends LCRD right after LGOOD.
    wire [4:0]  lc_crc5 = crc5_11(lc_info_q);
    wire [31:0] lc_word = {lc_crc5, lc_info_q, lc_crc5, lc_info_q};

    // DPP TX CRC/tail combinational logic.
    logic [31:0] dpp_crc_state_next;
    logic [31:0] dpp_crc_value_next;
    logic [31:0] dpp_word;
    logic [31:0] dpp_tail1;
    logic [31:0] dpp_tail2;
    logic [3:0]  dpp_ctrl1;
    logic [3:0]  dpp_ctrl2;

    always_comb begin
        case (dpp_in_bytes_q)
            3'd1: dpp_crc_state_next = crc32_1byte(tx_crc32_state_q, dpp_in_data_q);
            3'd2: dpp_crc_state_next = crc32_2byte(tx_crc32_state_q, dpp_in_data_q);
            3'd3: dpp_crc_state_next = crc32_3byte(tx_crc32_state_q, dpp_in_data_q);
            3'd4: dpp_crc_state_next = dpp_in_quad_valid_q ?
                crc32_16byte(tx_crc32_state_q, {dpp_in_quad_data_q,dpp_in_hi_data_q,dpp_in_data_q}) :
                dpp_in_hi_valid_q ?
                crc32_8byte(tx_crc32_state_q, {dpp_in_hi_data_q,dpp_in_data_q}) :
                crc32_4byte(tx_crc32_state_q, dpp_in_data_q);
            default: dpp_crc_state_next = tx_crc32_state_q;
        endcase
        dpp_crc_value_next = crc32_value(dpp_crc_state_next);
        dpp_word  = dpp_in_data_q;
        dpp_tail1 = 32'h0000_0000;
        dpp_tail2 = FRAMING_END;
        dpp_ctrl1 = 4'b0000;
        dpp_ctrl2 = 4'b1111;

        if (dpp_in_last_q) begin
            case (dpp_in_bytes_q)
                3'd0: begin
                    dpp_word  = dpp_crc_value_next;
                    dpp_tail1 = FRAMING_END;
                    dpp_ctrl1 = 4'b1111;
                    dpp_tail2 = FRAMING_END;
                    dpp_ctrl2 = 4'b1111;
                end
                3'd4: begin
                    dpp_word  = dpp_in_data_q;
                    dpp_tail1 = dpp_crc_value_next;
                    dpp_ctrl1 = 4'b0000;
                    dpp_tail2 = FRAMING_END;
                    dpp_ctrl2 = 4'b1111;
                end
                3'd1: begin
                    dpp_word  = {dpp_crc_value_next[23:0], dpp_in_data_q[7:0]};
                    dpp_tail1 = {SYM_END, SYM_END, SYM_END, dpp_crc_value_next[31:24]};
                    dpp_ctrl1 = 4'b1110;
                    dpp_tail2 = {24'h000000, SYM_EPF};
                    dpp_ctrl2 = 4'b0001;
                end
                3'd2: begin
                    dpp_word  = {dpp_crc_value_next[15:0], dpp_in_data_q[15:0]};
                    dpp_tail1 = {SYM_END, SYM_END, dpp_crc_value_next[31:16]};
                    dpp_ctrl1 = 4'b1100;
                    dpp_tail2 = {16'h0000, SYM_EPF, SYM_END};
                    dpp_ctrl2 = 4'b0011;
                end
                3'd3: begin
                    dpp_word  = {dpp_crc_value_next[7:0], dpp_in_data_q[23:0]};
                    dpp_tail1 = {SYM_END, dpp_crc_value_next[31:8]};
                    dpp_ctrl1 = 4'b1000;
                    dpp_tail2 = {8'h00, SYM_EPF, SYM_END, SYM_END};
                    dpp_ctrl2 = 4'b0111;
                end
                default: begin
                    dpp_word  = dpp_in_data_q;
                    dpp_tail1 = dpp_crc_value_next;
                    dpp_ctrl1 = 4'b0000;
                    dpp_tail2 = FRAMING_END;
                    dpp_ctrl2 = 4'b1111;
                end
            endcase
        end
    end

    // Protocol-facing TX ready and header FIFO load.
    wire tx_hp_full = (tx_hp_count_q == 3'd4);
    wire load_portcap = u0 & adv_received_q & ~tx_hp_full &
                        ~lbad_pending_q & ~lrty_pending_q & ~retransmit_pending_q &
                        ~pm_block_q &
                        portcap_pending_q;
    wire load_portcfg = u0 & adv_received_q & ~tx_hp_full &
                        ~lbad_pending_q & ~lrty_pending_q & ~retransmit_pending_q &
                        ~pm_block_q &
                        ~portcap_pending_q & portcfg_pending_q;
    assign tx_hp_ready = u0 & adv_received_q & ~tx_hp_full &
                         ~portcap_pending_q & ~portcfg_pending_q &
                         ~pm_block_q &
                         ~lbad_pending_q & ~lrty_pending_q & ~retransmit_pending_q;
    assign tx_hp_busy = tx_hp_full;
    wire load_proto = tx_hp_valid & tx_hp_ready;
    wire tx_hp_load = load_portcap | load_portcfg | load_proto;
    wire [31:0] tx_hp_load_dw0 = load_portcap ? (gen2_active ? 32'h0000_0080 : 32'h0000_0280) :
                                 load_portcfg ? (gen2_active ? 32'h0000_00C0 : 32'h0000_02C0) : tx_hp_dw0;
    wire [31:0] tx_hp_load_dw1 = load_portcap ? (gen2_active ? 32'h0002_0000 : 32'h0002_0004) :
                                 load_portcfg ? 32'h0000_0000 :
                                 stamp_ssp_tt(gen2_active, tx_hp_dw0, tx_hp_dw1);
    wire [31:0] tx_hp_load_dw2 = load_portcap ? 32'h0000_0000 :
                                 load_portcfg ? 32'h0000_0000 : tx_hp_dw2;
    wire tx_hp_load_dpp = load_portcap ? 1'b0 :
                          load_portcfg ? 1'b0 : tx_hp_dpp;
    wire tx_hp_load_t2  = load_portcap ? 1'b0 :
                          load_portcfg ? 1'b0 :
                          is_ssp_type2(gen2_active, tx_hp_load_dw0, tx_hp_load_dw1);
    wire tx_hp_cur_has_credit = tx_hp_cur_t2 ? (remote_credits2_q != 3'd0) :
                                               (remote_credits_q  != 3'd0);
    wire tx_hp_start = adv_received_q & ~retransmit_pending_q &
                       (tx_hp_unsent_q != 3'd0) &
                       tx_hp_cur_has_credit;
    wire tx_hp_send_done    = (tx_state_q == TX_HP4) & tx_pipe_ready;
    // A header finishing on/after LBAD and before LRTY belongs to the
    // discarded suffix. Finish the wire packet, but charge the peer only
    // when we replay it. The LBAD rollback already covers earlier headers.
    wire tx_hp_charge = tx_hp_send_done && !rx_lc_lbad_valid && !retransmit_pending_q;
    wire tx_hp_send_done_t1 = tx_hp_charge & ~tx_hp_cur_t2;
    wire tx_hp_send_done_t2 = tx_hp_charge &  tx_hp_cur_t2;
    wire tx_hp_retransmit = retransmit_pending_q & (adv_received_q | rx_lc_lgood_adv) &
                            (tx_hp_count_q != 3'd0) & (tx_state_q == TX_IDLE);

    // The protocol layer has one payload source. Its DPH may be queued
    // behind a TP, so the current FIFO head cannot tell us whether a
    // payload is outstanding at U0 exit.
    logic tx_payload_owned_q;
    always_ff @(posedge clk) begin
        if (rst_l || !u0)
            tx_payload_owned_q <= 1'b0;
        else if (tx_hp_load && tx_hp_load_dpp)
            tx_payload_owned_q <= 1'b1;
        else if (tx_state_q == TX_DPP_DATA && dpp_in_valid_q &&
                 tx_pipe_ready && dpp_in_last_q)
            tx_payload_owned_q <= 1'b0;
    end

    // Detect how many unacknowledged headers in our TX buffer were already
    // received by the partner before Recovery (USB 3.2 7.2.4.1.13).
    logic [2:0] adv_drop_cnt_w;
    always_comb begin
        adv_drop_cnt_w = 3'd0;
        if (rx_lc_lgood_adv && (tx_hp_count_q != 3'd0)) begin
            if ((tx_hp_count_q >= 3'd4) &&
                (tx_hp_seq_mem[tx_hp_rd_ptr_q + 2'd3] == rx_lc_seq)) begin
                adv_drop_cnt_w = 3'd4;
            end else if ((tx_hp_count_q >= 3'd3) &&
                         (tx_hp_seq_mem[tx_hp_rd_ptr_q + 2'd2] == rx_lc_seq)) begin
                adv_drop_cnt_w = 3'd3;
            end else if ((tx_hp_count_q >= 3'd2) &&
                         (tx_hp_seq_mem[tx_hp_rd_ptr_q + 2'd1] == rx_lc_seq)) begin
                adv_drop_cnt_w = 3'd2;
            end else if (tx_hp_seq_mem[tx_hp_rd_ptr_q] == rx_lc_seq) begin
                adv_drop_cnt_w = 3'd1;
            end
        end
    end
    wire       rx_lc_lgood_adv_drop   = (adv_drop_cnt_w != 3'd0);
    wire [2:0] tx_hp_count_after_drop = tx_hp_count_q - adv_drop_cnt_w;
    wire [1:0] tx_hp_rd_after_drop    = tx_hp_rd_ptr_q + adv_drop_cnt_w[1:0];

    assign link_activity = link_activity_q;

    // -------------------------------------------------------------------------
    // Link control, header, DPP parser and TX scheduler registers.
    // -------------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst_l) begin
            rx_state_q          <= RX_IDLE;
            rx_lc_return_q      <= 1'b0;
            rx_seq_q            <= 4'd0;
            hdr_dw0_q           <= 32'h0000_0000;
            hdr_dw1_q           <= 32'h0000_0000;
            hdr_dw2_q           <= 32'h0000_0000;
            hdr_crc16_state_q   <= 16'hFFFF;
            rx_hp_pulse_q       <= 1'b0;
            rx_hp_presented_q   <= 1'b0;
            dpp_len_q           <= 16'd0;
            dpp_expected_q      <= 1'b0;
            dpp_phase_q         <= DPP_DONE;
            dpp_rem_q           <= 11'd0;
            dpp_crc_state_q     <= 32'hFFFF_FFFF;
            dpp_crc_rx_q        <= 32'h0000_0000;
            dpp_crc_count_q     <= 3'd0;
            dpp_tail_words_q    <= 2'd0;
            dpp_ok_q            <= 1'b0;
            dpp_end_ok_q        <= 1'b0;
            rx_dpp_valid_q      <= 1'b0;
            rx_dpp_data_q       <= 32'h0000_0000;
            rx_dpp_hi_data_q    <= '0;
            rx_dpp_hi_valid_q   <= 1'b0;
            rx_dpp_bytes_q      <= 3'd0;
            rx_dpp_last_q       <= 1'b0;
            rx_dpp_done_q       <= 1'b0;
            rx_dpp_ok_q         <= 1'b0;
            tx_seq_q            <= 4'd0;
            ack_seq_q           <= 4'd0;
            remote_lcrd_idx_q   <= 2'd0;
            remote_lcrd2_idx_q  <= 2'd0;
            lbad_wait_q         <= 1'b0;
            recovery_req_q      <= 1'b0;
            portcap_pending_q   <= 1'b0;
            portcap_sent_q      <= 1'b0;
            portcfg_pending_q   <= 1'b0;
            lgood_pending_q     <= 1'b0;
            lgood_wr_ptr_q      <= 3'd0;
            lgood_rd_ptr_q      <= 3'd0;
            lgood_count_q       <= 4'd0;
            lcrd_pending_q      <= 3'd0;
            lcrd_idx_q          <= 2'd0;
            lcrd2_pending_q     <= 3'd0;
            lcrd2_idx_q         <= 2'd0;
            lbad_pending_q      <= 1'b0;
            lrty_pending_q      <= 1'b0;
            retransmit_pending_q <= 1'b0;
            lup_pending_q       <= 1'b0;
            lau_pending_q       <= 1'b0;
            lxu_pending_q       <= 1'b0;
            pm_block_q          <= 1'b0;
            lgo_kind_q          <= 2'd0;
            lgo_u1_q            <= 1'b0;
            lgo_u2_q            <= 1'b0;
            lgo_u3_q            <= 1'b0;
            lgood_val_q         <= 4'd0;
            u2_timeout_q        <= 8'd0;
            adv_received_q      <= 1'b0;
            link_activity_q     <= 1'b0;
            tx_state_q          <= TX_IDLE;
            lc_info_q           <= 11'h000;
            tx_crc16_state_q    <= 16'hFFFF;
            tx_crc32_state_q    <= 32'hFFFF_FFFF;
            dpp_tail1_q         <= 32'h0000_0000;
            dpp_tail2_q         <= 32'h0000_0000;
            dpp_ctrl1_q         <= 4'b0000;
            dpp_ctrl2_q         <= 4'b0000;
            dpp_b_q             <= 3'd0;
            packet_active_q     <= 1'b0;
            tx_dpp_done_q       <= 1'b0;
        end else begin
            // Defaults: one-cycle pulses.
            rx_hp_pulse_q  <= 1'b0;
            rx_dpp_valid_q <= 1'b0;
            rx_dpp_hi_valid_q <= 1'b0;
            rx_dpp_done_q  <= 1'b0;
            link_activity_q <= 1'b0;
            recovery_req_q <= 1'b0;
            tx_dpp_done_q  <= 1'b0;
            lgo_u1_q       <= 1'b0;
            lgo_u2_q       <= 1'b0;
            lgo_u3_q       <= 1'b0;

            // ----------------------------------------------------------------
            // U0 entry: advertise Rx header sequence and credits.
            // ----------------------------------------------------------------
            if (u0_rise) begin
                lgood_pending_q   <= 1'b1;
                lgood_val_q       <= (rx_seq_q - 4'd1) & seq_mask_w;
                lgood_fifo_mem[3'd0] <= (rx_seq_q - 4'd1) & seq_mask_w;
                lgood_wr_ptr_q    <= 3'd1;
                lgood_rd_ptr_q    <= 3'd0;
                lgood_count_q     <= 4'd1;
                adv_received_q    <= 1'b0;
                remote_lcrd_idx_q <= 2'd0;
                remote_lcrd2_idx_q <= 2'd0;
                if (!portcap_sent_q) begin
                    portcap_pending_q <= 1'b1;
                    portcap_sent_q    <= 1'b1;
                end
                portcfg_pending_q <= 1'b0;
                lbad_pending_q    <= 1'b0;
                lbad_wait_q       <= 1'b0;
                lrty_pending_q    <= 1'b0;
                // On Recovery->U0 re-entry, any unacknowledged TX headers still
                // in the TX buffer must be retransmitted once the partner
                // re-advertises its LGOOD/LCRD credits.
                retransmit_pending_q <= (tx_hp_count_q != 3'd0);
                lup_pending_q     <= 1'b0;
                lau_pending_q     <= 1'b0;
                lxu_pending_q     <= 1'b0;
                pm_block_q        <= 1'b0;
                lgo_kind_q        <= 2'd0;
            end

            if (u0_rise) begin
                // Advertise free Rx Header Buffer credits.
                // Note: if rx_hp_pop_any fires on the exact cycle of u0_rise,
                // account for that pop so we do not under-advertise by 1 credit!
                if (gen2_active) begin
                    lcrd_pending_q  <= 3'd4 - rx_hp_t1_cnt_q + (lcrd_pop_add  ? 3'd1 : 3'd0);
                    lcrd2_pending_q <= 3'd4 - rx_hp_t2_cnt_q + (lcrd2_pop_add ? 3'd1 : 3'd0);
                end else begin
                    lcrd_pending_q  <= 3'd4 - rx_hp_count_q[2:0] + (rx_hp_pop_any ? 3'd1 : 3'd0);
                    lcrd2_pending_q <= 3'd0;
                end
                lcrd_idx_q  <= 2'd0;
                lcrd2_idx_q <= 2'd0;
            end else begin
                begin
                    logic [3:0] nxt_c1, nxt_c2;
                    nxt_c1 = {1'b0, lcrd_pending_q}  + {2'd0, lcrd_inc_w}  - {3'd0, lcrd_sub};
                    nxt_c2 = {1'b0, lcrd2_pending_q} + {2'd0, lcrd2_inc_w} - {3'd0, lcrd2_sub};
                    lcrd_pending_q  <= (nxt_c1 > 4'd4) ? 3'd4 : nxt_c1[2:0];
                    lcrd2_pending_q <= (nxt_c2 > 4'd4) ? 3'd4 : nxt_c2[2:0];
                end
                if (lcrd_sub) lcrd_idx_q <= lcrd_idx_q + 2'd1;
                if (lcrd2_sub) lcrd2_idx_q <= lcrd2_idx_q + 2'd1;

                if (lgood_push && (lgood_count_q < 4'd8)) begin
                    lgood_fifo_mem[lgood_wr_ptr_q] <= rx_hdr_seq;
                    lgood_wr_ptr_q <= lgood_wr_ptr_q + 3'd1;
                end
                if (lgood_pop) begin
                    lgood_rd_ptr_q <= lgood_rd_ptr_q + 3'd1;
                end
                case ({(lgood_push && (lgood_count_q < 4'd8)), lgood_pop})
                    2'b10: lgood_count_q <= lgood_count_q + 4'd1;
                    2'b01: lgood_count_q <= lgood_count_q - 4'd1;
                    default: ;
                endcase
            end

            if (lup_due) begin
                lup_pending_q <= 1'b1;
            end

            // Rx Header Buffer FIFO head handling: LMPs are consumed by the
            // Link Layer; other headers are presented to the Protocol Layer.
            if (lmp_pop && (rx_hp_head_dw0[8:5] == LMP_SUB_PORT_CFG)) begin
                portcfg_pending_q <= 1'b1;
            end
            if (lmp_pop && (rx_hp_head_dw0[8:5] == 4'd2)) begin
                u2_timeout_q <= rx_hp_head_dw0[16:9];
            end
            if (rx_hdr_accept && (rx_hp_count_q == 4'd0) &&
                (rx_hdr_type != TYPE_LMP) && (rx_hdr_type != TYPE_ITP) &&
                !rx_hp_presented_q) begin
                rx_hp_pulse_q     <= 1'b1;
                rx_hp_presented_q <= 1'b1;
            end else if (rx_hp_head_valid && !rx_hp_head_link &&
                         !rx_hp_presented_q) begin
                rx_hp_pulse_q     <= 1'b1;
                rx_hp_presented_q <= 1'b1;
            end
            if (proto_pop) begin
                rx_hp_presented_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // RX parser.
            // ----------------------------------------------------------------
            case (rx_state_q)
                RX_IDLE: begin
                    if (rx_word_valid_q) begin
                        if (rx_word_ctrl_q == 4'hF && rx_word_data_q == FRAMING_SHP) begin
                            hdr_crc16_state_q <= 16'hFFFF;
                            rx_state_q <= RX_HDR_DW0;
                        end else if (rx_word_ctrl_q == 4'hF &&
                                     rx_word_data_q == FRAMING_SLC) begin
                            rx_lc_return_q <= 1'b0;
                            rx_state_q <= RX_LC_WORD;
                        end else if (rx_word_ctrl_q == 4'hF &&
                                     rx_word_data_q == FRAMING_SDP &&
                                     dpp_expected_q) begin
                            dpp_phase_q     <= (dpp_len_q == 16'd0) ?
                                               DPP_TAIL : DPP_PAYLOAD;
                            dpp_rem_q       <= dpp_len_q[10:0];
                            dpp_crc_state_q <= 32'hFFFF_FFFF;
                            dpp_crc_rx_q    <= 32'h0000_0000;
                            dpp_crc_count_q <= 3'd0;
                            dpp_tail_words_q <= 2'd0;
                            dpp_ok_q        <= 1'b1;
                            dpp_end_ok_q    <= 1'b1;
                            rx_state_q      <= RX_DPP_WORD;
                        end
                    end
                end

                RX_HDR_DW0: begin
                    if (rx_word_valid_q) begin
                        hdr_dw0_q         <= rx_word_data_q;
                        hdr_crc16_state_q <= crc16_word(hdr_crc16_state_q,
                                                        rx_word_data_q);
                        rx_state_q <= RX_HDR_DW1;
                    end
                end

                RX_HDR_DW1: begin
                    if (rx_word_valid_q) begin
                        hdr_dw1_q         <= rx_word_data_q;
                        hdr_crc16_state_q <= crc16_word(hdr_crc16_state_q,
                                                        rx_word_data_q);
                        rx_state_q <= RX_HDR_DW2;
                    end
                end

                RX_HDR_DW2: begin
                    if (rx_word_valid_q) begin
                        hdr_dw2_q         <= rx_word_data_q;
                        hdr_crc16_state_q <= crc16_word(hdr_crc16_state_q,
                                                        rx_word_data_q);
                        rx_state_q <= RX_HDR_TAIL;
                    end
                end

                RX_HDR_TAIL: begin
                    if (rx_word_valid_q) begin
                        rx_state_q <= RX_IDLE;
                        if (rx_hdr_bad) begin
                            if (!lbad_wait_q) begin
                                lbad_pending_q <= 1'b1;
                                lbad_wait_q    <= 1'b1;
                            end
                        end else if (rx_hdr_accept) begin
                            rx_seq_q          <= (rx_seq_q + 4'd1) & seq_mask_w;
                            lgood_pending_q   <= 1'b1;
                            lgood_val_q       <= rx_hdr_seq;
                            link_activity_q   <= 1'b1;
                            if (rx_hdr_type == TYPE_DP) begin
                                dpp_len_q      <= hdr_dw1_q[31:16];
                                dpp_expected_q <= 1'b1;
                                rx_state_q     <= RX_WAIT_DPP;
                            end else begin
                                dpp_expected_q <= 1'b0;
                            end
                        end else if (rx_hdr_dup) begin
                            // Duplicate header: re-acknowledge it.
                            lgood_pending_q <= 1'b1;
                            lgood_val_q     <= rx_hdr_seq;
                        end else if (rx_hdr_seq_err || rx_hdr_full_err) begin
                            // Good CRC/framing but unexpected sequence, or
                            // all four Rx Header Buffers occupied.
                            recovery_req_q <= 1'b1;
                        end
                    end
                end

                RX_LC_WORD: begin
                    if (rx_word_valid_q) begin
                        rx_state_q <= rx_lc_return_q ? RX_WAIT_DPP : RX_IDLE;
                        rx_lc_return_q <= 1'b0;
                    end
                end

                RX_WAIT_DPP: begin
                    if (rx_word_valid_q) begin
                        if (rx_word_ctrl_q == 4'hF &&
                            rx_word_data_q == FRAMING_SLC) begin
                            rx_lc_return_q <= 1'b1;
                            rx_state_q <= RX_LC_WORD;
                        end else if (rx_word_ctrl_q == 4'hF &&
                            rx_word_data_q == FRAMING_SDP) begin
                            dpp_phase_q     <= (dpp_len_q == 16'd0) ?
                                               DPP_TAIL : DPP_PAYLOAD;
                            dpp_rem_q       <= dpp_len_q[10:0];
                            dpp_crc_state_q <= 32'hFFFF_FFFF;
                            dpp_crc_rx_q    <= 32'h0000_0000;
                            dpp_crc_count_q <= 3'd0;
                            dpp_tail_words_q <= 2'd0;
                            dpp_ok_q        <= 1'b1;
                            dpp_end_ok_q    <= 1'b1;
                            rx_state_q      <= RX_DPP_WORD;
                        end else if (rx_word_ctrl_q == 4'hF &&
                            rx_word_data_q == FRAMING_EDB) begin
                            // Nullified DPP (DPPABORT): report bad DPP and return to IDLE.
                            rx_dpp_done_q  <= 1'b1;
                            rx_dpp_ok_q    <= 1'b0;
                            dpp_expected_q <= 1'b0;
                            rx_state_q     <= RX_IDLE;
                        end
                    end
                end

                RX_DPP_WORD: begin
                    if (rx_word_valid_q) begin
                        rx_dpp_valid_q <= dpp_out_valid_d;
                        rx_dpp_data_q  <= dpp_out_data_d;
                        rx_dpp_hi_data_q  <= rx_word_hi_data_q;
                        rx_dpp_hi_valid_q <= dpp_out_valid_d && rx_pair_w;
                        rx_dpp_bytes_q <= dpp_out_bytes_d;
                        rx_dpp_last_q  <= dpp_out_last_d;
                        dpp_phase_q     <= dpp_phase_d;
                        dpp_rem_q       <= dpp_rem_d;
                        dpp_crc_state_q <= dpp_crc_state_d;
                        dpp_crc_rx_q    <= dpp_crc_rx_d;
                        dpp_crc_count_q <= dpp_crc_count_d;
                        dpp_tail_words_q <= dpp_tail_words_d;
                        dpp_ok_q        <= dpp_ok_d;
                        dpp_end_ok_q    <= dpp_end_ok_d;
                        if (dpp_done_d) begin
                            rx_dpp_done_q  <= 1'b1;
                            rx_dpp_ok_q    <= dpp_ok_d;
                            dpp_expected_q <= 1'b0;
                            rx_state_q     <= RX_IDLE;
                        end
                    end
                end

                default: rx_state_q <= RX_IDLE;
            endcase

            // ----------------------------------------------------------------
            // Unified Link Command handler (main RX stream OR fast source_lc).
            // ----------------------------------------------------------------
            if (rx_lc_word_valid && rx_lc_ok) begin
                link_activity_q <= 1'b1;
                if (rx_lc_lgood) begin
                    if (!adv_received_q) begin
                        adv_received_q <= 1'b1;
                        ack_seq_q <= (rx_lc_seq + 4'd1) & seq_mask_w;
                        // Advance tx_seq_q whenever the TX buffer is empty
                        // (including if this LGOOD_adv just retired all remaining
                        // buffered headers!).
                        if (tx_hp_count_after_drop == 3'd0) begin
                            tx_seq_q <= (rx_lc_seq + 4'd1) & seq_mask_w;
                        end
                    end else if (rx_lc_lgood_ack) begin
                        ack_seq_q <= (ack_seq_q + 4'd1) & seq_mask_w;
                    end else begin
                        recovery_req_q <= 1'b1;
                    end
                end else if (rx_lc_lcrd1) begin
                    if (rx_lc_info[1:0] == remote_lcrd_idx_q) begin
                        remote_lcrd_idx_q <= remote_lcrd_idx_q + 2'd1;
                    end else if (rx_lc_lcrd_wrap_ok) begin
                        remote_lcrd_idx_q <= 2'd1;
                    end else begin
                        recovery_req_q <= 1'b1;
                    end
                end else if (rx_lc_lcrd2) begin
                    if (rx_lc_info[1:0] == remote_lcrd2_idx_q) begin
                        remote_lcrd2_idx_q <= remote_lcrd2_idx_q + 2'd1;
                    end else if (rx_lc_lcrd2_wrap_ok) begin
                        remote_lcrd2_idx_q <= 2'd1;
                    end else begin
                        recovery_req_q <= 1'b1;
                    end
                end else if (rx_lc_lbad) begin
                    if ((tx_hp_count_q != 3'd0) &&
                        (tx_hp_count_q > tx_hp_unsent_q)) begin
                        lrty_pending_q <= 1'b1;
                        retransmit_pending_q <= 1'b1;
                    end else if (tx_hp_count_q != 3'd0) begin
                        recovery_req_q <= 1'b1;
                    end
                end else if (rx_lc_lrty) begin
                    lbad_wait_q <= 1'b0;
                end else if (rx_lc_lgo && u0 && !pm_block_q) begin
                    if ((rx_lc_lgo_kind == 2'd3) ||
                        (WITH_LPM && lpm_idle)) begin
                        lau_pending_q <= 1'b1;
                        pm_block_q    <= 1'b1;
                        lgo_kind_q    <= rx_lc_lgo_kind;
                    end else begin
                        lxu_pending_q <= 1'b1;
                    end
                end
            end

            // ----------------------------------------------------------------
            // TX header FIFO load flags and sequence number.
            // ----------------------------------------------------------------
            if (load_portcap) portcap_pending_q <= 1'b0;
            if (load_portcfg) portcfg_pending_q <= 1'b0;
            if (tx_hp_load) tx_seq_q <= (tx_seq_q + 4'd1) & seq_mask_w;

            // Retransmission request (the FIFO block resets its send pointer).
            // Wait until adv_received_q (or rx_lc_lgood_adv) AND TX_IDLE; if
            // tx_hp_count_after_drop == 0 (all headers retired), clear anyway.
            // Note: also clear immediately if rx_lc_lgood_adv retires ALL
            // buffered headers even while TX_LC0/LC1 is sending LGOOD/LCRD!
            if (retransmit_pending_q &&
                ((rx_lc_lgood_adv && (tx_hp_count_after_drop == 3'd0)) ||
                 ((adv_received_q || rx_lc_lgood_adv) && (tx_state_q == TX_IDLE)))) begin
                retransmit_pending_q <= 1'b0;
            end
            if (tx_fast_lbad_w) begin
                lbad_pending_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // TX FSM.
            // ----------------------------------------------------------------
            case (tx_state_q)
                TX_IDLE: begin
                    packet_active_q <= 1'b0;
                    if (u0) begin
                        if (lc_pending_any) begin
                            lc_info_q <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_hp_start) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q <= 1'b1;
                            tx_state_q <= TX_HP0;
                        end else if (lup_pending_q) begin
                            lup_pending_q <= 1'b0;
                            lc_info_q     <= LCMD_LUP;
                            tx_state_q    <= TX_LC0;
                        end
                    end
                end

                TX_LC0: begin
                    if (tx_pipe_ready) tx_state_q <= TX_LC1;
                end

                TX_LC1: begin
                    if (tx_pipe_ready) begin
                        if ((lc_info_q == LCMD_LAU) && (lgo_kind_q != 2'd0)) begin
                            case (lgo_kind_q)
                                2'd1: lgo_u1_q <= 1'b1;
                                2'd2: lgo_u2_q <= 1'b1;
                                2'd3: lgo_u3_q <= 1'b1;
                                default: ;
                            endcase
                            lgo_kind_q <= 2'd0;
                            tx_state_q <= TX_IDLE;
                        end else if (tx_chain_any_w && lc_pending_any) begin
                            lc_info_q <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_chain_any_w && tx_hp_start) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q  <= 1'b1;
                            tx_state_q       <= TX_HP0;
                        end else begin
                            tx_state_q <= TX_IDLE;
                        end
                    end
                end

                TX_HP0: begin
                    if (tx_pipe_ready) tx_state_q <= TX_HP1;
                end

                TX_HP1: begin
                    if (tx_pipe_ready) begin
                        tx_crc16_state_q <= crc16_word(tx_crc16_state_q, tx_hp_cur_dw0);
                        tx_state_q <= TX_HP2;
                    end
                end

                TX_HP2: begin
                    if (tx_pipe_ready) begin
                        tx_crc16_state_q <= crc16_word(tx_crc16_state_q, tx_hp_cur_dw1);
                        tx_state_q <= TX_HP3;
                    end
                end

                TX_HP3: begin
                    if (tx_pipe_ready) begin
                        tx_crc16_state_q <= crc16_word(tx_crc16_state_q, tx_hp_cur_dw2);
                        tx_state_q <= TX_HP4;
                    end
                end

                TX_HP4: begin
                    if (tx_pipe_ready) begin
                        if (tx_hp_cur_dpp) begin
                            tx_crc32_state_q <= 32'hFFFF_FFFF;
                            tx_state_q <= TX_DPP_SOF;
                        end else if (tx_hp_cur_null) begin
                            // SSP retransmitted DPH: emit 4-byte DPPABORT (EDB).
                            tx_state_q <= TX_DPP_ABORT;
                        end else if (tx_chain_lc_w && lc_pending_any) begin
                            packet_active_q <= 1'b0;
                            lc_info_q       <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_chain_lc_w && adv_received_q &&
                                     (tx_hp_unsent_q > 3'd1) &&
                                     !gen2_active &&
                                     (remote_credits_q > 3'd1)) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q  <= 1'b1;
                            tx_state_q       <= TX_HP0;
                        end else begin
                            packet_active_q <= 1'b0;
                            tx_state_q <= TX_IDLE;
                        end
                    end
                end

                TX_DPP_SOF: begin
                    if (tx_pipe_ready) tx_state_q <= TX_DPP_DATA;
                end

                TX_DPP_DATA: begin
                    if (dpp_in_valid_q && tx_pipe_ready) begin
                        tx_crc32_state_q <= dpp_crc_state_next;
                        if (dpp_in_last_q) begin
                            dpp_tail1_q <= dpp_tail1;
                            dpp_tail2_q <= dpp_tail2;
                            dpp_ctrl1_q <= dpp_ctrl1;
                            dpp_ctrl2_q <= dpp_ctrl2;
                            dpp_b_q     <= dpp_in_bytes_q;
                            // All payload words are now consumed; release the
                            // protocol DPP source early so the next DPH can be
                            // queued while CRC32/END finish transmitting.
                            tx_dpp_done_q <= 1'b1;
                            tx_state_q  <= TX_DPP_TAIL1;
                        end
                    end
                end

                TX_DPP_TAIL1: begin
                    if (tx_pipe_ready) begin
                        if (dpp_b_q == 3'd0) begin
                            if (tx_chain_any_w && lc_pending_any) begin
                                packet_active_q <= 1'b0;
                                lc_info_q       <= lc_info_sel;
                                if (lrty_pending_q) lrty_pending_q <= 1'b0;
                                else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                                else if (lau_pending_q) lau_pending_q <= 1'b0;
                                else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                                else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                                tx_state_q <= TX_LC0;
                            end else if (tx_chain_any_w && tx_hp_start) begin
                                tx_crc16_state_q <= 16'hFFFF;
                                packet_active_q  <= 1'b1;
                                tx_state_q       <= TX_HP0;
                            end else begin
                                packet_active_q <= 1'b0;
                                tx_state_q <= TX_IDLE;
                            end
                        end else begin
                            tx_state_q <= TX_DPP_TAIL2;
                        end
                    end
                end

                TX_DPP_TAIL2: begin
                    if (tx_pipe_ready) begin
                        if (tx_chain_any_w && lc_pending_any) begin
                            packet_active_q <= 1'b0;
                            lc_info_q       <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_chain_any_w && tx_hp_start) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q  <= 1'b1;
                            tx_state_q       <= TX_HP0;
                        end else begin
                            packet_active_q <= 1'b0;
                            tx_state_q <= TX_IDLE;
                        end
                    end
                end

                TX_DPP_ABORT: begin
                    if (tx_pipe_ready) begin
                        if (tx_chain_any_w && lc_pending_any) begin
                            packet_active_q <= 1'b0;
                            lc_info_q       <= lc_info_sel;
                            if (lrty_pending_q) lrty_pending_q <= 1'b0;
                            else if (lbad_pending_q) lbad_pending_q <= 1'b0;
                            else if (lau_pending_q) lau_pending_q <= 1'b0;
                            else if (lxu_pending_q) lxu_pending_q <= 1'b0;
                            else if (lgood_pending_q) lgood_pending_q <= 1'b0;
                            tx_state_q <= TX_LC0;
                        end else if (tx_chain_any_w && tx_hp_start) begin
                            tx_crc16_state_q <= 16'hFFFF;
                            packet_active_q  <= 1'b1;
                            tx_state_q       <= TX_HP0;
                        end else begin
                            packet_active_q <= 1'b0;
                            tx_state_q <= TX_IDLE;
                        end
                    end
                end

                default: tx_state_q <= TX_IDLE;
            endcase

            if (!u0) begin
                // Keep RX/TX FSMs idle while outside U0 (e.g., during Recovery).
                // Release the payload exactly once, even behind an unsent TP.
                if (tx_payload_owned_q) begin
                    tx_dpp_done_q <= 1'b1;
                end
                // Also abort any in-flight RX DPP so usb3_dpp_fifo receives a
                // bad-DPP completion marker instead of stalling usb3_device_core.
                if (dpp_expected_q) begin
                    rx_dpp_done_q <= 1'b1;
                    rx_dpp_ok_q   <= 1'b0;
                end
                rx_state_q        <= RX_IDLE;
                rx_lc_return_q    <= 1'b0;
                dpp_expected_q    <= 1'b0;
                tx_state_q        <= TX_IDLE;
                packet_active_q   <= 1'b0;
            end

            // ----------------------------------------------------------------
            // PHY TX mux.
            // ----------------------------------------------------------------
        end
    end

    // Four-entry TX header buffer FIFO storage and pointers.
    always_ff @(posedge clk) begin
        if (rst_l) begin
            tx_hp_wr_ptr_q   <= 2'd0;
            tx_hp_rd_ptr_q   <= 2'd0;
            tx_hp_send_ptr_q <= 2'd0;
            tx_hp_count_q    <= 3'd0;
            tx_hp_unsent_q   <= 3'd0;
        end else if (tx_hp_retransmit) begin
            tx_hp_rd_ptr_q   <= tx_hp_rd_after_drop;
            tx_hp_send_ptr_q <= tx_hp_rd_after_drop;
            tx_hp_count_q    <= tx_hp_count_after_drop;
            tx_hp_unsent_q   <= tx_hp_count_after_drop;
        end else begin
            if (tx_hp_load) begin
                tx_hp_dw0_mem[tx_hp_wr_ptr_q] <= tx_hp_load_dw0;
                tx_hp_dw1_mem[tx_hp_wr_ptr_q] <= tx_hp_load_dw1;
                tx_hp_dw2_mem[tx_hp_wr_ptr_q] <= tx_hp_load_dw2;
                tx_hp_dpp_mem[tx_hp_wr_ptr_q] <= tx_hp_load_dpp;
                tx_hp_t2_mem[tx_hp_wr_ptr_q]  <= tx_hp_load_t2;
                tx_hp_seq_mem[tx_hp_wr_ptr_q] <= tx_seq_q;
                tx_hp_sent_mem[tx_hp_wr_ptr_q] <= 1'b0;
                tx_hp_wr_ptr_q <= tx_hp_wr_ptr_q + 2'd1;
            end
            if (tx_hp_send_done) begin
                tx_hp_sent_mem[tx_hp_send_ptr_q] <= 1'b1;
                tx_hp_send_ptr_q <= tx_hp_send_ptr_q + 2'd1;
            end
            // If U0 drops while an unsent DPH+DPP sits in the TX header buffer,
            // its DPP is aborted. Replay as DL=1 + DPPABORT after Recovery.
            if (!u0) begin
                for (int k = 0; k < 4; k++) begin
                    if (tx_hp_dpp_mem[k]) tx_hp_sent_mem[k] <= 1'b1;
                end
            end
            if (rx_lc_lgood_adv_drop) begin
                tx_hp_rd_ptr_q <= tx_hp_rd_after_drop;
                tx_hp_count_q  <= tx_hp_count_after_drop + (tx_hp_load ? 3'd1 : 3'd0);
                // Keep send_ptr/unsent consistent when retiring headers without
                // simultaneous tx_hp_retransmit (e.g. TX_LC0/LC1 still active).
                if (tx_hp_count_after_drop == 3'd0) begin
                    tx_hp_send_ptr_q <= tx_hp_rd_after_drop;
                    tx_hp_unsent_q   <= tx_hp_load ? 3'd1 : 3'd0;
                end else if (tx_hp_unsent_q > tx_hp_count_after_drop) begin
                    tx_hp_send_ptr_q <= tx_hp_rd_after_drop;
                    tx_hp_unsent_q   <= tx_hp_count_after_drop + (tx_hp_load ? 3'd1 : 3'd0);
                end else begin
                    case ({tx_hp_load, tx_hp_send_done})
                        2'b10: tx_hp_unsent_q <= tx_hp_unsent_q + 3'd1;
                        2'b01: tx_hp_unsent_q <= tx_hp_unsent_q - 3'd1;
                        default: ;
                    endcase
                end
            end else begin
                if (rx_lc_lgood_ack) begin
                    tx_hp_rd_ptr_q <= tx_hp_rd_ptr_q + 2'd1;
                end
                case ({tx_hp_load, rx_lc_lgood_ack})
                    2'b10: tx_hp_count_q <= tx_hp_count_q + 3'd1;
                    2'b01: tx_hp_count_q <= tx_hp_count_q - 3'd1;
                    default: ;
                endcase
                case ({tx_hp_load, tx_hp_send_done})
                    2'b10: tx_hp_unsent_q <= tx_hp_unsent_q + 3'd1;
                    2'b01: tx_hp_unsent_q <= tx_hp_unsent_q - 3'd1;
                    default: ;
                endcase
            end
        end
    end

    // Remote Rx Header Buffer credits (Type 1 + SSP Type 2) and LBAD credit rollback.
    wire [3:0] remote_credit_calc =
        {1'b0, remote_credits_q} +
        ((rx_lc_lcrd_valid || rx_lc_lcrd_wrap_ok) ? 4'd1 : 4'd0) +
        (rx_lc_lbad_valid ? {1'b0, lbad_t1_q} : 4'd0) -
        (tx_hp_send_done_t1 ? 4'd1 : 4'd0);

    wire [3:0] remote_credit2_calc =
        {1'b0, remote_credits2_q} +
        ((rx_lc_lcrd2_valid || rx_lc_lcrd2_wrap_ok) ? 4'd1 : 4'd0) +
        (rx_lc_lbad_valid ? {1'b0, lbad_t2_q} : 4'd0) -
        (tx_hp_send_done_t2 ? 4'd1 : 4'd0);

    always_ff @(posedge clk) begin
        if (rst_l) begin
            remote_credits_q      <= 3'd0;
            remote_credits_max_q  <= 3'd0;
            remote_adv_seen_q     <= 1'b0;
            lbad_t1_q             <= 3'd0;
            remote_credits2_q     <= 3'd0;
            remote_credits2_max_q <= 3'd0;
            remote_adv2_seen_q    <= 1'b0;
            lbad_t2_q             <= 3'd0;
        end else if (u0_rise) begin
            remote_credits_q      <= 3'd0;
            remote_credits_max_q  <= 3'd0;
            remote_adv_seen_q     <= 1'b0;
            lbad_t1_q             <= 3'd0;
            remote_credits2_q     <= 3'd0;
            remote_credits2_max_q <= 3'd0;
            remote_adv2_seen_q    <= 1'b0;
            lbad_t2_q             <= 3'd0;
        end else begin
            // Type 1 credits.
            if (remote_credit_calc[3])
                remote_credits_q <= 3'd0;
            else if (remote_credit_calc > 4'd4)
                remote_credits_q <= 3'd4;
            else
                remote_credits_q <= remote_credit_calc[2:0];

            if (!remote_adv_seen_q) begin
                if (rx_lc_lcrd_valid) begin
                    if (remote_credits_max_q < 3'd4)
                        remote_credits_max_q <= remote_credits_max_q + 3'd1;
                    // Do NOT miss tx_hp_send_done_t1 if it coincides with LCRD,
                    // and once all 4 credits (A..D) arrive, advertisement is complete.
                    if (tx_hp_send_done_t1 || (remote_credits_max_q == 3'd3))
                        remote_adv_seen_q <= 1'b1;
                end else if (tx_hp_send_done_t1) begin
                    remote_adv_seen_q <= 1'b1;
                end
            end else if (!remote_credit_calc[3] &&
                         (remote_credit_calc[2:0] > remote_credits_max_q) &&
                         (remote_credit_calc <= 4'd4)) begin
                remote_credits_max_q <= remote_credit_calc[2:0];
            end

            if (rx_lc_lbad_valid || rx_lc_lgood_adv) begin
                lbad_t1_q <= 3'd0;
            end else begin
                case ({tx_hp_send_done_t1, rx_lc_lgood_ack_t1})
                    2'b10: if (lbad_t1_q < 3'd4) lbad_t1_q <= lbad_t1_q + 3'd1;
                    2'b01: if (lbad_t1_q != 3'd0) lbad_t1_q <= lbad_t1_q - 3'd1;
                    default: ;
                endcase
            end

            // Type 2 credits (SSP).
            if (remote_credit2_calc[3])
                remote_credits2_q <= 3'd0;
            else if (remote_credit2_calc > 4'd4)
                remote_credits2_q <= 3'd4;
            else
                remote_credits2_q <= remote_credit2_calc[2:0];

            if (!remote_adv2_seen_q) begin
                if (rx_lc_lcrd2_valid) begin
                    if (remote_credits2_max_q < 3'd4)
                        remote_credits2_max_q <= remote_credits2_max_q + 3'd1;
                    if (tx_hp_send_done_t2 || (remote_credits2_max_q == 3'd3))
                        remote_adv2_seen_q <= 1'b1;
                end else if (tx_hp_send_done_t2) begin
                    remote_adv2_seen_q <= 1'b1;
                end
            end else if (!remote_credit2_calc[3] &&
                         (remote_credit2_calc[2:0] > remote_credits2_max_q) &&
                         (remote_credit2_calc <= 4'd4)) begin
                remote_credits2_max_q <= remote_credit2_calc[2:0];
            end

            if (rx_lc_lbad_valid || rx_lc_lgood_adv) begin
                lbad_t2_q <= 3'd0;
            end else begin
                case ({tx_hp_send_done_t2, rx_lc_lgood_ack_t2})
                    2'b10: if (lbad_t2_q < 3'd4) lbad_t2_q <= lbad_t2_q + 3'd1;
                    2'b01: if (lbad_t2_q != 3'd0) lbad_t2_q <= lbad_t2_q - 3'd1;
                    default: ;
                endcase
            end
        end
    end

    // Eight-entry Rx Header Buffer FIFO storage and pointers.
    always_ff @(posedge clk) begin
        if (rst_l) begin
            rx_hp_wr_ptr_q <= 3'd0;
            rx_hp_rd_ptr_q <= 3'd0;
            rx_hp_count_q  <= 4'd0;
            rx_hp_t1_cnt_q <= 3'd0;
            rx_hp_t2_cnt_q <= 3'd0;
        end else begin
            if (rx_hdr_accept) begin
                rx_hp_dw0_mem[rx_hp_wr_ptr_q] <= hdr_dw0_q;
                rx_hp_dw1_mem[rx_hp_wr_ptr_q] <= hdr_dw1_q;
                rx_hp_dw2_mem[rx_hp_wr_ptr_q] <= hdr_dw2_q;
                rx_hp_t2_mem[rx_hp_wr_ptr_q]  <= rx_hdr_is_t2;
                rx_hp_wr_ptr_q <= rx_hp_wr_ptr_q + 3'd1;
            end
            if (rx_hp_pop_any) begin
                rx_hp_rd_ptr_q <= rx_hp_rd_ptr_q + 3'd1;
            end
            case ({rx_hdr_accept, rx_hp_pop_any})
                2'b10: rx_hp_count_q <= rx_hp_count_q + 4'd1;
                2'b01: rx_hp_count_q <= rx_hp_count_q - 4'd1;
                default: ;
            endcase
            case ({(rx_hdr_accept && !rx_hdr_is_t2), (rx_hp_pop_any && !rx_hp_head_t2)})
                2'b10: rx_hp_t1_cnt_q <= rx_hp_t1_cnt_q + 3'd1;
                2'b01: rx_hp_t1_cnt_q <= rx_hp_t1_cnt_q - 3'd1;
                default: ;
            endcase
            case ({(rx_hdr_accept && rx_hdr_is_t2), (rx_hp_pop_any && rx_hp_head_t2)})
                2'b10: rx_hp_t2_cnt_q <= rx_hp_t2_cnt_q + 3'd1;
                2'b01: rx_hp_t2_cnt_q <= rx_hp_t2_cnt_q - 3'd1;
                default: ;
            endcase
        end
    end

    // -------------------------------------------------------------------------
    // PHY TX output mux (combinational).
    // -------------------------------------------------------------------------
    always_comb begin
        tx_mux_valid = 1'b0;
        tx_mux_data  = 32'h0000_0000;
        tx_mux_ctrl  = 4'b0000;
        tx_mux_first = 1'b0;
        tx_mux_last  = 1'b0;

        case (tx_state_q)
            TX_LC0: begin
                tx_mux_valid = 1'b1;
                tx_mux_first = 1'b1;
                tx_mux_data  = FRAMING_SLC;
                tx_mux_ctrl  = 4'hF;
            end
            TX_LC1: begin
                tx_mux_valid = 1'b1;
                tx_mux_last  = 1'b1;
                tx_mux_data  = lc_word;
                tx_mux_ctrl  = 4'h0;
            end
            TX_HP0: begin
                tx_mux_valid = 1'b1;
                tx_mux_first = 1'b1;
                tx_mux_data  = FRAMING_SHP;
                tx_mux_ctrl  = 4'hF;
            end
            TX_HP1: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = tx_hp_cur_dw0;
                tx_mux_ctrl  = 4'h0;
            end
            TX_HP2: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = tx_hp_cur_dw1;
                tx_mux_ctrl  = 4'h0;
            end
            TX_HP3: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = tx_hp_cur_dw2;
                tx_mux_ctrl  = 4'h0;
            end
            TX_HP4: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = hp_tail_word;
                tx_mux_ctrl  = 4'h0;
                tx_mux_last  = ~tx_hp_cur_dpp & ~tx_hp_cur_null;
            end
            TX_DPP_SOF: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = FRAMING_SDP;
                tx_mux_ctrl  = 4'hF;
            end
            TX_DPP_DATA: begin
                tx_mux_valid = dpp_in_valid_q;
                tx_mux_data  = dpp_word;
                tx_mux_ctrl  = 4'h0;
            end
            TX_DPP_TAIL1: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = dpp_tail1_q;
                tx_mux_ctrl  = dpp_ctrl1_q;
                tx_mux_last  = (dpp_b_q == 3'd0);
            end
            TX_DPP_TAIL2: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = dpp_tail2_q;
                tx_mux_ctrl  = dpp_ctrl2_q;
                tx_mux_last  = 1'b1;
            end
            TX_DPP_ABORT: begin
                tx_mux_valid = 1'b1;
                tx_mux_data  = FRAMING_EDB;
                tx_mux_ctrl  = 4'hF;
                tx_mux_last  = 1'b1;
            end
            default: ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst_l || !u0) begin
            tx_out_valid_q <= 1'b0;
            tx_out_data_q  <= 32'h0000_0000;
            tx_out_hi_valid_q <= 1'b0;
            tx_out_hi_data_q <= '0;
            tx_out_quad_valid_q <= 1'b0;
            tx_out_quad_data_q <= '0;
            tx_out_ctrl_q  <= 4'b0000;
            tx_out_first_q <= 1'b0;
            tx_out_last_q  <= 1'b0;
        end else if (tx_pipe_ready) begin
            tx_out_valid_q <= tx_mux_valid;
            tx_out_data_q  <= tx_mux_data;
            tx_out_hi_valid_q <= (tx_state_q == TX_DPP_DATA) && dpp_in_valid_q && dpp_in_hi_valid_q;
            tx_out_hi_data_q <= dpp_in_hi_data_q;
            tx_out_quad_valid_q <= (tx_state_q == TX_DPP_DATA) && dpp_in_valid_q && dpp_in_quad_valid_q;
            tx_out_quad_data_q <= dpp_in_quad_data_q;
            tx_out_ctrl_q  <= tx_mux_ctrl;
            tx_out_first_q <= tx_mux_first;
            tx_out_last_q  <= tx_mux_last;
        end
    end

    always_ff @(posedge clk) begin
        if (rst_l || !u0) begin
            dpp_in_valid_q <= 1'b0;
            dpp_in_data_q  <= 32'h0000_0000;
            dpp_in_hi_valid_q <= 1'b0;
            dpp_in_quad_valid_q <= 1'b0;
            dpp_in_quad_data_q <= '0;
            dpp_in_hi_data_q <= '0;
            dpp_in_bytes_q <= 3'd0;
            dpp_in_last_q  <= 1'b0;
        end else if (dpp_in_load) begin
            dpp_in_valid_q <= 1'b1;
            dpp_in_data_q  <= tx_dpp_data;
            dpp_in_hi_valid_q <= gen2_active && tx_dpp_hi_valid && (tx_dpp_bytes == 3'd4);
            dpp_in_quad_valid_q <= gen2_active && tx_dpp_hi_valid && tx_dpp_quad_valid && (tx_dpp_bytes == 3'd4);
            dpp_in_quad_data_q <= tx_dpp_quad_data;
            dpp_in_hi_data_q <= tx_dpp_hi_data;
            dpp_in_bytes_q <= tx_dpp_bytes;
            dpp_in_last_q  <= tx_dpp_last;
        end else if (dpp_in_consume) begin
            dpp_in_valid_q <= 1'b0;
        end
    end

    // U0 keep-alive: LUP after 10 us with no Link Command/Header Packet
    // activity (7.5.6.1). At 125 MHz this is 1250 cycles.
    always_ff @(posedge clk) begin
        if (rst_l) begin
            lup_timer_q <= 11'd0;
        end else if (!u0 || (tx_state_q != TX_IDLE) || tx_out_valid_q ||
                     lup_pending_q) begin
            lup_timer_q <= 11'd0;
        end else if (lup_timer_q == 11'd1249) begin
            lup_timer_q <= 11'd0;
        end else begin
            lup_timer_q <= lup_timer_q + 11'd1;
        end
    end

    // PENDING_HP_TIMER: 10 us in SS (1250 cycles); extended by +272 cycles in
    // SSP (1522 cycles) to cover Gen 2 store-and-forward 1024B DPP buffering.
    // In SSP with back-to-back 1024B Bulk IN bursts (store-and-forward 272 cyc
    // each + host RX/LGOOD turnaround), allow 2500 cycles (20 us) before forcing
    // local Recovery so queued Bulk IN bursts never trigger a false timeout!
    wire [11:0] hp_pending_limit_w = gen2_active ? 12'd2499 : 12'd1249;
    always_ff @(posedge clk) begin
        if (rst_l) begin
            hp_pending_timer_q <= 12'd0;
            hp_pending_done_q  <= 1'b0;
        end else if (!hp_pending_wait || u0_rise) begin
            hp_pending_timer_q <= 12'd0;
            hp_pending_done_q  <= 1'b0;
        end else if (hp_pending_timer_q >= hp_pending_limit_w) begin
            hp_pending_timer_q <= 12'd0;
            hp_pending_done_q  <= 1'b1;
        end else begin
            hp_pending_timer_q <= hp_pending_timer_q + 12'd1;
        end
    end

    // CREDIT_HP_TIMER (5 ms): Remote Rx Header Buffer credits missing.
    always_ff @(posedge clk) begin
        if (rst_l) begin
            credit_timer_q <= 20'd0;
            credit_done_q  <= 1'b0;
        end else if (!credit_wait || u0_rise) begin
            credit_timer_q <= 20'd0;
            credit_done_q  <= 1'b0;
        end else if (credit_timer_q == 20'd624999) begin
            credit_timer_q <= 20'd0;
            credit_done_q  <= 1'b1;
        end else begin
            credit_timer_q <= credit_timer_q + 20'd1;
        end
    end

    assign recovery_req = recovery_req_q | hp_pending_done_q | credit_done_q;
    assign tx_dpp_done  = tx_dpp_done_q;
    assign lgo_u1       = lgo_u1_q;
    assign lgo_u2       = lgo_u2_q;
    assign lgo_u3       = lgo_u3_q;
    assign lpma         = rx_lc_word_valid & rx_lc_lpma & pm_block_q;
    // Register tx_pending to break the protocol -> link -> LTSSM critical path.
    logic tx_pending_q;
    always_ff @(posedge clk) begin
        if (rst_l)
            tx_pending_q <= 1'b0;
        else
            tx_pending_q <= tx_hp_valid | (tx_hp_count_q != 3'd0) |
                            portcap_pending_q | portcfg_pending_q |
                            lbad_pending_q | lrty_pending_q;
    end
    assign tx_pending   = tx_pending_q;
    assign u2_timeout   = u2_timeout_q;

    assign phy_tx_valid = tx_out_valid_q;
    assign phy_tx_data  = tx_out_data_q;
    assign phy_tx_hi_valid = tx_out_hi_valid_q;
    assign phy_tx_hi_data  = tx_out_hi_data_q;
    assign phy_tx_quad_valid = tx_out_quad_valid_q;
    assign phy_tx_quad_data = tx_out_quad_data_q;
    assign phy_tx_ctrl  = tx_out_ctrl_q;
    assign phy_tx_first = tx_out_first_q;
    assign phy_tx_last  = tx_out_last_q;

    // Protocol-facing outputs.
    assign rx_hp_valid = rx_hp_pulse_q;
    assign rx_hp_dw0   = rx_hp_head_dw0;
    assign rx_hp_dw1   = rx_hp_head_dw1;
    assign rx_hp_dw2   = rx_hp_head_dw2;
    assign rx_dpp_valid = rx_dpp_valid_q;
    assign rx_dpp_data  = rx_dpp_data_q;
    assign rx_dpp_hi_valid = rx_dpp_hi_valid_q;
    assign rx_dpp_hi_data  = rx_dpp_hi_data_q;
    assign rx_dpp_bytes = rx_dpp_bytes_q;
    assign rx_dpp_last  = rx_dpp_last_q;
    assign rx_dpp_done  = rx_dpp_done_q;
    assign rx_dpp_ok    = rx_dpp_ok_q;

endmodule

`default_nettype wire

// ===== rtl/common/usb3_ep0_rom.sv =====
//==============================================================================
// Module Name  : usb3_ep0_rom
// Description  : EP0 descriptor ROM (64 x 32-bit, little-endian bytes).
//                Supports both Gen 1 (WITH_SSP=0, 22-byte BOS) and Gen 2x1
//                SuperSpeedPlus (WITH_SSP=1, 42-byte BOS with 20-byte
//                SuperSpeedPlus USB Device Capability advertising 10 Gbps
//                Symmetric RX/TX Sublink Speed Attributes).
//
//                Word base offsets (64 x 32-bit):
//                ENABLE_CDC = 0 (Vendor Bulk, PID 0x605A):
//                   0 : Device descriptor (18 B)
//                   5 : Configuration descriptor (44 B)
//                  16 : BOS descriptor (22 B when WITH_SSP=0, 42 B when WITH_SSP=1)
//                  27 : String 0 (LANGID, 4 B)  [22 when WITH_SSP=0]
//                  28 : String 1 ("TubeChip", 18 B) [23 when WITH_SSP=0]
//                  33 : String 2 ("USB3-10G-Device" / "USB3-G5-Device", 30-32 B) [28 when WITH_SSP=0]
//                  41 : String 3 ("0001", 10 B) [36 when WITH_SSP=0]
//
//                ENABLE_CDC = 1 (CDC-ACM Serial, PID 0x605C, Class 02/02/01):
//                   0 : Device descriptor (18 B)
//                   5 : Configuration descriptor (85 B)
//                  27 : BOS descriptor (22 B when WITH_SSP=0, 42 B when WITH_SSP=1)
//                  38 : String 0 (LANGID, 4 B)  [33 when WITH_SSP=0]
//                  39 : String 1 ("TubeChip", 18 B) [34 when WITH_SSP=0]
//                  44 : String 2 ("USB3-CDC-Serial", 32 B) [39 when WITH_SSP=0]
//                  52 : String 3 ("0001", 10 B) [47 when WITH_SSP=0]
// Clock Domain : combinational (pure ROM).
// Reset Type   : none.
// Latency      : 0 cycles.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_ep0_rom #(
    parameter bit WITH_LPM   = 1'b1,
    parameter int MAX_BURST  = 8,
    parameter bit ENABLE_CDC = 1'b0,
    parameter bit WITH_SSP   = 1'b0
) (
    input  wire [5:0]   addr,
    output logic [31:0] data
);
    localparam logic [7:0] MAX_BURST_M1 = (MAX_BURST - 1);

    // 42-byte SSP BOS descriptor words (little-endian):
    //   w0: 05 0F 2A 00        -> 32'h002A_0F05 (wTotalLength=42, BOS)
    //   w1: 03 07 10 02        -> 32'h0210_0703 (bNumDeviceCaps=3, USB2 Ext Cap)
    //   w2: 00 00 00 00        -> 32'h0000_0000
    //   w3: 0A 10 03 00        -> 32'h0003_100A (SS Cap)
    //   w4: 08 00 03 <u1>      -> WITH_LPM ? 32'h0A03_0008 : 32'h0003_0008
    //   w5: <u2_lo> <u2_hi> 14 10 -> WITH_LPM ? 32'h1014_07FF : 32'h1014_0000
    //   w6: 0A 00 01 00        -> 32'h0001_000A (SSP Cap type=0x0A, bmAttr=0x00000001)
    //   w7: 00 00 00 11        -> 32'h1100_0000 (wFuncSupport=0x1100: MinRx=1, MinTx=1)
    //   w8: 00 00 30 40        -> 32'h4030_0000 (wReserved=0, SSA0 RX low16=0x4030)
    //   w9: 0A 00 B0 40        -> 32'h40B0_000A (SSA0 RX hi16=10Gbps, SSA1 TX low16=0x40B0)
    //  w10: 0A 00 00 00        -> 32'h0000_000A (SSA1 TX hi16=10Gbps)

    always_comb begin
        data = 32'h0000_0000;
        if (!ENABLE_CDC) begin
            if (!WITH_SSP) begin
                case (addr)
                    // Device descriptor (18 B), PID 0x605A
                    6'd0:  data = 32'h03200112;
                    6'd1:  data = 32'h09000000;
                    6'd2:  data = 32'h605a1d50;
                    6'd3:  data = 32'h02010100;
                    6'd4:  data = 32'h00000103;
                    // Configuration descriptor (44 B): IF0 Vendor Bulk (EP1 IN, EP2 OUT)
                    6'd5:  data = 32'h002c0209;
                    6'd6:  data = 32'hc0000101;
                    6'd7:  data = 32'h00040900;
                    6'd8:  data = 32'h00ff0200;
                    6'd9:  data = 32'h05070000;
                    6'd10: data = 32'h04000281;
                    6'd11: data = {MAX_BURST_M1, 24'h300600};
                    6'd12: data = 32'h07000000;
                    6'd13: data = 32'h00020205;
                    6'd14: data = 32'h30060004;
                    6'd15: data = {24'h000000, MAX_BURST_M1};
                    // BOS descriptor (22 B)
                    6'd16: data = 32'h00160f05;
                    6'd17: data = 32'h02100702;
                    6'd18: data = 32'h00000002;
                    6'd19: data = 32'h0003100a;
                    6'd20: data = WITH_LPM ? 32'h0A030008 : 32'h00030008;
                    6'd21: data = WITH_LPM ? 32'h000007FF : 32'h00000000;
                    // String 0..3
                    6'd22: data = 32'h04090304;
                    6'd23: data = 32'h00540312;
                    6'd24: data = 32'h00620075;
                    6'd25: data = 32'h00430065;
                    6'd26: data = 32'h00690068;
                    6'd27: data = 32'h00000070;
                    6'd28: data = 32'h0055031e;
                    6'd29: data = 32'h00420053;
                    6'd30: data = 32'h002d0033;
                    6'd31: data = 32'h00350047;
                    6'd32: data = 32'h0044002d;
                    6'd33: data = 32'h00760065;
                    6'd34: data = 32'h00630069;
                    6'd35: data = 32'h00000065;
                    6'd36: data = 32'h0030030a;
                    6'd37: data = 32'h00300030;
                    6'd38: data = 32'h00000031;
                    default: data = 32'h00000000;
                endcase
            end else begin
                case (addr)
                    // Device descriptor (18 B), PID 0x605A, bcdUSB 0x0320
                    6'd0:  data = 32'h03200112;
                    6'd1:  data = 32'h09000000;
                    6'd2:  data = 32'h605a1d50;
                    6'd3:  data = 32'h02010100;
                    6'd4:  data = 32'h00000103;
                    // Configuration descriptor (44 B)
                    6'd5:  data = 32'h002c0209;
                    6'd6:  data = 32'hc0000101;
                    6'd7:  data = 32'h00040900;
                    6'd8:  data = 32'h00ff0200;
                    6'd9:  data = 32'h05070000;
                    6'd10: data = 32'h04000281;
                    6'd11: data = {MAX_BURST_M1, 24'h300600};
                    6'd12: data = 32'h07000000;
                    6'd13: data = 32'h00020205;
                    6'd14: data = 32'h30060004;
                    6'd15: data = {24'h000000, MAX_BURST_M1};
                    // BOS descriptor (42 B, with 20 B SuperSpeedPlus 10 Gbps Capability)
                    6'd16: data = 32'h002a0f05;
                    6'd17: data = 32'h02100703;
                    6'd18: data = 32'h00000000;
                    6'd19: data = 32'h0003100a;
                    6'd20: data = WITH_LPM ? 32'h0A030008 : 32'h00030008;
                    6'd21: data = WITH_LPM ? 32'h101407FF : 32'h10140000;
                    6'd22: data = 32'h0001000a;
                    6'd23: data = 32'h11000000;
                    6'd24: data = 32'h40300000;
                    6'd25: data = 32'h40b0000a;
                    6'd26: data = 32'h0000000a;
                    // String 0..3 (shifted by +5 words for 42B BOS)
                    6'd27: data = 32'h04090304;
                    6'd28: data = 32'h00540312;
                    6'd29: data = 32'h00620075;
                    6'd30: data = 32'h00430065;
                    6'd31: data = 32'h00690068;
                    6'd32: data = 32'h00000070;
                    // String 2 ("USB3-10G-Device", 32 B)
                    6'd33: data = 32'h00550320;
                    6'd34: data = 32'h00420053;
                    6'd35: data = 32'h002d0033;
                    6'd36: data = 32'h00300031;
                    6'd37: data = 32'h002d0047;
                    6'd38: data = 32'h00650044;
                    6'd39: data = 32'h00690076;
                    6'd40: data = 32'h00650063;
                    // String 3 ("0001", 10 B)
                    6'd41: data = 32'h0030030a;
                    6'd42: data = 32'h00300030;
                    6'd43: data = 32'h00000031;
                    default: data = 32'h00000000;
                endcase
            end
        end else begin
            if (!WITH_SSP) begin
                case (addr)
                    // Device descriptor (18 B): standalone CDC-ACM (02/02/01), PID 0x605C
                    6'd0:  data = 32'h03200112;
                    6'd1:  data = 32'h09010202;
                    6'd2:  data = 32'h605c1d50;
                    6'd3:  data = 32'h02010100;
                    6'd4:  data = 32'h00000103;
                    // Configuration descriptor (85 B, 2 interfaces)
                    6'd5:  data = 32'h00550209;
                    6'd6:  data = 32'hc0000102;
                    6'd7:  data = 32'h00040900;
                    6'd8:  data = 32'h02020100;
                    6'd9:  data = 32'h24050001;
                    6'd10: data = 32'h05011000;
                    6'd11: data = 32'h01000124;
                    6'd12: data = 32'h02022404;
                    6'd13: data = 32'h00062405;
                    6'd14: data = 32'h83050701;
                    6'd15: data = 32'h08001003;
                    6'd16: data = 32'h00003006;
                    6'd17: data = 32'h04090010;
                    6'd18: data = 32'h0a020001;
                    6'd19: data = 32'h07000000;
                    6'd20: data = 32'h00028105;
                    6'd21: data = 32'h30060004;
                    6'd22: data = {24'h000000, MAX_BURST_M1};
                    6'd23: data = 32'h02020507;
                    6'd24: data = 32'h06000400;
                    6'd25: data = {16'h0000, MAX_BURST_M1, 8'h30};
                    6'd26: data = 32'h00000000;
                    // BOS descriptor (22 B)
                    6'd27: data = 32'h00160f05;
                    6'd28: data = 32'h02100702;
                    6'd29: data = 32'h00000002;
                    6'd30: data = 32'h0003100a;
                    6'd31: data = WITH_LPM ? 32'h0A030008 : 32'h00030008;
                    6'd32: data = WITH_LPM ? 32'h000007FF : 32'h00000000;
                    // String 0..3
                    6'd33: data = 32'h04090304;
                    6'd34: data = 32'h00540312;
                    6'd35: data = 32'h00620075;
                    6'd36: data = 32'h00430065;
                    6'd37: data = 32'h00690068;
                    6'd38: data = 32'h00000070;
                    6'd39: data = 32'h00550320;
                    6'd40: data = 32'h00420053;
                    6'd41: data = 32'h002d0033;
                    6'd42: data = 32'h00440043;
                    6'd43: data = 32'h002d0043;
                    6'd44: data = 32'h00650053;
                    6'd45: data = 32'h00690072;
                    6'd46: data = 32'h006c0061;
                    6'd47: data = 32'h0030030a;
                    6'd48: data = 32'h00300030;
                    6'd49: data = 32'h00000031;
                    default: data = 32'h00000000;
                endcase
            end else begin
                case (addr)
                    // Device descriptor (18 B): standalone CDC-ACM (02/02/01), PID 0x605C
                    6'd0:  data = 32'h03200112;
                    6'd1:  data = 32'h09010202;
                    6'd2:  data = 32'h605c1d50;
                    6'd3:  data = 32'h02010100;
                    6'd4:  data = 32'h00000103;
                    // Configuration descriptor (85 B, 2 interfaces)
                    6'd5:  data = 32'h00550209;
                    6'd6:  data = 32'hc0000102;
                    6'd7:  data = 32'h00040900;
                    6'd8:  data = 32'h02020100;
                    6'd9:  data = 32'h24050001;
                    6'd10: data = 32'h05011000;
                    6'd11: data = 32'h01000124;
                    6'd12: data = 32'h02022404;
                    6'd13: data = 32'h00062405;
                    6'd14: data = 32'h83050701;
                    6'd15: data = 32'h08001003;
                    6'd16: data = 32'h00003006;
                    6'd17: data = 32'h04090010;
                    6'd18: data = 32'h0a020001;
                    6'd19: data = 32'h07000000;
                    6'd20: data = 32'h00028105;
                    6'd21: data = 32'h30060004;
                    6'd22: data = {24'h000000, MAX_BURST_M1};
                    6'd23: data = 32'h02020507;
                    6'd24: data = 32'h06000400;
                    6'd25: data = {16'h0000, MAX_BURST_M1, 8'h30};
                    6'd26: data = 32'h00000000;
                    // BOS descriptor (42 B, with 20 B SuperSpeedPlus 10 Gbps Capability)
                    6'd27: data = 32'h002a0f05;
                    6'd28: data = 32'h02100703;
                    6'd29: data = 32'h00000000;
                    6'd30: data = 32'h0003100a;
                    6'd31: data = WITH_LPM ? 32'h0A030008 : 32'h00030008;
                    6'd32: data = WITH_LPM ? 32'h101407FF : 32'h10140000;
                    6'd33: data = 32'h0001000a;
                    6'd34: data = 32'h11000000;
                    6'd35: data = 32'h40300000;
                    6'd36: data = 32'h40b0000a;
                    6'd37: data = 32'h0000000a;
                    // String 0..3 (shifted by +5 words for 42B BOS)
                    6'd38: data = 32'h04090304;
                    6'd39: data = 32'h00540312;
                    6'd40: data = 32'h00620075;
                    6'd41: data = 32'h00430065;
                    6'd42: data = 32'h00690068;
                    6'd43: data = 32'h00000070;
                    6'd44: data = 32'h00550320;
                    6'd45: data = 32'h00420053;
                    6'd46: data = 32'h002d0033;
                    6'd47: data = 32'h00440043;
                    6'd48: data = 32'h002d0043;
                    6'd49: data = 32'h00650053;
                    6'd50: data = 32'h00690072;
                    6'd51: data = 32'h006c0061;
                    6'd52: data = 32'h0030030a;
                    6'd53: data = 32'h00300030;
                    6'd54: data = 32'h00000031;
                    default: data = 32'h00000000;
                endcase
            end
        end
    end
endmodule

`default_nettype wire

// ===== rtl/common/usb3_ep0_handler.sv =====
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

// ===== rtl/common/usb3_device_core.sv =====
//==============================================================================
// Module Name  : usb3_device_core
// Description  : USB 3.2 device protocol core with optional Gen2 Bulk pairs.
//                - Instantiates the hand-written link layer.
//                - EP0 control endpoint with the standard device requests needed
//                  for enumeration (GET_DESCRIPTOR, SET_ADDRESS,
//                  SET_CONFIGURATION, GET_STATUS, GET_CONFIGURATION,
//                  GET_INTERFACE, SET_INTERFACE, SET/CLEAR_FEATURE),
//                  vendor IN/OUT requests, optional CDC-ACM class requests,
//                  multi-packet control data stages and EP1/EP2/EP3
//                  ENDPOINT_HALT.
//                - Bulk OUT endpoint (EP2) with MAX_BURST (8/16) 1024-byte
//                  packet slots; each DPP is acknowledged with the free-slot
//                  count and slots are drained to the user stream.
//                - Bulk IN endpoint (EP1) with MAX_BURST (8/16) 1024-byte
//                  packet slots; supports Seq/NumP windows, multi-DPH bursts,
//                  EOB, short packets, NRDY/ERDY flow control and optional
//                  automatic ZLP after exact 1024-byte CDC-ACM packets.
//                - Optional CDC-ACM Interrupt IN endpoint (EP3) with NRDY
//                  notification behavior and CDC class request handling.
//                - TX response arbitration for TP/DP headers and their DPPs.
//                  TP jobs may occupy the four TX header buffers; DP jobs hold
//                  their DPP source until the link layer reports tx_dpp_done.
//                - Received DPP payloads and end markers are queued in a
//                  2048-entry FIFO so multiple consecutive DPHs can be accepted
//                  while the protocol layer processes one DPP at a time.
//                - Descriptor ROM provided by usb3_ep0_rom.
//                - Exposes link-layer LGO_U1/U2/U3 handshakes and remote
//                  wakeup request (SET_FEATURE DEVICE_REMOTE_WAKEUP plus
//                  pending Bulk IN data).
//                - Reference-style EP0 class/vendor handler interface
//                  (req_setup/req_valid, req_stall, req_in, req_out, req_done).
//                  The handler can return up to 2048 bytes (512 words); the
//                  reference buffer is 512 bytes (128 words).
//                Limitations: complete Bulk retry edge cases, HotReset.Exit,
//                Compliance patterns and Loopback master remain incomplete.
// Clock Domain : sys_clk (125 MHz).
// Reset Type   : rst or link_reset, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_device_core #(
    parameter bit WITH_LPM            = 1'b1,
    parameter int MAX_BURST           = 8,
    parameter int BULK_IN_IDLE_CYCLES = 64,
    parameter bit ENABLE_CDC          = 1'b0,
    parameter int CDC_ZLP_IDLE_CYCLES = 12500,
    parameter bit WITH_SSP            = 1'b0,
    parameter bit WITH_FAST_TX_LC     = 1'b0,
    parameter bit WIDE_BULK           = 1'b0,
    parameter logic [1:0] BULK_T2_HOLD = 2'd0,
    parameter bit QUAD_TX = 1'b0
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        link_reset,
    input  wire        u0,
    input  wire        gen2_active,

    // PHY link interface.
    input  wire        phy_rx_valid,
    input  wire [31:0] phy_rx_data,
    input  wire [3:0]  phy_rx_ctrl,
    input  wire        phy_lc_valid,
    output wire        phy_lc_ready,
    input  wire [31:0] phy_lc_data,
    output wire        phy_tx_valid,
    input  wire        phy_tx_ready,
    output wire [31:0] phy_tx_data,
    output wire [3:0]  phy_tx_ctrl,
    output wire        phy_tx_first,
    output wire        phy_tx_last,
    output wire        phy_tx_lc_valid,
    input  wire        phy_tx_lc_ready = 1'b0,
    output wire [31:0] phy_tx_lc_data,

    // User endpoint streams. Only the final beat may have a partial keep;
    // valid bytes are contiguous starting at byte zero.
    output wire        bulk_out_valid,
    input  wire        bulk_out_ready,
    output wire [(WIDE_BULK ? 64 : 32)-1:0] bulk_out_data,
    output wire [(WIDE_BULK ? 8 : 4)-1:0]   bulk_out_keep,
    output wire        bulk_out_last,
    input  wire        bulk_in_valid,
    output wire        bulk_in_ready,
    input  wire [(WIDE_BULK ? 64 : 32)-1:0] bulk_in_data,
    input  wire [(WIDE_BULK ? 8 : 4)-1:0]   bulk_in_keep,
    input  wire        bulk_in_last,
    input  wire        bulk_in_flush,

    // EP0 class/vendor request handler interface.
    output wire        ep0_req_setup,
    output wire        ep0_req_valid,
    output wire [7:0]  ep0_req_type,
    output wire [7:0]  ep0_req_request,
    output wire [15:0] ep0_req_value,
    output wire [15:0] ep0_req_index,
    output wire [15:0] ep0_req_length,
    input  wire        ep0_req_stall,
    input  wire        ep0_req_in_valid,
    output wire        ep0_req_in_ready,
    input  wire [31:0] ep0_req_in_data,
    input  wire [3:0]  ep0_req_in_be,
    input  wire        ep0_req_in_last,
    output wire        ep0_req_out_valid,
    output wire [31:0] ep0_req_out_data,
    output wire [3:0]  ep0_req_out_be,
    output wire        ep0_req_out_last,
    output wire        ep0_req_done,

    output wire        link_activity,
    output wire        recovery_req,
    output wire        usb_configured,
    output wire        lgo_u1,
    output wire        lgo_u2,
    output wire        lgo_u3,
    output wire        lpma,
    output wire        tx_pending,
    output wire [7:0]  u2_timeout,
    output wire        remote_wakeup_req,
    output wire        u1_enable,
    output wire        u2_enable,

    // Optional second payload dword, sharing the low dword handshake.
    input  wire        phy_rx_hi_valid = 1'b0,
    input  wire [31:0] phy_rx_hi_data  = 32'd0,
    output wire        phy_tx_hi_valid,
    output wire [31:0] phy_tx_hi_data,
    output wire        phy_tx_quad_valid,
    output wire [63:0] phy_tx_quad_data
);
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    // -------------------------------------------------------------------------
    // Link layer.
    // -------------------------------------------------------------------------
    wire        link_rx_hp_valid;
    wire [31:0] link_rx_hp_dw0, link_rx_hp_dw1, link_rx_hp_dw2;
    wire        link_rx_dpp_valid;
    wire [31:0] link_rx_dpp_data;
    wire        link_rx_dpp_hi_valid;
    wire [31:0] link_rx_dpp_hi_data;
    wire [2:0]  link_rx_dpp_bytes;
    wire        link_rx_dpp_last;
    wire        link_rx_dpp_done;
    wire        link_rx_dpp_ok;
    wire        link_tx_hp_ready;
    wire        link_tx_hp_busy;
    wire        link_tx_dpp_ready;
    wire        link_tx_dpp_done;
    wire        link_recovery_req;
    wire        link_lpma;
    wire        link_tx_pending;
    wire [7:0]  link_u2_timeout;

    logic       proto_release_q;
    wire        link_rx_hp_release;

    logic       tx_hp_valid_w;
    logic [31:0] tx_hp_dw0_w, tx_hp_dw1_w, tx_hp_dw2_w;
    logic       tx_hp_dpp_w;
    logic       tx_dpp_valid_w;
    logic [31:0] tx_dpp_data_w;
    wire        tx_dpp_hi_valid_w;
    wire [31:0] tx_dpp_hi_data_w;
    wire        tx_dpp_quad_valid_w;
    wire [63:0] tx_dpp_quad_data_w;
    logic [2:0] tx_dpp_bytes_w;
    logic       tx_dpp_last_w;

    // Received DPP FIFO: decouples the Link Layer DPP parser from the
    // protocol layer's one-DPP-at-a-time capture path. Preserve bits 37:0
    // for EP0 and completion markers, prefixing {hi_valid, hi_data} if wide.
    localparam int DPP_FIFO_WIDTH = WIDE_BULK ? 71 : 38;
    wire        dpp_fifo_s_valid;
    wire [37:0] dpp_fifo_s_lo;
    wire [DPP_FIFO_WIDTH-1:0] dpp_fifo_s_data;
    wire        dpp_fifo_s_ready;
    wire        dpp_fifo_valid;
    wire [DPP_FIFO_WIDTH-1:0] dpp_fifo_data;
    wire        dpp_fifo_hi_valid;
    wire        dpp_word_accept;

    usb3_link #(
        .WITH_LPM        (WITH_LPM),
        .WITH_FAST_TX_LC (WITH_FAST_TX_LC)
    ) u_link (
        .t2_hold      ((WIDE_BULK && !ENABLE_CDC) ? BULK_T2_HOLD : 2'd0),
        .clk          (clk),
        .rst          (rst),
        .link_reset   (link_reset),
        .u0           (u0),
        .gen2_active  (gen2_active),
        .phy_rx_valid (phy_rx_valid),
        .phy_rx_data  (phy_rx_data),
        .phy_rx_hi_valid (WIDE_BULK && gen2_active && phy_rx_hi_valid),
        .phy_rx_hi_data  (phy_rx_hi_data),
        .phy_rx_ctrl  (phy_rx_ctrl),
        .phy_lc_valid (phy_lc_valid),
        .phy_lc_ready (phy_lc_ready),
        .phy_lc_data  (phy_lc_data),
        .phy_tx_valid (phy_tx_valid),
        .phy_tx_ready (phy_tx_ready),
        .phy_tx_data  (phy_tx_data),
        .phy_tx_hi_valid (phy_tx_hi_valid),
        .phy_tx_hi_data  (phy_tx_hi_data),
        .phy_tx_quad_valid (phy_tx_quad_valid),
        .phy_tx_quad_data  (phy_tx_quad_data),
        .phy_tx_ctrl  (phy_tx_ctrl),
        .phy_tx_first (phy_tx_first),
        .phy_tx_last  (phy_tx_last),
        .phy_tx_lc_valid (phy_tx_lc_valid),
        .phy_tx_lc_ready (phy_tx_lc_ready),
        .phy_tx_lc_data  (phy_tx_lc_data),
        .rx_hp_valid  (link_rx_hp_valid),
        .rx_hp_dw0    (link_rx_hp_dw0),
        .rx_hp_dw1    (link_rx_hp_dw1),
        .rx_hp_dw2    (link_rx_hp_dw2),
        .rx_dpp_valid (link_rx_dpp_valid),
        .rx_dpp_data  (link_rx_dpp_data),
        .rx_dpp_hi_valid (link_rx_dpp_hi_valid),
        .rx_dpp_hi_data  (link_rx_dpp_hi_data),
        .rx_dpp_bytes (link_rx_dpp_bytes),
        .rx_dpp_last  (link_rx_dpp_last),
        .rx_dpp_done  (link_rx_dpp_done),
        .rx_dpp_ok    (link_rx_dpp_ok),
        .rx_hp_release(link_rx_hp_release),
        .tx_hp_valid  (tx_hp_valid_w),
        .tx_hp_ready  (link_tx_hp_ready),
        .tx_hp_busy   (link_tx_hp_busy),
        .tx_hp_dw0    (tx_hp_dw0_w),
        .tx_hp_dw1    (tx_hp_dw1_w),
        .tx_hp_dw2    (tx_hp_dw2_w),
        .tx_hp_dpp    (tx_hp_dpp_w),
        .tx_dpp_valid (tx_dpp_valid_w),
        .tx_dpp_ready (link_tx_dpp_ready),
        .tx_dpp_data  (tx_dpp_data_w),
        .tx_dpp_hi_valid (tx_dpp_hi_valid_w),
        .tx_dpp_hi_data  (tx_dpp_hi_data_w),
        .tx_dpp_quad_valid (tx_dpp_quad_valid_w),
        .tx_dpp_quad_data  (tx_dpp_quad_data_w),
        .tx_dpp_bytes (tx_dpp_bytes_w),
        .tx_dpp_last  (tx_dpp_last_w),
        .tx_dpp_done  (link_tx_dpp_done),
        .link_activity(link_activity),
        .recovery_req (link_recovery_req),
        .lgo_u1       (lgo_u1),
        .lgo_u2       (lgo_u2),
        .lgo_u3       (lgo_u3),
        .lpma         (link_lpma),
        .tx_pending   (link_tx_pending)
        ,.u2_timeout  (link_u2_timeout)
    );
    assign recovery_req = link_recovery_req;
    assign lpma = link_lpma;
    assign tx_pending = link_tx_pending;
    assign u2_timeout = link_u2_timeout;

    // -------------------------------------------------------------------------
    // Protocol state.
    // -------------------------------------------------------------------------
    wire rst_p = rst | link_reset;

    assign dpp_fifo_s_valid = link_rx_dpp_valid | link_rx_dpp_done;
    assign dpp_fifo_s_lo    = link_rx_dpp_done ?
                              {1'b0, 1'b1, link_rx_dpp_ok, 3'd0, 32'd0} :
                              {link_rx_dpp_last, 1'b0, 1'b0,
                               link_rx_dpp_bytes, link_rx_dpp_data};

    if (WIDE_BULK) begin : g_dpp_pair
        assign dpp_fifo_s_data = {gen2_active && link_rx_dpp_hi_valid && !link_rx_dpp_done,
                                  link_rx_dpp_hi_data, dpp_fifo_s_lo};
        assign dpp_fifo_hi_valid = dpp_fifo_data[70];
    end else begin : g_dpp_single
        assign dpp_fifo_s_data = dpp_fifo_s_lo;
        assign dpp_fifo_hi_valid = 1'b0;
    end

    usb3_dpp_fifo #(
        .DATA_WIDTH (DPP_FIFO_WIDTH)
    ) u_dpp_fifo (
        .clk     (clk),
        .rst     (rst_p),
        .s_valid (dpp_fifo_s_valid),
        .s_data  (dpp_fifo_s_data),
        .s_ready (dpp_fifo_s_ready),
        .m_valid (dpp_fifo_valid),
        .m_ready (dpp_word_accept),
        .m_data  (dpp_fifo_data)
    );

    logic [6:0] dev_addr_q;
    logic       configured_q;
    assign usb_configured = configured_q;

    // Current received header fields.
    logic [4:0]  cur_type_q;
    logic [3:0]  cur_ept_q;
    logic        cur_dir_q, cur_setup_q, cur_retry_q;
    logic [4:0]  cur_seq_q, cur_tp_seq_q, cur_nump_q;
    logic [3:0]  cur_subtype_q;
    logic [15:0] cur_len_q;
    logic        hp_pending_q;

    // DPP sink.
    localparam logic [2:0] DPP_NONE     = 3'd0;
    localparam logic [2:0] DPP_EP0_SETUP = 3'd1;
    localparam logic [2:0] DPP_EP0_OUT  = 3'd2;
    localparam logic [2:0] DPP_BULK_OUT = 3'd3;
    localparam logic [2:0] DPP_IGNORE   = 3'd4;
    localparam logic [2:0] DPP_BO_HALT  = 3'd5;
    logic [2:0] dpp_sink_q;
    logic       dp_done_q, dp_ok_q;
    assign dpp_word_accept = dpp_fifo_valid && (dpp_sink_q != DPP_NONE) &&
                             !dp_done_q;
    logic [2:0] setup_word_idx_q;
    logic [31:0] setup_word0_q, setup_word1_q;

    // EP0 control state.
    localparam logic [2:0] E0_IDLE         = 3'd0;
    localparam logic [2:0] E0_WAIT_SETUP_DPP = 3'd1;
    localparam logic [2:0] E0_WAIT_IN_REQ  = 3'd2;
    localparam logic [2:0] E0_WAIT_STATUS  = 3'd3;
    localparam logic [2:0] E0_WAIT_STALL_STAGE = 3'd4;
    localparam logic [2:0] E0_HANDLER_WAIT = 3'd5;
    logic [2:0]  ep0_state_q;
    logic        ep0_stall_q;
    logic        ep0_is_set_address_q;
    logic [6:0]  ep0_set_address_value_q;
    logic        ep0_is_set_config_q;
    logic [7:0]  ep0_set_config_value_q;
    logic        remote_wakeup_enable_q;
    logic        u1_enable_q, u2_enable_q;
    logic        ep1_reset_seq_q, ep2_reset_seq_q;
    logic        ep0_resp_is_rom_q;
    logic        ep0_resp_is_handler_q;
    logic [5:0]  ep0_rom_base_q;
    logic [31:0] ep0_misc_word_q;
    logic [15:0] ep0_resp_len_q;
    logic [15:0] ep0_data_remaining_q;
    logic [9:0]  ep0_send_word_q;
    logic [15:0] ep0_send_remaining_q;
    logic        ep0_parse_pending_q;
    logic        ep0_is_handler_q;
    logic        ep0_req_valid_q, ep0_req_setup_q, ep0_handler_new_q;
    logic        ep0_handler_resp_ready_q;
    logic [9:0]  ep0_handler_words_q;
    logic [15:0] ep0_handler_len_q;
    logic        ep0_in_req_q;
    logic [4:0]  ep0_in_req_seq_q;
    logic        ep0_req_done_q;
    logic [31:0] ep0_handler_mem [0:511];

    assign u1_enable = u1_enable_q;
    assign u2_enable = u2_enable_q;

    // EP0 TX pending jobs.
    logic        ep0_tp_pend_q;
    logic [3:0]  ep0_tp_subtype_q;
    logic [4:0]  ep0_tp_nump_q, ep0_tp_seq_q;
    logic        ep0_tp_retry_q;
    logic [6:0]  ep0_tp_addr_q;
    logic        ep0_dp_pend_q;
    logic [4:0]  ep0_dp_seq_q;
    logic [15:0] ep0_dp_len_q;

    // Parameterized Bulk endpoint buffer geometry (8 or 16 x 1024-byte slots).
    localparam int SLOT_BITS = $clog2(MAX_BURST);
    localparam int PTR_BITS  = SLOT_BITS + 1;
    localparam int MEM_WORDS = MAX_BURST * 256;
    // Slot offsets always count dwords, even for 64-bit user streams.
    localparam logic [8:0] USER_DWORDS = WIDE_BULK ? 9'd2 : 9'd1;
    localparam int USER_BYTES = WIDE_BULK ? 8 : 4;
    localparam logic [PTR_BITS-1:0] MAX_BURST_PTR = MAX_BURST[PTR_BITS-1:0];
    localparam logic [PTR_BITS-1:0] PTR_ONE       = {{(PTR_BITS-1){1'b0}}, 1'b1};
    localparam logic [4:0]          MAX_BURST_U5  = MAX_BURST[4:0];
    localparam logic [10:0]         BI_IDLE_LIMIT = BULK_IN_IDLE_CYCLES[10:0];

    // Bulk OUT endpoint state: MAX_BURST x 1024-byte packet slots (BRAM).
    logic        bo_receiving_q;
    logic        bo_drain_active_q;
    logic [15:0] bo_len_q;
    logic [15:0] bo_drain_len_q;
    logic [4:0]  bo_seq_q;
    logic [4:0]  bo_recv_seq_q;
    logic        bo_ok_q;
    logic [PTR_BITS-1:0] bo_wr_ptr_q, bo_rd_ptr_q;
    logic [8:0]  bo_wr_idx_q, bo_rd_idx_q, bo_word_count_q;
    logic        bo_tp_pend_q;
    logic [3:0]  bo_tp_subtype_q;
    logic [4:0]  bo_tp_nump_q, bo_tp_seq_q;
    logic        bo_tp_retry_q;
    logic        bo_halt_pending_q;
    logic        bo_need_erdy_q;
    // 4-entry Bulk OUT DPH metadata FIFO so Bulk OUT headers can release
    // usb3_link's RX Header Buffer immediately (within 2 cycles) instead of
    // blocking LCRD and subsequent Bulk IN ACK TPs for an entire 1024 B DPP.
    logic [4:0]  bo_hdr_seq_mem  [0:3];
    logic [15:0] bo_hdr_len_mem  [0:3];
    logic        bo_hdr_halt_mem [0:3];
    logic [1:0]  bo_hdr_wr_q, bo_hdr_rd_q;
    logic [2:0]  bo_hdr_cnt_q;
    logic [15:0] bo_len_mem [0:MAX_BURST-1];

    // Bulk IN endpoint state: MAX_BURST x 1024-byte packet slots (BRAM).
    logic [15:0] bi_len_mem [0:MAX_BURST-1];
    logic [PTR_BITS-1:0] bi_wr_ptr_q, bi_ack_ptr_q, bi_snd_ptr_q;
    logic [4:0]  bi_ack_seq_q;
    logic [4:0]  bi_win_seq_q, bi_win_nump_q;
    logic        bi_fc_eob_q, bi_fc_data_q, bi_fc_short_q;
    logic [10:0] bi_wr_idle_q;
    logic        bi_need_zlp_q;
    logic [13:0] bi_zlp_timer_q;
    logic [8:0]  bi_wr_idx_q, bi_send_word_q;
    logic [11:0] bi_byte_count_q;
    logic        bi_dp_pend_q;
    logic [4:0]  bi_dp_seq_q;
    logic [15:0] bi_dp_len_q;
    logic        bi_dp_eob_q;
    logic [SLOT_BITS-1:0] bi_dp_slot_q;
    logic [15:0] bi_send_remaining_q;
    logic        bi_send_zlp_q;
    logic [SLOT_BITS-1:0] bi_send_slot_q;
    logic        bi_tp_pend_q;
    logic [3:0]  bi_tp_subtype_q;
    logic [4:0]  bi_tp_nump_q;
    logic        ep1_halt_q, ep2_halt_q;

    // CDC-ACM ZLP idle threshold and EP3 Interrupt IN notification endpoint state.
    localparam logic [13:0]             CDC_ZLP_LIMIT     = CDC_ZLP_IDLE_CYCLES[13:0];
    logic        ep3_halt_q;
    logic        cdc_int_tp_pend_q;
    logic [3:0]  cdc_int_tp_subtype_q;

    // Job arbiter.
    localparam logic [2:0] JK_EP0_TP     = 3'd0;
    localparam logic [2:0] JK_EP0_DP     = 3'd1;
    localparam logic [2:0] JK_BO_TP      = 3'd2;
    localparam logic [2:0] JK_CDC_INT_TP = 3'd3;
    localparam logic [2:0] JK_BI_TP      = 3'd4;
    localparam logic [2:0] JK_BI_DP      = 3'd5;
    logic        job_inprogress_q;
    logic [2:0]  job_kind_q;
    logic        job_dpp_q, job_release_rx_q;

    function automatic logic [2:0] popcount4(input logic [3:0] v);
        popcount4 = {2'b00, v[0]} + {2'b00, v[1]} + {2'b00, v[2]} + {2'b00, v[3]};
    endfunction

    function automatic logic [3:0] bytes_to_be(input logic [2:0] n);
        case (n)
            3'd1: bytes_to_be = 4'h1;
            3'd2: bytes_to_be = 4'h3;
            3'd3: bytes_to_be = 4'h7;
            3'd4: bytes_to_be = 4'hF;
            default: bytes_to_be = 4'h0;
        endcase
    endfunction

    // Descriptor ROM.
    logic [5:0]  rom_addr;
    wire  [31:0] rom_data;
    usb3_ep0_rom #(
        .WITH_LPM      (WITH_LPM),
        .MAX_BURST     (MAX_BURST),
        .ENABLE_CDC    (ENABLE_CDC),
        .WITH_SSP      (WITH_SSP)
    ) u_ep0_rom (
        .addr (rom_addr),
        .data (rom_data)
    );

    // -------------------------------------------------------------------------
    // Pending job selection and header construction.
    // -------------------------------------------------------------------------
    logic       sel_valid;
    logic [2:0] sel_kind;
    logic       sel_dpp;
    logic [6:0] sel_addr;
    wire        bi_retry_cancel_w;

    always_comb begin
        sel_valid = 1'b1;
        sel_kind  = JK_EP0_TP;
        if (ep0_tp_pend_q) begin
            sel_kind = JK_EP0_TP;
        end else if (ep0_dp_pend_q) begin
            sel_kind = JK_EP0_DP;
        end else if (bo_tp_pend_q) begin
            sel_kind = JK_BO_TP;
        end else if (ENABLE_CDC && cdc_int_tp_pend_q) begin
            sel_kind = JK_CDC_INT_TP;
        end else if (bi_tp_pend_q) begin
            sel_kind = JK_BI_TP;
        end else if (bi_dp_pend_q && !bi_retry_cancel_w) begin
            sel_kind = JK_BI_DP;
        end else begin
            sel_valid = 1'b0;
        end
    end

    always_comb begin
        tx_hp_valid_w = 1'b0;
        tx_hp_dw0_w   = 32'h0000_0000;
        tx_hp_dw1_w   = 32'h0000_0000;
        tx_hp_dw2_w   = 32'h0000_0000;
        tx_hp_dpp_w   = 1'b0;
        sel_dpp       = 1'b0;
        sel_addr      = dev_addr_q;
        case (sel_kind)
            JK_EP0_TP: begin
                sel_addr     = ep0_tp_addr_q;
                tx_hp_dw0_w  = {sel_addr, 20'b0, TYPE_TP};
                tx_hp_dw1_w  = usb3_tp_dw1(ep0_tp_subtype_q, 4'd0, 1'b0,
                                           ep0_tp_nump_q, ep0_tp_seq_q,
                                           ep0_tp_retry_q);
            end
            JK_EP0_DP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_DP};
                tx_hp_dw1_w  = usb3_dph_dw1(ep0_dp_seq_q, 4'd0, 1'b1,
                                            ep0_dp_len_q, 1'b0, 1'b0);
                sel_dpp      = 1'b1;
            end
            JK_BO_TP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_TP};
                tx_hp_dw1_w  = usb3_tp_dw1(bo_tp_subtype_q, 4'd2, 1'b0,
                                           bo_tp_nump_q, bo_tp_seq_q,
                                           bo_tp_retry_q);
            end
            JK_CDC_INT_TP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_TP};
                tx_hp_dw1_w  = usb3_tp_dw1(cdc_int_tp_subtype_q, 4'd3, 1'b1,
                                           5'd0, 5'd0, 1'b0);
            end
            JK_BI_DP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_DP};
                tx_hp_dw1_w  = usb3_dph_dw1(bi_dp_seq_q, 4'd1, 1'b1,
                                            bi_dp_len_q, bi_dp_eob_q, 1'b0);
                sel_dpp      = 1'b1;
            end
            JK_BI_TP: begin
                tx_hp_dw0_w  = {dev_addr_q, 20'b0, TYPE_TP};
                tx_hp_dw1_w  = usb3_tp_dw1(bi_tp_subtype_q, 4'd1, 1'b1,
                                           bi_tp_nump_q, 5'd0, 1'b0);
            end
            default: ;
        endcase
        tx_hp_valid_w = sel_valid & (~job_inprogress_q | ~sel_dpp);
        tx_hp_dpp_w = sel_dpp;
    end

    wire job_accept    = tx_hp_valid_w & link_tx_hp_ready;
    wire job_accept_dp = job_accept & sel_dpp;
    wire job_accept_tp = job_accept & ~sel_dpp;
    wire job_done_dp   = job_inprogress_q & link_tx_dpp_done;
    wire job_done      = job_done_dp;
    assign link_rx_hp_release = proto_release_q |
                                (job_accept_tp & (sel_kind == JK_EP0_TP)) |
                                (job_done_dp & job_release_rx_q);

    // -------------------------------------------------------------------------
    // RX header processing (one cycle after the link layer's pulse).
    // -------------------------------------------------------------------------
    logic cur_is_dp_q;

    // -------------------------------------------------------------------------
    // EP0 DPP data generation.
    // -------------------------------------------------------------------------
    logic [5:0]  ep0_rom_addr;
    always_comb begin
        ep0_rom_addr = ep0_rom_base_q + ep0_send_word_q[5:0];
    end
    assign rom_addr = ep0_rom_addr;

    wire ep0_dpp_valid = job_inprogress_q & (job_kind_q == JK_EP0_DP) &
                         (ep0_send_remaining_q != 16'd0);
    wire [2:0] ep0_dpp_bytes = (ep0_send_remaining_q >= 16'd4) ? 3'd4 :
                               ep0_send_remaining_q[2:0];
    wire ep0_dpp_last = (ep0_send_remaining_q <= 16'd4);
    wire [31:0] ep0_handler_data =
        ep0_handler_mem[ep0_send_word_q[8:0]];
    wire [31:0] ep0_dpp_data =
        ep0_resp_is_rom_q ? rom_data :
        ep0_resp_is_handler_q ? ep0_handler_data :
        (ep0_misc_word_q >> (8 * ep0_send_word_q[1:0]));
    wire [15:0] ep0_first_chunk_w =
        (ep0_resp_len_q > 16'd512) ? 16'd512 : ep0_resp_len_q;
    wire [15:0] ep0_first_rem_w = ep0_resp_len_q - ep0_first_chunk_w;
    wire [15:0] ep0_next_chunk_w =
        (ep0_data_remaining_q > 16'd512) ? 16'd512 : ep0_data_remaining_q;
    wire [15:0] ep0_next_rem_w = ep0_data_remaining_q - ep0_next_chunk_w;

    // Request handler interface.
    assign ep0_req_setup   = ep0_req_setup_q;
    assign ep0_req_valid   = ep0_req_valid_q;
    assign ep0_req_type    = setup_word0_q[7:0];
    assign ep0_req_request = setup_word0_q[15:8];
    assign ep0_req_value   = setup_word0_q[31:16];
    assign ep0_req_index   = setup_word1_q[15:0];
    assign ep0_req_length  = setup_word1_q[31:16];
    assign ep0_req_in_ready = ep0_is_handler_q && ep0_req_valid_q &&
                              !ep0_handler_resp_ready_q &&
                              (ep0_handler_words_q < 10'd512);
    assign ep0_req_out_valid = dpp_word_accept &&
                               (dpp_sink_q == DPP_EP0_OUT) &&
                               ep0_is_handler_q && !dpp_fifo_data[36] &&
                               !setup_word0_q[7];
    assign ep0_req_out_data = dpp_fifo_data[31:0];
    assign ep0_req_out_last = dpp_fifo_data[37];
    assign ep0_req_out_be   = ep0_req_out_last ?
                              bytes_to_be(dpp_fifo_data[34:32]) : 4'hF;
    assign ep0_req_done     = ep0_req_done_q;
    wire ep0_stall_eff = ep0_stall_q | (ep0_is_handler_q & ep0_req_stall);
    wire [15:0] ep0_handler_eff_len_w =
        (setup_word1_q[31:16] < ep0_handler_len_q) ?
        setup_word1_q[31:16] : ep0_handler_len_q;
    wire [15:0] ep0_handler_first_chunk_w =
        (ep0_handler_eff_len_w > 16'd512) ? 16'd512 :
        ep0_handler_eff_len_w;
    wire [15:0] ep0_handler_first_rem_w =
        ep0_handler_eff_len_w - ep0_handler_first_chunk_w;

    // -------------------------------------------------------------------------
    // Bulk IN DPP data generation (supports 0-byte ZLP when ENABLE_CDC=1).
    // -------------------------------------------------------------------------
    wire bi_dpp_valid = job_inprogress_q & (job_kind_q == JK_BI_DP) &
                        ((bi_send_remaining_q != 16'd0) | bi_send_zlp_q);
    wire [2:0] bi_dpp_bytes = bi_send_zlp_q ? 3'd0 :
                              ((bi_send_remaining_q >= 16'd4) ? 3'd4 :
                               bi_send_remaining_q[2:0]);
    // Only complete pairs use the high lane. For 5..7 bytes, send a full
    // low dword followed by one partial dword from the odd bank.
    assign tx_dpp_hi_valid_w = WIDE_BULK && gen2_active && bi_dpp_valid &&
                               (bi_send_remaining_q >= 16'd8);
    // Widen only aligned full EP1 IN packets. Short packets and Gen 1
    // retain the standard pair/single tail handling.
    logic bi_quad_q;
    always_ff @(posedge clk) begin
        if (rst_p) bi_quad_q <= 1'b0;
        else if (job_accept_dp) bi_quad_q <= (sel_kind == JK_BI_DP) &&
                                             gen2_active && (bi_dp_len_q == 16'd1024);
    end
    assign tx_dpp_quad_valid_w = QUAD_TX && bi_quad_q && tx_dpp_hi_valid_w;
    wire bi_dpp_last = bi_send_zlp_q || (bi_send_remaining_q <= 16'd4) ||
                       (tx_dpp_quad_valid_w && bi_send_remaining_q == 16'd16) ||
                       (tx_dpp_hi_valid_w && (bi_send_remaining_q == 16'd8));
    wire [8:0] bi_next_word_w = bi_send_word_q + (tx_dpp_quad_valid_w ? 9'd4 :
                                                 tx_dpp_hi_valid_w ? 9'd2 : 9'd1);
    wire [31:0] bi_dpp_data;

    always_comb begin
        tx_dpp_valid_w = 1'b0;
        tx_dpp_data_w  = 32'h0000_0000;
        tx_dpp_bytes_w = 3'd0;
        tx_dpp_last_w  = 1'b0;
        if (job_inprogress_q) begin
            if (job_kind_q == JK_EP0_DP) begin
                tx_dpp_valid_w = ep0_dpp_valid;
                tx_dpp_data_w  = ep0_dpp_data;
                tx_dpp_bytes_w = ep0_dpp_bytes;
                tx_dpp_last_w  = ep0_dpp_last;
            end else if (job_kind_q == JK_BI_DP) begin
                tx_dpp_valid_w = bi_dpp_valid;
                tx_dpp_data_w  = bi_dpp_data;
                tx_dpp_bytes_w = bi_dpp_bytes;
                tx_dpp_last_w  = bi_dpp_last;
            end
        end
    end

    // -------------------------------------------------------------------------
    // Bulk stream outputs.
    // -------------------------------------------------------------------------
    wire [2:0] bo_last_rem = WIDE_BULK ? bo_drain_len_q[2:0] : {1'b0, bo_drain_len_q[1:0]};
    wire [USER_BYTES-1:0] bo_last_keep = ~({USER_BYTES{1'b1}} << bo_last_rem);
    wire [8:0] bo_next_word_w = bo_rd_idx_q + USER_DWORDS;
    wire       bo_last_word = bo_drain_active_q && (bo_next_word_w >= bo_word_count_q);
    assign bulk_out_valid = bo_drain_active_q;
    assign bulk_out_keep  = (bo_last_word && bo_last_rem != 3'd0) ? bo_last_keep : '1;
    assign bulk_out_last  = bo_last_word;

    wire [PTR_BITS-1:0] bo_occ_good = bo_wr_ptr_q + PTR_ONE - bo_rd_ptr_q;
    wire [PTR_BITS-1:0] bo_occ_bad  = bo_wr_ptr_q - bo_rd_ptr_q;
    wire [5:0] bo_occ_good_ext = {{(6-PTR_BITS){1'b0}}, bo_occ_good};
    wire [5:0] bo_occ_bad_ext  = {{(6-PTR_BITS){1'b0}}, bo_occ_bad};
    wire [4:0] bo_nump_good = MAX_BURST_U5 - bo_occ_good_ext[4:0];
    wire [4:0] bo_nump_bad  = MAX_BURST_U5 - bo_occ_bad_ext[4:0];
    wire [8:0] bo_rd_words  = (bo_len_mem[bo_rd_ptr_q[SLOT_BITS-1:0]] + 16'd3) >> 2;

    wire [PTR_BITS-1:0] bi_occ = bi_wr_ptr_q - bi_ack_ptr_q;
    wire [PTR_BITS-1:0] bi_inflight = bi_snd_ptr_q - bi_ack_ptr_q;
    wire [5:0] bi_inflight_ext = {{(6-PTR_BITS){1'b0}}, bi_inflight};
    wire [4:0] bi_inflight_u5  = bi_inflight_ext[4:0];
    wire [4:0] bi_snd_seq = bi_ack_seq_q + bi_inflight_u5;
    wire [15:0] bi_snd_len = bi_len_mem[bi_snd_ptr_q[SLOT_BITS-1:0]];
    wire bi_snd_last = ((bi_snd_ptr_q + PTR_ONE) == bi_wr_ptr_q);
    wire bi_snd_next_in_win =
        (((bi_snd_seq + 5'd1) - bi_win_seq_q) & 5'h1F) < bi_win_nump_q;
    wire bi_snd_eob = bi_snd_last & bi_snd_next_in_win &
                      (bi_snd_len == 16'd1024);
    wire bi_wr_busy = bulk_in_valid | (bi_wr_idle_q != BI_IDLE_LIMIT);
    // Hold the last queued 1024-byte packet while more data may arrive ONLY
    // when sending it now would trigger EOB=1 (bi_snd_next_in_win == 1).
    wire bi_snd_hold = bi_snd_last & bi_snd_next_in_win & bi_wr_busy &
                       (bi_snd_len == 16'd1024);
    wire bi_in_win = (((bi_snd_seq - bi_win_seq_q) & 5'h1F) < bi_win_nump_q);
    wire [4:0] bi_acked_w = cur_tp_seq_q - bi_ack_seq_q;
    wire [PTR_BITS-1:0] bi_inflight_w = bi_snd_ptr_q - bi_ack_ptr_q;
    wire [5:0] bi_inflight_w_ext = {{(6-PTR_BITS){1'b0}}, bi_inflight_w};
    wire [4:0] bi_inflight_w_u5  = bi_inflight_w_ext[4:0];
    wire bi_ack_ok_w = (bi_acked_w <= bi_inflight_w_u5);
    wire bi_data_avail_w = (bi_snd_ptr_q != bi_wr_ptr_q);
    // Defer launching a new Bulk IN DPH by 1 cycle when a Bulk IN ACK TP is
    // being processed in the same cycle, eliminating same-cycle race between
    // bi_ack_ptr_q/bi_win_* updates and bi_snd_ptr_q/bi_fc_eob_q/bi_fc_short_q.
    wire bi_ack_tp_now_w = hp_pending_q && (cur_type_q == TYPE_TP) &&
                           (cur_ept_q == 4'd1) && cur_dir_q &&
                           (cur_subtype_q == TP_SUB_ACK);
    // Cancel at the handshake as well as clearing the pending register.
    // Otherwise a stale DPH can enter usb3_link on the rewind edge.
    assign bi_retry_cancel_w = bi_ack_tp_now_w && cur_retry_q && bi_ack_ok_w &&
                               !ep1_halt_q;
    wire bi_dp_start_w = configured_q && bi_data_avail_w && bi_in_win &&
                         !bi_ack_tp_now_w &&
                         !bi_fc_eob_q && !bi_fc_short_q && !bi_fc_data_q &&
                         !bi_dp_pend_q && !bi_tp_pend_q && !bi_snd_hold &&
                         !ep1_halt_q &&
                         !(job_inprogress_q && !job_done_dp &&
                           (job_kind_q == JK_BI_DP));
    wire bo_hdr_push = hp_pending_q && (cur_type_q == TYPE_DP) &&
                       (cur_ept_q == 4'd2) &&
                       !cur_dir_q &&
                       (bo_hdr_cnt_q < 3'd3) &&
                       ((dpp_sink_q == DPP_NONE) ||
                        (dpp_sink_q == DPP_BULK_OUT) ||
                        (dpp_sink_q == DPP_BO_HALT));
    wire bo_hdr_pop  = (bo_hdr_cnt_q != 3'd0) && (dpp_sink_q == DPP_NONE) &&
                       !dp_done_q && !bo_tp_pend_q;

    wire bi_ack_stale_w =
        (bi_fc_short_q && (bi_inflight_w_u5 != bi_acked_w)) ||
        (bi_dp_start_w && (bi_snd_eob || (bi_snd_len != 16'd1024)));
    wire [3:0] bi_wr_bytes_w;
    wire [15:0] bi_wr_next_len_w = {4'd0, bi_byte_count_q} + {12'd0, bi_wr_bytes_w};
    wire [8:0] bi_wr_next_idx_w = bi_wr_idx_q + USER_DWORDS;

    assign bulk_in_ready  = configured_q & (bi_occ < MAX_BURST_PTR) & ~rst_p;
    assign remote_wakeup_req = remote_wakeup_enable_q & configured_q &
                               bi_data_avail_w;

    // -------------------------------------------------------------------------
    // Protocol control, endpoint FSMs and job arbiter.
    // -------------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst_p) begin
            dev_addr_q <= 7'd0;
            configured_q <= 1'b0;
            cur_type_q <= 5'd0;
            cur_ept_q <= 4'd0;
            cur_dir_q <= 1'b0;
            cur_setup_q <= 1'b0;
            cur_retry_q <= 1'b0;
            cur_seq_q <= 5'd0;
            cur_tp_seq_q <= 5'd0;
            cur_nump_q <= 5'd0;
            cur_subtype_q <= 4'd0;
            cur_len_q <= 16'd0;
            cur_is_dp_q <= 1'b0;
            hp_pending_q <= 1'b0;
            dpp_sink_q <= DPP_NONE;
            dp_done_q <= 1'b0;
            dp_ok_q <= 1'b0;
            setup_word_idx_q <= 3'd0;
            setup_word0_q <= 32'h0000_0000;
            setup_word1_q <= 32'h0000_0000;
            ep0_state_q <= E0_IDLE;
            ep0_stall_q <= 1'b0;
            ep0_is_set_address_q <= 1'b0;
            ep0_set_address_value_q <= 7'd0;
            ep0_is_set_config_q <= 1'b0;
            ep0_set_config_value_q <= 8'd0;
            remote_wakeup_enable_q <= 1'b0;
            u1_enable_q <= 1'b0;
            u2_enable_q <= 1'b0;
            ep1_reset_seq_q <= 1'b0;
            ep2_reset_seq_q <= 1'b0;
            ep0_resp_is_rom_q <= 1'b0;
            ep0_resp_is_handler_q <= 1'b0;
            ep0_rom_base_q <= 6'd0;
            ep0_misc_word_q <= 32'h0000_0000;
            ep0_resp_len_q <= 16'd0;
            ep0_data_remaining_q <= 16'd0;
            ep0_send_word_q <= 10'd0;
            ep0_send_remaining_q <= 16'd0;
            ep0_parse_pending_q <= 1'b0;
            ep0_is_handler_q <= 1'b0;
            ep0_req_valid_q <= 1'b0;
            ep0_req_setup_q <= 1'b0;
            ep0_handler_new_q <= 1'b0;
            ep0_handler_resp_ready_q <= 1'b0;
            ep0_handler_words_q <= 10'd0;
            ep0_handler_len_q <= 16'd0;
            ep0_in_req_q <= 1'b0;
            ep0_in_req_seq_q <= 5'd0;
            ep0_req_done_q <= 1'b0;
            ep0_tp_pend_q <= 1'b0;
            ep0_tp_subtype_q <= 4'd0;
            ep0_tp_nump_q <= 5'd0;
            ep0_tp_seq_q <= 5'd0;
            ep0_tp_retry_q <= 1'b0;
            ep0_tp_addr_q <= 7'd0;
            ep0_dp_pend_q <= 1'b0;
            ep0_dp_seq_q <= 5'd0;
            ep0_dp_len_q <= 16'd0;
            bo_receiving_q <= 1'b0;
            bo_drain_active_q <= 1'b0;
            bo_len_q <= 16'd0;
            bo_drain_len_q <= 16'd0;
            bo_seq_q <= 5'd0;
            bo_recv_seq_q <= 5'd0;
            bo_ok_q <= 1'b0;
            bo_wr_ptr_q <= {PTR_BITS{1'b0}};
            bo_rd_ptr_q <= {PTR_BITS{1'b0}};
            bo_wr_idx_q <= 9'd0;
            bo_rd_idx_q <= 9'd0;
            bo_word_count_q <= 9'd0;
            bo_tp_pend_q <= 1'b0;
            bo_tp_subtype_q <= 4'd0;
            bo_tp_nump_q <= 5'd0;
            bo_tp_seq_q <= 5'd0;
            bo_tp_retry_q <= 1'b0;
            bo_halt_pending_q <= 1'b0;
            bo_need_erdy_q <= 1'b0;
            bo_hdr_wr_q <= 2'd0;
            bo_hdr_rd_q <= 2'd0;
            bo_hdr_cnt_q <= 3'd0;
            bi_wr_ptr_q <= {PTR_BITS{1'b0}};
            bi_ack_ptr_q <= {PTR_BITS{1'b0}};
            bi_snd_ptr_q <= {PTR_BITS{1'b0}};
            bi_ack_seq_q <= 5'd0;
            bi_win_seq_q <= 5'd0;
            bi_win_nump_q <= 5'd0;
            bi_fc_eob_q <= 1'b0;
            bi_fc_data_q <= 1'b0;
            bi_fc_short_q <= 1'b0;
            bi_wr_idle_q <= 11'd0;
            bi_need_zlp_q <= 1'b0;
            bi_zlp_timer_q <= 14'd0;
            bi_wr_idx_q <= 9'd0;
            bi_send_word_q <= 9'd0;
            bi_byte_count_q <= 12'd0;
            bi_dp_pend_q <= 1'b0;
            bi_dp_seq_q <= 5'd0;
            bi_dp_len_q <= 16'd0;
            bi_dp_eob_q <= 1'b0;
            bi_dp_slot_q <= {SLOT_BITS{1'b0}};
            bi_send_remaining_q <= 16'd0;
            bi_send_zlp_q <= 1'b0;
            bi_send_slot_q <= {SLOT_BITS{1'b0}};
            bi_tp_pend_q <= 1'b0;
            bi_tp_subtype_q <= 4'd0;
            bi_tp_nump_q <= 5'd0;
            ep1_halt_q <= 1'b0;
            ep2_halt_q <= 1'b0;
            ep3_halt_q <= 1'b0;
            cdc_int_tp_pend_q <= 1'b0;
            cdc_int_tp_subtype_q <= 4'd0;
            job_inprogress_q <= 1'b0;
            job_kind_q <= JK_EP0_TP;
            job_dpp_q <= 1'b0;
            job_release_rx_q <= 1'b0;
            proto_release_q <= 1'b0;
        end else begin
            // Defaults.
            proto_release_q <= 1'b0;
            ep1_reset_seq_q <= 1'b0;
            ep2_reset_seq_q <= 1'b0;
            ep0_req_setup_q <= 1'b0;
            ep0_req_done_q <= 1'b0;

            // Request handler setup pulse and level valid.
            if (ep0_handler_new_q) begin
                ep0_req_setup_q <= 1'b1;
                ep0_req_valid_q <= 1'b1;
                ep0_handler_new_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // Latch the received header and schedule processing.
            // ----------------------------------------------------------------
            if (link_rx_hp_valid) begin
                cur_type_q <= link_rx_hp_dw0[4:0];
                cur_ept_q <= link_rx_hp_dw1[11:8];
                cur_dir_q <= link_rx_hp_dw1[7];
                cur_setup_q <= link_rx_hp_dw1[15];
                cur_retry_q <= link_rx_hp_dw1[6];
                cur_seq_q <= link_rx_hp_dw1[4:0];
                cur_tp_seq_q <= link_rx_hp_dw1[25:21];
                cur_nump_q <= link_rx_hp_dw1[20:16];
                cur_subtype_q <= link_rx_hp_dw1[3:0];
                cur_len_q <= link_rx_hp_dw1[31:16];
                cur_is_dp_q <= (link_rx_hp_dw0[4:0] == TYPE_DP);
                hp_pending_q <= 1'b1;
            end

            // ----------------------------------------------------------------
            // RX header processing.
            // ----------------------------------------------------------------
            if (hp_pending_q) begin
                hp_pending_q <= 1'b0;
                if (cur_type_q == TYPE_TP) begin
                    if (cur_ept_q == 4'd0) begin
                        // ----------------------------------------------------
                        // EP0 transaction packets.
                        // ----------------------------------------------------
                        case (ep0_state_q)
                            E0_WAIT_IN_REQ: begin
                                if (cur_subtype_q == TP_SUB_ACK &&
                                    cur_nump_q != 5'd0) begin
                                    if (ep0_stall_q) begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_state_q       <= E0_IDLE;
                                        ep0_stall_q       <= 1'b0;
                                    end else if (ep0_resp_len_q != 16'd0) begin
                                        ep0_dp_pend_q    <= 1'b1;
                                        ep0_dp_seq_q     <= cur_tp_seq_q;
                                        ep0_dp_len_q     <= ep0_first_chunk_w;
                                        ep0_send_word_q  <= 10'd0;
                                        ep0_send_remaining_q <= ep0_first_chunk_w;
                                        ep0_data_remaining_q <= ep0_first_rem_w;
                                        ep0_state_q      <= E0_WAIT_STATUS;
                                    end else begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_state_q       <= E0_IDLE;
                                        ep0_stall_q       <= 1'b0;
                                    end
                                end else begin
                                    proto_release_q <= 1'b1;
                                end
                            end

                            E0_WAIT_STATUS: begin
                                if (cur_subtype_q == TP_SUB_STATUS) begin
                                    if (ep0_stall_eff) begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_stall_q       <= 1'b0;
                                    end else begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_ACK;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd1;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_req_done_q    <= 1'b1;
                                        if (ep0_is_set_address_q) begin
                                            dev_addr_q <= ep0_set_address_value_q;
                                        end
                                        if (ep0_is_set_config_q) begin
                                            configured_q <= (ep0_set_config_value_q != 8'd0);
                                        end
                                        ep0_is_set_address_q <= 1'b0;
                                        ep0_is_set_config_q  <= 1'b0;
                                    end
                                    ep0_state_q <= E0_IDLE;
                                end else begin
                                    // ACK TP for the data DPH: send the next
                                    // control data chunk if one remains.
                                    if (ep0_stall_eff) begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_state_q       <= E0_WAIT_STALL_STAGE;
                                    end else begin
                                        proto_release_q <= 1'b1;
                                        if ((ep0_data_remaining_q != 16'd0) &&
                                            (cur_nump_q != 5'd0)) begin
                                            ep0_dp_pend_q <= 1'b1;
                                            ep0_dp_seq_q <= cur_tp_seq_q;
                                            ep0_dp_len_q <= ep0_next_chunk_w;
                                            ep0_send_remaining_q <= ep0_next_chunk_w;
                                            ep0_data_remaining_q <= ep0_next_rem_w;
                                        end
                                    end
                                end
                            end

                            E0_WAIT_STALL_STAGE: begin
                                if (cur_subtype_q == TP_SUB_ACK ||
                                    cur_subtype_q == TP_SUB_STATUS) begin
                                    ep0_tp_pend_q     <= 1'b1;
                                    ep0_tp_subtype_q  <= TP_SUB_STALL;
                                    ep0_tp_nump_q     <= 5'd0;
                                    ep0_tp_seq_q      <= 5'd0;
                                    ep0_tp_retry_q    <= 1'b0;
                                    ep0_tp_addr_q     <= dev_addr_q;
                                    ep0_stall_q       <= 1'b0;
                                    ep0_state_q       <= E0_IDLE;
                                end else begin
                                    proto_release_q <= 1'b1;
                                end
                            end

                            E0_HANDLER_WAIT: begin
                                if (ep0_req_stall) begin
                                    if (cur_subtype_q == TP_SUB_ACK ||
                                        cur_subtype_q == TP_SUB_STATUS) begin
                                        ep0_tp_pend_q     <= 1'b1;
                                        ep0_tp_subtype_q  <= TP_SUB_STALL;
                                        ep0_tp_nump_q     <= 5'd0;
                                        ep0_tp_seq_q      <= 5'd0;
                                        ep0_tp_retry_q    <= 1'b0;
                                        ep0_tp_addr_q     <= dev_addr_q;
                                        ep0_state_q       <=
                                            (cur_subtype_q == TP_SUB_STATUS) ?
                                            E0_IDLE : E0_WAIT_STALL_STAGE;
                                    end else begin
                                        proto_release_q <= 1'b1;
                                    end
                                end else if (cur_subtype_q == TP_SUB_ACK &&
                                             cur_nump_q != 5'd0 &&
                                             setup_word0_q[7]) begin
                                    // Host requests IN data. Hold the request
                                    // until the handler IN buffer is complete.
                                    proto_release_q <= 1'b1;
                                    if (!ep0_in_req_q) begin
                                        ep0_in_req_q <= 1'b1;
                                        ep0_in_req_seq_q <= cur_tp_seq_q;
                                    end
                                end else if (cur_subtype_q == TP_SUB_STATUS) begin
                                    ep0_tp_pend_q     <= 1'b1;
                                    ep0_tp_subtype_q  <= TP_SUB_ACK;
                                    ep0_tp_nump_q     <= 5'd0;
                                    ep0_tp_seq_q      <= 5'd1;
                                    ep0_tp_retry_q    <= 1'b0;
                                    ep0_tp_addr_q     <= dev_addr_q;
                                    ep0_req_done_q    <= 1'b1;
                                    ep0_state_q       <= E0_IDLE;
                                end else begin
                                    proto_release_q <= 1'b1;
                                end
                            end

                            E0_WAIT_SETUP_DPP: begin
                                proto_release_q <= 1'b1;
                            end

                            default: begin
                                if (cur_subtype_q == TP_SUB_STATUS) begin
                                    ep0_tp_pend_q     <= 1'b1;
                                    ep0_tp_subtype_q  <= TP_SUB_ACK;
                                    ep0_tp_nump_q     <= 5'd0;
                                    ep0_tp_seq_q      <= 5'd1;
                                    ep0_tp_retry_q    <= 1'b0;
                                    ep0_tp_addr_q     <= dev_addr_q;
                                end else begin
                                    proto_release_q <= 1'b1;
                                end
                            end
                        endcase
                    end else if (cur_ept_q == 4'd1 && cur_dir_q) begin
                        // ----------------------------------------------------
                        // Bulk IN ACK TP: acknowledge slots and update the
                        // host window. The header is released immediately.
                        // ----------------------------------------------------
                        proto_release_q <= 1'b1;
                        if (ep1_halt_q) begin
                            if (!bi_tp_pend_q) begin
                                bi_tp_pend_q <= 1'b1;
                                bi_tp_subtype_q <= TP_SUB_STALL;
                                bi_tp_nump_q <= 5'd0;
                            end
                        end else if (cur_subtype_q == TP_SUB_ACK) begin
                            if (cur_retry_q) begin
                                if (bi_ack_ok_w) begin
                                    bi_ack_ptr_q <= bi_ack_ptr_q + bi_acked_w[PTR_BITS-1:0];
                                    bi_ack_seq_q <= cur_tp_seq_q;
                                    bi_snd_ptr_q <= bi_ack_ptr_q + bi_acked_w[PTR_BITS-1:0];
                                    bi_win_seq_q <= cur_tp_seq_q;
                                    bi_win_nump_q <= cur_nump_q;
                                    bi_fc_eob_q <= 1'b0;
                                    bi_fc_short_q <= 1'b0;
                                    bi_fc_data_q <= 1'b0;
                                    bi_tp_pend_q <= 1'b0;
                                    // CRITICAL: If a Bulk IN DP was already
                                    // queued in bi_dp_pend_q before this Retry
                                    // ACK rewound bi_snd_ptr_q, cancel it so we
                                    // do NOT send a stale/out-of-order DP!
                                    bi_dp_pend_q <= 1'b0;
                                end
                            end else if (bi_ack_ok_w) begin
                                bi_ack_ptr_q <= bi_ack_ptr_q + bi_acked_w[PTR_BITS-1:0];
                                bi_ack_seq_q <= cur_tp_seq_q;
                                if (bi_fc_eob_q) begin
                                    // ACK TPs for packets sent before the EOB
                                    // do not reopen the window. Once the EOB
                                    // packet itself is acknowledged:
                                    // Per USB 3.2 8.12.1.4.3 / 8.10.1:
                                    //  - Upon receiving a DP with EOB=1, the
                                    //    host MUST transition the endpoint to
                                    //    Flow Control after sending ACK TP
                                    //    (regardless of NumP in that ACK TP!)
                                    //    and wait for ERDY!
                                    //  - NEVER reply NRDY to an ACK for an
                                    //    EOB=1 packet (host is already in FC),
                                    //    and NEVER send more DPs until ERDY
                                    //    is sent and host replies with a fresh
                                    //    ACK TP (NumP>0)!
                                    if (bi_inflight_w_u5 == bi_acked_w) begin
                                        bi_fc_eob_q <= 1'b0;
                                        bi_win_nump_q <= 5'd0;
                                        bi_fc_data_q <= 1'b1;
                                    end
                                end else if (bi_ack_stale_w) begin
                                    // Stale ACK before the short packet is
                                    // acknowledged; wait for its final ACK.
                                end else begin
                                    bi_fc_short_q <= 1'b0;
                                    bi_win_seq_q <= cur_tp_seq_q;
                                    bi_win_nump_q <= cur_nump_q;
                                    bi_fc_data_q <= 1'b0;
                                    if (bi_tp_pend_q &&
                                        (bi_tp_subtype_q == TP_SUB_ERDY))
                                        bi_tp_pend_q <= 1'b0;
                                    if (cur_nump_q == 5'd0) begin
                                        // USB 3.2 8.10.1: Host ACK(NumP=0)
                                        // does NOT park the endpoint in Flow
                                        // Control — host simply says its
                                        // current burst buffer is full and WILL
                                        // send another ACK(NumP>0) when ready
                                        // (unless we had sent EOB=1 / NRDY).
                                        // Wait: on some xHCI hosts (e.g.
                                        // Intel/AMD), ACK(NumP=0) at end of TD
                                        // is followed by a new ACK(NumP>0) for
                                        // the next TD, OR if host parked it
                                        // expects ERDY — setting bi_fc_data_q
                                        // when ALL inflight are acked is safe
                                        // (host ignores unsolicited ERDY if
                                        // already polling), EXCEPT never clear
                                        // bi_win_nump_q while more packets are
                                        // still in flight (bi_inflight > acked)
                                        // unless it was the final ACK!
                                        bi_win_nump_q <= 5'd0;
                                        if (bi_inflight_w_u5 == bi_acked_w)
                                            bi_fc_data_q <= 1'b1;
                                    end else if (!bi_data_avail_w &&
                                                 (bi_inflight_w_u5 == bi_acked_w)) begin
                                        bi_win_nump_q <= 5'd0;
                                        bi_fc_data_q <= 1'b1;
                                        if (!bi_tp_pend_q ||
                                            (bi_tp_subtype_q == TP_SUB_ERDY)) begin
                                            bi_tp_pend_q <= 1'b1;
                                            bi_tp_subtype_q <= TP_SUB_NRDY;
                                            bi_tp_nump_q <= 5'd0;
                                        end
                                    end else begin
                                        // Data available or packets still in
                                        // flight: keep window open (do NOT send
                                        // NRDY while inflight DPHs remain!).
                                    end
                                end
                            end else if (cur_nump_q != 5'd0 && !bi_data_avail_w &&
                                         (bi_inflight_w_u5 == 5'd0)) begin
                                // Host sent an unexpected-seq IN poll while
                                // nothing is in flight and our buffer is empty
                                // (e.g. after a dropped IN packet / host reset).
                                // Reply NRDY so the host does not stall waiting
                                // forever for a DP or NRDY!
                                bi_win_nump_q <= 5'd0;
                                bi_fc_data_q  <= 1'b1;
                                if (!bi_tp_pend_q || (bi_tp_subtype_q == TP_SUB_ERDY)) begin
                                    bi_tp_pend_q    <= 1'b1;
                                    bi_tp_subtype_q <= TP_SUB_NRDY;
                                    bi_tp_nump_q    <= 5'd0;
                                end
                            end
                        end
                    end else if (ENABLE_CDC && cur_ept_q == 4'd3 && cur_dir_q) begin
                        // ----------------------------------------------------
                        // CDC Interrupt IN (EP3 IN): notification pipe (no
                        // notifications sent -> reply NRDY or STALL).
                        // ----------------------------------------------------
                        proto_release_q <= 1'b1;
                        if (ep3_halt_q) begin
                            if (!cdc_int_tp_pend_q) begin
                                cdc_int_tp_pend_q    <= 1'b1;
                                cdc_int_tp_subtype_q <= TP_SUB_STALL;
                            end
                        end else if (cur_subtype_q == TP_SUB_ACK &&
                                     cur_nump_q != 5'd0) begin
                            if (!cdc_int_tp_pend_q) begin
                                cdc_int_tp_pend_q    <= 1'b1;
                                cdc_int_tp_subtype_q <= TP_SUB_NRDY;
                            end
                        end
                    end else begin
                        proto_release_q <= 1'b1;
                    end
                end else if (cur_type_q == TYPE_DP) begin
                    // --------------------------------------------------------
                    // Data Packet Headers.
                    // --------------------------------------------------------
                    if (cur_ept_q == 4'd2 && !cur_dir_q) begin
                        if (bo_hdr_push) begin
                            bo_hdr_seq_mem[bo_hdr_wr_q]  <= cur_seq_q;
                            bo_hdr_len_mem[bo_hdr_wr_q]  <= cur_len_q;
                            bo_hdr_halt_mem[bo_hdr_wr_q] <= ep2_halt_q;
                            bo_hdr_wr_q                  <= bo_hdr_wr_q + 2'd1;
                            proto_release_q              <= 1'b1;
                        end else begin
                            // Hold until bo_hdr_fifo has room and any active
                            // EP0 DPP has drained from u_dpp_fifo.
                            hp_pending_q <= 1'b1;
                        end
                    end else if ((dpp_sink_q != DPP_NONE) || dp_done_q ||
                                 (bo_hdr_cnt_q != 3'd0)) begin
                        // Preserve strict u_dpp_fifo ordering with queued Bulk OUT DPPs.
                        hp_pending_q <= 1'b1;
                    end else if (cur_ept_q == 4'd0 && cur_setup_q) begin
                        dpp_sink_q <= DPP_EP0_SETUP;
                        setup_word_idx_q <= 3'd0;
                        setup_word0_q <= 32'h0000_0000;
                        setup_word1_q <= 32'h0000_0000;
                        ep0_state_q <= E0_WAIT_SETUP_DPP;
                        ep0_req_valid_q <= 1'b0;
                        ep0_req_setup_q <= 1'b0;
                        ep0_handler_new_q <= 1'b0;
                        ep0_handler_resp_ready_q <= 1'b0;
                        ep0_handler_words_q <= 10'd0;
                        ep0_in_req_q <= 1'b0;
                    end else if (cur_ept_q == 4'd0 && !cur_dir_q) begin
                        dpp_sink_q <= DPP_EP0_OUT;
                    end else begin
                        dpp_sink_q <= DPP_IGNORE;
                    end
                end else begin
                    proto_release_q <= 1'b1;
                end
            end

            // Pop the next queued Bulk OUT DPH metadata into the DPP sink.
            if (bo_hdr_pop) begin
                bo_hdr_rd_q <= bo_hdr_rd_q + 2'd1;
                if (bo_hdr_halt_mem[bo_hdr_rd_q] || ep2_halt_q) begin
                    dpp_sink_q     <= DPP_BO_HALT;
                    bo_receiving_q <= 1'b1;
                end else begin
                    dpp_sink_q <= DPP_BULK_OUT;
                    bo_wr_idx_q <= 9'd0;
                    bo_len_q <= bo_hdr_len_mem[bo_hdr_rd_q];
                    if (bo_occ_bad < MAX_BURST_PTR)
                        bo_len_mem[bo_wr_ptr_q[SLOT_BITS-1:0]] <= bo_hdr_len_mem[bo_hdr_rd_q];
                    bo_recv_seq_q <= bo_hdr_seq_mem[bo_hdr_rd_q];
                    bo_receiving_q <= 1'b1;
                end
            end
            case ({bo_hdr_push, bo_hdr_pop})
                2'b10: bo_hdr_cnt_q <= bo_hdr_cnt_q + 3'd1;
                2'b01: bo_hdr_cnt_q <= bo_hdr_cnt_q - 3'd1;
                default: ;
            endcase

            // ----------------------------------------------------------------
            // DPP data capture.
            // ----------------------------------------------------------------
            if (dpp_word_accept) begin
                if (dpp_fifo_data[36]) begin
                    dp_done_q <= 1'b1;
                    dp_ok_q <= dpp_fifo_data[35];
                end else begin
                    case (dpp_sink_q)
                        DPP_EP0_SETUP: begin
                            if (setup_word_idx_q == 3'd0) begin
                                setup_word0_q <= dpp_fifo_data[31:0];
                            end else if (setup_word_idx_q == 3'd1) begin
                                setup_word1_q <= dpp_fifo_data[31:0];
                            end
                            setup_word_idx_q <= setup_word_idx_q + 3'd1;
                        end
                        DPP_BULK_OUT: begin
                            if (bo_wr_idx_q < 9'd256) begin
                                bo_wr_idx_q <= bo_wr_idx_q + (dpp_fifo_hi_valid ? 9'd2 : 9'd1);
                            end
                        end
                        default: ;
                    endcase
                end
            end

            // ----------------------------------------------------------------
            // Deferred DPP completion. At this point the last payload word has
            // been captured into the setup / bulk buffer.
            // ----------------------------------------------------------------
            if (dp_done_q) begin
                dp_done_q <= 1'b0;
                case (dpp_sink_q)
                    DPP_EP0_SETUP: begin
                        // Setup ACK TP is sent even when the Setup DPP failed;
                        // retry=1 asks the host to retransmit.
                        ep0_tp_pend_q     <= 1'b1;
                        ep0_tp_subtype_q  <= TP_SUB_ACK;
                        ep0_tp_nump_q     <= 5'd1;
                        ep0_tp_seq_q      <= 5'd1;
                        ep0_tp_retry_q    <= ~(dp_ok_q &&
                                               (cur_len_q == 16'd8) &&
                                               (setup_word_idx_q >= 3'd2));
                        ep0_tp_addr_q     <= dev_addr_q;
                        ep0_state_q       <= E0_IDLE;
                        ep0_stall_q       <= 1'b0;
                        if (dp_ok_q && (cur_len_q == 16'd8) &&
                            (setup_word_idx_q >= 3'd2)) begin
                            // Parse the setup packet.
                            ep0_is_set_address_q <= 1'b0;
                            ep0_is_set_config_q  <= 1'b0;
                            ep0_stall_q          <= 1'b0;
                            ep0_resp_len_q       <= 16'd0;
                            ep0_resp_is_rom_q    <= 1'b0;
                            ep0_resp_is_handler_q <= 1'b0;
                            ep0_data_remaining_q <= 16'd0;
                            ep0_misc_word_q      <= 32'h0000_0000;
                            ep0_is_handler_q     <= 1'b0;
                            ep0_req_valid_q      <= 1'b0;
                            ep0_handler_new_q    <= 1'b0;
                            ep0_handler_resp_ready_q <= 1'b0;
                            ep0_handler_words_q  <= 10'd0;
                            ep0_in_req_q         <= 1'b0;
                            if (setup_word0_q[6:5] != 2'b00) begin
                                ep0_is_handler_q  <= 1'b1;
                                ep0_handler_new_q <= 1'b1;
                                ep0_stall_q       <= 1'b0;
                            end else begin
                            case (setup_word0_q[15:8])
                                REQ_GET_DESCRIPTOR: begin
                                    if (setup_word0_q[7] == 1'b1) begin
                                        ep0_resp_is_rom_q <= 1'b1;
                                        case (setup_word0_q[31:24])
                                            DESC_DEVICE: begin
                                                ep0_rom_base_q <= 6'd0;
                                                ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd18) ?
                                                    setup_word1_q[31:16] : 16'd18;
                                            end
                                            DESC_CONFIG: begin
                                                ep0_rom_base_q <= 6'd5;
                                                if (ENABLE_CDC) begin
                                                    ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd85) ?
                                                        setup_word1_q[31:16] : 16'd85;
                                                end else begin
                                                    ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd44) ?
                                                        setup_word1_q[31:16] : 16'd44;
                                                end
                                            end
                                            DESC_BOS: begin
                                                ep0_rom_base_q <= ENABLE_CDC ? 6'd27 : 6'd16;
                                                if (WITH_SSP) begin
                                                    ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd42) ?
                                                        setup_word1_q[31:16] : 16'd42;
                                                end else begin
                                                    ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd22) ?
                                                        setup_word1_q[31:16] : 16'd22;
                                                end
                                            end
                                            DESC_STRING: begin
                                                case (setup_word0_q[23:16])
                                                    8'd0: begin
                                                        ep0_rom_base_q <= (ENABLE_CDC ? 6'd33 : 6'd22) +
                                                                          (WITH_SSP ? 6'd5 : 6'd0);
                                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd4) ?
                                                            setup_word1_q[31:16] : 16'd4;
                                                    end
                                                    8'd1: begin
                                                        ep0_rom_base_q <= (ENABLE_CDC ? 6'd34 : 6'd23) +
                                                                          (WITH_SSP ? 6'd5 : 6'd0);
                                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd18) ?
                                                            setup_word1_q[31:16] : 16'd18;
                                                    end
                                                    8'd2: begin
                                                        ep0_rom_base_q <= (ENABLE_CDC ? 6'd39 : 6'd28) +
                                                                          (WITH_SSP ? 6'd5 : 6'd0);
                                                        if (ENABLE_CDC || WITH_SSP) begin
                                                            ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd32) ?
                                                                setup_word1_q[31:16] : 16'd32;
                                                        end else begin
                                                            ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd30) ?
                                                                setup_word1_q[31:16] : 16'd30;
                                                        end
                                                    end
                                                    8'd3: begin
                                                        ep0_rom_base_q <= (ENABLE_CDC ? 6'd47 : 6'd36) +
                                                                          (WITH_SSP ? 6'd5 : 6'd0);
                                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd10) ?
                                                            setup_word1_q[31:16] : 16'd10;
                                                    end
                                                    default: begin
                                                        ep0_resp_is_rom_q <= 1'b0;
                                                        ep0_stall_q <= 1'b1;
                                                    end
                                                endcase
                                            end
                                            default: begin
                                                ep0_resp_is_rom_q <= 1'b0;
                                                ep0_stall_q <= 1'b1;
                                            end
                                        endcase
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_GET_STATUS: begin
                                    if (setup_word0_q[7] == 1'b1) begin
                                        if (setup_word0_q[4:0] == 5'd0) begin
                                            ep0_misc_word_q <=
                                                {28'd0, u2_enable_q, u1_enable_q,
                                                 remote_wakeup_enable_q, 1'b1};
                                        end else if (setup_word0_q[4:0] == 5'd2) begin
                                            if (setup_word1_q[7:0] == 8'h81)
                                                ep0_misc_word_q <=
                                                    {31'd0, ep1_halt_q};
                                            else if (setup_word1_q[7:0] == 8'h02)
                                                ep0_misc_word_q <=
                                                    {31'd0, ep2_halt_q};
                                            else if (ENABLE_CDC && setup_word1_q[7:0] == 8'h83)
                                                ep0_misc_word_q <=
                                                    {31'd0, ep3_halt_q};
                                            else
                                                ep0_misc_word_q <= 32'd0;
                                        end else begin
                                            ep0_misc_word_q <= 32'd0;
                                        end
                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd2) ?
                                            setup_word1_q[31:16] : 16'd2;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_GET_CONFIGURATION: begin
                                    if (setup_word0_q[7] == 1'b1) begin
                                        ep0_misc_word_q <= {31'd0, configured_q};
                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd1) ?
                                            setup_word1_q[31:16] : 16'd1;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_GET_INTERFACE: begin
                                    if (setup_word0_q[7] == 1'b1) begin
                                        ep0_misc_word_q <= 32'h0000_0000;
                                        ep0_resp_len_q <= (setup_word1_q[31:16] < 16'd1) ?
                                            setup_word1_q[31:16] : 16'd1;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_SET_ADDRESS: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word0_q[4:0] == 5'd0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        ep0_is_set_address_q <= 1'b1;
                                        ep0_set_address_value_q <= setup_word0_q[22:16];
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_SET_CONFIGURATION: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word0_q[4:0] == 5'd0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        ep0_is_set_config_q <= 1'b1;
                                        ep0_set_config_value_q <= setup_word0_q[23:16];
                                        ep1_halt_q <= 1'b0;
                                        ep2_halt_q <= 1'b0;
                                        ep3_halt_q <= 1'b0;
                                        ep1_reset_seq_q <= 1'b1;
                                        ep2_reset_seq_q <= 1'b1;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_SET_INTERFACE: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        ep0_stall_q <= 1'b0;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_SET_FEATURE: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        if (setup_word0_q[31:16] == 16'd0) begin
                                            if (setup_word1_q[7:0] == 8'h81)
                                                ep1_halt_q <= 1'b1;
                                            if (setup_word1_q[7:0] == 8'h02)
                                                ep2_halt_q <= 1'b1;
                                            if (ENABLE_CDC && setup_word1_q[7:0] == 8'h83)
                                                ep3_halt_q <= 1'b1;
                                        end else if (setup_word0_q[31:16] == 16'd1 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            remote_wakeup_enable_q <= 1'b1;
                                        end else if (setup_word0_q[31:16] == 16'd48 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            u1_enable_q <= 1'b1;
                                        end else if (setup_word0_q[31:16] == 16'd49 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            u2_enable_q <= 1'b1;
                                        end
                                        ep0_stall_q <= 1'b0;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                REQ_CLEAR_FEATURE: begin
                                    if (setup_word0_q[7] == 1'b0 &&
                                        setup_word1_q[31:16] == 16'd0) begin
                                        if (setup_word0_q[31:16] == 16'd0) begin
                                            if (setup_word1_q[7:0] == 8'h81)
                                                ep1_halt_q <= 1'b0;
                                            if (setup_word1_q[7:0] == 8'h02)
                                                ep2_halt_q <= 1'b0;
                                            if (ENABLE_CDC && setup_word1_q[7:0] == 8'h83)
                                                ep3_halt_q <= 1'b0;
                                            if (setup_word1_q[7:0] == 8'h81)
                                                ep1_reset_seq_q <= 1'b1;
                                            if (setup_word1_q[7:0] == 8'h02)
                                                ep2_reset_seq_q <= 1'b1;
                                        end else if (setup_word0_q[31:16] == 16'd1 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            remote_wakeup_enable_q <= 1'b0;
                                        end else if (setup_word0_q[31:16] == 16'd48 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            u1_enable_q <= 1'b0;
                                        end else if (setup_word0_q[31:16] == 16'd49 &&
                                                     setup_word1_q[15:0] == 16'd0) begin
                                            u2_enable_q <= 1'b0;
                                        end
                                        ep0_stall_q <= 1'b0;
                                    end else begin
                                        ep0_stall_q <= 1'b1;
                                    end
                                end

                                default: ep0_stall_q <= 1'b1;
                            endcase
                            end

                            ep0_parse_pending_q <= 1'b1;
                        end
                    end

                    DPP_EP0_OUT: begin
                        if (ep0_stall_eff) begin
                            ep0_tp_pend_q     <= 1'b1;
                            ep0_tp_subtype_q  <= TP_SUB_STALL;
                            ep0_tp_nump_q     <= 5'd0;
                            ep0_tp_seq_q      <= 5'd0;
                            ep0_tp_retry_q    <= 1'b0;
                            ep0_tp_addr_q     <= dev_addr_q;
                            ep0_stall_q       <= 1'b0;
                            ep0_state_q       <= E0_IDLE;
                        end else begin
                            ep0_tp_pend_q     <= 1'b1;
                            ep0_tp_subtype_q  <= TP_SUB_ACK;
                            ep0_tp_nump_q     <= 5'd1;
                            ep0_tp_seq_q      <= dp_ok_q ? (cur_seq_q + 5'd1) : cur_seq_q;
                            ep0_tp_retry_q    <= ~dp_ok_q;
                            ep0_tp_addr_q     <= dev_addr_q;
                            ep0_state_q       <= E0_WAIT_STATUS;
                        end
                    end

                    DPP_BULK_OUT: begin
                        bo_receiving_q <= 1'b0;
                        if (dp_ok_q && (bo_recv_seq_q == bo_seq_q) && (bo_occ_bad < MAX_BURST_PTR)) begin
                            bo_ok_q <= 1'b1;
                            bo_seq_q <= bo_seq_q + 5'd1;
                            bo_wr_ptr_q <= bo_wr_ptr_q + PTR_ONE;
                            bo_tp_pend_q <= 1'b1;
                            bo_tp_subtype_q <= TP_SUB_ACK;
                            bo_tp_nump_q <= bo_nump_good;
                            bo_tp_seq_q <= bo_seq_q + 5'd1;
                            bo_tp_retry_q <= 1'b0;
                            if (bo_nump_good == 5'd0)
                                bo_need_erdy_q <= 1'b1;
                        end else if (dp_ok_q && (bo_recv_seq_q == bo_seq_q)) begin
                            // All 8 slots already full: reject with NRDY and
                            // send ERDY once a slot drains.
                            bo_ok_q <= 1'b0;
                            bo_tp_pend_q <= 1'b1;
                            bo_tp_subtype_q <= TP_SUB_NRDY;
                            bo_tp_nump_q <= 5'd0;
                            bo_tp_seq_q <= bo_seq_q;
                            bo_tp_retry_q <= 1'b0;
                            bo_need_erdy_q <= 1'b1;
                        end else if (bo_recv_seq_q == bo_seq_q) begin
                            // Expected sequence, but the DPP was corrupt: keep
                            // the expected sequence and request a retry.
                            bo_ok_q <= 1'b0;
                            bo_tp_pend_q <= 1'b1;
                            bo_tp_subtype_q <= TP_SUB_ACK;
                            bo_tp_nump_q <= bo_nump_bad;
                            bo_tp_seq_q <= bo_seq_q;
                            bo_tp_retry_q <= 1'b1;
                            if (bo_nump_bad == 5'd0)
                                bo_need_erdy_q <= 1'b1;
                        end else begin
                            // Out-of-window sequence: discard the DPP, do not
                            // advance the sequence, and ACK the expected one.
                            bo_ok_q <= 1'b0;
                            bo_tp_pend_q <= 1'b1;
                            bo_tp_subtype_q <= TP_SUB_ACK;
                            bo_tp_nump_q <= bo_nump_bad;
                            bo_tp_seq_q <= bo_seq_q;
                            bo_tp_retry_q <= 1'b0;
                            if (bo_nump_bad == 5'd0)
                                bo_need_erdy_q <= 1'b1;
                        end
                    end

                    DPP_BO_HALT: begin
                        bo_receiving_q  <= 1'b0;
                        bo_tp_pend_q    <= 1'b1;
                        bo_tp_subtype_q <= TP_SUB_STALL;
                        bo_tp_nump_q    <= 5'd0;
                        bo_tp_seq_q     <= 5'd0;
                        bo_tp_retry_q   <= 1'b0;
                    end

                    DPP_IGNORE: begin
                        proto_release_q <= 1'b1;
                    end

                    default: begin
                        proto_release_q <= 1'b1;
                    end
                endcase
                dpp_sink_q <= DPP_NONE;
            end

            // ----------------------------------------------------------------
            // Bulk OUT ERDY after the host saw NumP=0 and a slot is free.
            // ----------------------------------------------------------------
            if (configured_q && bo_need_erdy_q && !bo_tp_pend_q &&
                !bo_receiving_q && !dp_done_q && !link_rx_hp_valid && !hp_pending_q &&
                (bo_hdr_cnt_q == 3'd0) &&
                (bo_occ_bad < MAX_BURST_PTR)) begin
                bo_tp_pend_q <= 1'b1;
                bo_tp_subtype_q <= TP_SUB_ERDY;
                bo_tp_nump_q <= bo_nump_bad;
                bo_tp_seq_q <= 5'd0;
                bo_tp_retry_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // Bulk OUT drain to the user stream.
            // ----------------------------------------------------------------
            if (!bo_drain_active_q) begin
                if (bo_rd_ptr_q != bo_wr_ptr_q) begin
                    if (bo_len_mem[bo_rd_ptr_q[SLOT_BITS-1:0]] == 16'd0) begin
                        bo_rd_ptr_q <= bo_rd_ptr_q + PTR_ONE;
                    end else begin
                        bo_drain_len_q <= bo_len_mem[bo_rd_ptr_q[SLOT_BITS-1:0]];
                        bo_word_count_q <= bo_rd_words;
                        bo_rd_idx_q <= 9'd0;
                        bo_drain_active_q <= 1'b1;
                    end
                end
            end else if (bulk_out_ready) begin
                if (bo_last_word) begin
                    bo_drain_active_q <= 1'b0;
                    bo_rd_ptr_q <= bo_rd_ptr_q + PTR_ONE;
                end else begin
                    bo_rd_idx_q <= bo_next_word_w;
                end
            end

            // ----------------------------------------------------------------
            // Bulk IN buffer fill (with automatic ZLP idle flush for CDC-ACM).
            // ----------------------------------------------------------------
            if (bulk_in_valid && bulk_in_ready) begin
                bi_zlp_timer_q <= 14'd0;
                if (bulk_in_last || (bi_wr_next_idx_w == 9'd256)) begin
                    bi_len_mem[bi_wr_ptr_q[SLOT_BITS-1:0]] <= bi_wr_next_len_w;
                    bi_wr_ptr_q <= bi_wr_ptr_q + PTR_ONE;
                    bi_wr_idx_q <= 9'd0;
                    bi_byte_count_q <= 12'd0;
                    bi_need_zlp_q <= ENABLE_CDC && (bi_wr_next_len_w == 16'd1024);
                end else begin
                    bi_wr_idx_q <= bi_wr_next_idx_w;
                    bi_byte_count_q <= bi_wr_next_len_w[11:0];
                    bi_need_zlp_q <= 1'b0;
                end
            end else if (ENABLE_CDC && configured_q && bi_need_zlp_q &&
                         !bulk_in_valid && (bi_wr_idx_q == 9'd0) &&
                         (bi_occ < MAX_BURST_PTR)) begin
                if (bi_zlp_timer_q >= CDC_ZLP_LIMIT) begin
                    bi_len_mem[bi_wr_ptr_q[SLOT_BITS-1:0]] <= 16'd0;
                    bi_wr_ptr_q <= bi_wr_ptr_q + PTR_ONE;
                    bi_need_zlp_q <= 1'b0;
                    bi_zlp_timer_q <= 14'd0;
                end else begin
                    bi_zlp_timer_q <= bi_zlp_timer_q + 14'd1;
                end
            end else begin
                bi_zlp_timer_q <= 14'd0;
            end

            if (bulk_in_valid) begin
                bi_wr_idle_q <= 11'd0;
            end else if (bi_wr_idle_q != BI_IDLE_LIMIT) begin
                bi_wr_idle_q <= bi_wr_idle_q + 11'd1;
            end

            // User-requested IN flush: drop complete unsent packets and the
            // packet being written. Sent packets remain until acknowledged,
            // so the host sequence numbers stay in step.
            if (bulk_in_flush) begin
                bi_wr_ptr_q <= bi_snd_ptr_q;
                bi_wr_idx_q <= 9'd0;
                bi_byte_count_q <= 12'd0;
                bi_fc_data_q <= 1'b0;
                bi_need_zlp_q <= 1'b0;
                bi_zlp_timer_q <= 14'd0;
                if (bi_tp_pend_q && (bi_tp_subtype_q == TP_SUB_ERDY))
                    bi_tp_pend_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // Bulk IN DPH issuing.
            // ----------------------------------------------------------------
            // After an NRDY, advertise readiness when a packet is queued.
            // Do not overwrite bi_fc_data_q on the same cycle a Bulk IN ACK TP
            // arrives (the ACK handler above already processed the new window).
            // Note: bi_fc_data_q is asserted ONLY when the host is parked in
            // flow control (after NRDY, EOB, or NumP=0). Even if bi_fc_data_q
            // was cleared when queuing ERDY, if the host receives a duplicate
            // or stale ACK while data sits waiting, never hold ERDY back
            // once bi_fc_data_q is set and data is available!
            if (configured_q && bi_fc_data_q && bi_data_avail_w &&
                !bi_fc_eob_q && !bi_fc_short_q &&
                !bi_tp_pend_q && !ep1_halt_q &&
                !(hp_pending_q && (cur_type_q == TYPE_TP) &&
                  (cur_ept_q == 4'd1) && cur_dir_q) &&
                !(job_inprogress_q && (job_kind_q == JK_BI_DP))) begin
                bi_tp_pend_q <= 1'b1;
                bi_tp_subtype_q <= TP_SUB_ERDY;
                bi_tp_nump_q <= MAX_BURST_U5;
                bi_fc_data_q <= 1'b0;
            end

            if (bi_dp_start_w) begin
                bi_dp_pend_q <= 1'b1;
                bi_dp_seq_q <= bi_snd_seq;
                bi_dp_len_q <= bi_snd_len;
                bi_dp_eob_q <= bi_snd_eob;
                bi_dp_slot_q <= bi_snd_ptr_q[SLOT_BITS-1:0];
                bi_snd_ptr_q <= bi_snd_ptr_q + PTR_ONE;
                if (bi_snd_eob) begin
                    bi_fc_eob_q <= 1'b1;
                    bi_win_nump_q <= 5'd0;
                end
                if (bi_snd_len != 16'd1024) begin
                    bi_fc_short_q <= 1'b1;
                    bi_win_nump_q <= 5'd0;
                end
            end

            // Note: bi_fc_eob_q / bi_fc_short_q clear on final ACK above.

            // ----------------------------------------------------------------
            // EP0 setup parse decision (one cycle after the setup packet, so
            // the registered stall/length results are stable).
            // ----------------------------------------------------------------
            if (ep0_parse_pending_q) begin
                ep0_parse_pending_q <= 1'b0;
                if (ep0_stall_q) begin
                    ep0_state_q <= E0_WAIT_STALL_STAGE;
                end else if (ep0_is_handler_q) begin
                    ep0_state_q <= E0_HANDLER_WAIT;
                end else if (setup_word0_q[7] == 1'b1 &&
                             ep0_resp_len_q != 16'd0) begin
                    ep0_state_q <= E0_WAIT_IN_REQ;
                end else begin
                    ep0_state_q <= E0_WAIT_STATUS;
                end
            end

            // EP0 request handler IN buffer fill.
            if (ep0_req_in_valid && ep0_req_in_ready) begin
                if (ep0_req_in_last) begin
                    ep0_handler_resp_ready_q <= 1'b1;
                    ep0_handler_len_q <=
                        {4'd0, ep0_handler_words_q, 2'b00} +
                        {13'd0, popcount4(ep0_req_in_be)};
                end
                ep0_handler_words_q <= ep0_handler_words_q + 10'd1;
            end

            // Start the handler IN data stage once the response is complete
            // and the host has requested it.
            if (ep0_state_q == E0_HANDLER_WAIT && ep0_is_handler_q &&
                ep0_in_req_q && ep0_handler_resp_ready_q &&
                !ep0_req_stall) begin
                ep0_resp_len_q       <= ep0_handler_eff_len_w;
                ep0_resp_is_handler_q <= 1'b1;
                ep0_data_remaining_q <= ep0_handler_first_rem_w;
                ep0_dp_pend_q        <= 1'b1;
                ep0_dp_seq_q         <= ep0_in_req_seq_q;
                ep0_dp_len_q         <= ep0_handler_first_chunk_w;
                ep0_send_word_q      <= 10'd0;
                ep0_send_remaining_q <= ep0_handler_first_chunk_w;
                ep0_in_req_q         <= 1'b0;
                ep0_state_q          <= E0_WAIT_STATUS;
            end

            // ----------------------------------------------------------------
            // Bulk IN ACK TP handling was done above. Retry handling is kept
            // small: rewind the sequence and let the datapath resend.
            // ----------------------------------------------------------------

            // ----------------------------------------------------------------
            // Job arbiter and completion.
            // ----------------------------------------------------------------
            if (job_accept) begin
                if (job_accept_dp) begin
                    job_inprogress_q <= 1'b1;
                    job_kind_q <= sel_kind;
                    job_dpp_q <= 1'b1;
                    job_release_rx_q <= (sel_kind == JK_EP0_DP);
                end
                case (sel_kind)
                    JK_EP0_TP: ep0_tp_pend_q <= 1'b0;
                    JK_EP0_DP: ep0_dp_pend_q <= 1'b0;
                    JK_BO_TP: begin
                        bo_tp_pend_q <= 1'b0;
                        if (bo_tp_subtype_q == TP_SUB_ERDY)
                            bo_need_erdy_q <= 1'b0;
                    end
                    JK_CDC_INT_TP: begin
                        cdc_int_tp_pend_q <= 1'b0;
                    end
                    JK_BI_DP: begin
                        bi_dp_pend_q <= 1'b0;
                        bi_send_slot_q <= bi_dp_slot_q;
                        bi_send_word_q <= 9'd0;
                        bi_send_remaining_q <= bi_dp_len_q;
                        bi_send_zlp_q <= (bi_dp_len_q == 16'd0);
                    end
                    JK_BI_TP: begin
                        bi_tp_pend_q <= 1'b0;
                        if (bi_tp_subtype_q == TP_SUB_ERDY) begin
                            bi_fc_data_q <= 1'b0;
                        end else if (bi_tp_subtype_q == TP_SUB_NRDY) begin
                            bi_fc_data_q <= 1'b1;
                        end
                    end
                    default: ;
                endcase
            end

            if (job_done) begin
                job_inprogress_q <= 1'b0;
            end

            // ----------------------------------------------------------------
            // DPP source pointer updates.
            // ----------------------------------------------------------------
            if (job_inprogress_q && link_tx_dpp_ready) begin
                if (job_kind_q == JK_EP0_DP && ep0_dpp_valid) begin
                    if (ep0_send_remaining_q >= 16'd4) begin
                        ep0_send_remaining_q <= ep0_send_remaining_q - 16'd4;
                        ep0_send_word_q <= ep0_send_word_q + 10'd1;
                    end else begin
                        ep0_send_remaining_q <= 16'd0;
                    end
                end else if (job_kind_q == JK_BI_DP && bi_dpp_valid) begin
                    if (bi_send_zlp_q) begin
                        bi_send_zlp_q <= 1'b0;
                    end else if (bi_send_remaining_q >= 16'd4) begin
                        bi_send_remaining_q <= bi_send_remaining_q -
                                               (tx_dpp_quad_valid_w ? 16'd16 : tx_dpp_hi_valid_w ? 16'd8 : 16'd4);
                        bi_send_word_q <= bi_next_word_w;
                    end else begin
                        bi_send_remaining_q <= 16'd0;
                    end
                end
            end

            // CLEAR_FEATURE(ENDPOINT_HALT) / SET_CONFIGURATION sequence reset.
            if (ep1_reset_seq_q) begin
                bi_ack_seq_q <= 5'd0;
                bi_snd_ptr_q <= bi_ack_ptr_q;
                bi_win_seq_q <= 5'd0;
                bi_win_nump_q <= 5'd0;
                bi_fc_eob_q <= 1'b0;
                bi_fc_short_q <= 1'b0;
                bi_fc_data_q <= 1'b0;
                bi_tp_pend_q <= 1'b0;
                bi_need_zlp_q <= 1'b0;
                bi_zlp_timer_q <= 14'd0;
            end
            if (ep2_reset_seq_q) begin
                bo_seq_q <= 5'd0;
                bo_need_erdy_q <= 1'b0;
            end

        end
    end

    // -------------------------------------------------------------------------
    // Bulk memory read/write ports (synchronous reads infer Block RAM).
    // -------------------------------------------------------------------------
    wire bo_mem_we_w = dpp_word_accept && !dpp_fifo_data[36] &&
                       (dpp_sink_q == DPP_BULK_OUT) && (bo_occ_bad < MAX_BURST_PTR) &&
                       (bo_wr_idx_q < 9'd256);
    wire [SLOT_BITS+7:0] bo_mem_waddr_w = {bo_wr_ptr_q[SLOT_BITS-1:0], bo_wr_idx_q[7:0]};
    wire [SLOT_BITS+7:0] bo_mem_raddr_w =
        (!bo_drain_active_q) ? {bo_rd_ptr_q[SLOT_BITS-1:0], 8'd0} :
        (bulk_out_ready ? {bo_rd_ptr_q[SLOT_BITS-1:0], bo_next_word_w[7:0]} :
                          {bo_rd_ptr_q[SLOT_BITS-1:0], bo_rd_idx_q[7:0]});

    wire bi_mem_we_w = bulk_in_valid && bulk_in_ready;
    wire [SLOT_BITS+7:0] bi_mem_waddr_w = {bi_wr_ptr_q[SLOT_BITS-1:0], bi_wr_idx_q[7:0]};
    wire bi_mem_re_w = (job_accept_dp && (sel_kind == JK_BI_DP)) ||
                       (job_inprogress_q && (job_kind_q == JK_BI_DP) &&
                        link_tx_dpp_ready && bi_dpp_valid);
    wire [SLOT_BITS+7:0] bi_mem_raddr_w =
        (job_accept_dp && (sel_kind == JK_BI_DP)) ?
        {bi_dp_slot_q, 8'd0} :
        {bi_send_slot_q, bi_next_word_w[7:0]};

    if (WIDE_BULK) begin : g_wide_bulk_ram
        // Each DPP starts at dword zero. Gen2 pairs precede any single-word
        // tail, so a pair always occupies one row of the even and odd banks.
        logic [31:0] bo_even [0:MEM_WORDS/2-1];
        logic [31:0] bo_odd  [0:MEM_WORDS/2-1];
        logic [31:0] bo_even_q, bo_odd_q;
        wire [63:0] bi_pair;

        always_ff @(posedge clk) begin
            if (bo_mem_we_w && !bo_wr_idx_q[0])
                bo_even[bo_mem_waddr_w[SLOT_BITS+7:1]] <= dpp_fifo_data[31:0];
            if (bo_mem_we_w && (bo_wr_idx_q[0] || dpp_fifo_hi_valid))
                bo_odd[bo_mem_waddr_w[SLOT_BITS+7:1]] <= dpp_fifo_hi_valid ?
                                                        dpp_fifo_data[69:38] : dpp_fifo_data[31:0];
            bo_even_q <= bo_even[bo_mem_raddr_w[SLOT_BITS+7:1]];
            bo_odd_q  <= bo_odd[bo_mem_raddr_w[SLOT_BITS+7:1]];
        end
        assign bulk_out_data = {bo_odd_q, bo_even_q};

        if (QUAD_TX) begin : g_quad
            // Alternate 64-bit writes between banks, read both at once.
            // The read enable holds both halves together during a stall.
            logic [63:0] bank0 [0:MEM_WORDS/4-1];
            logic [63:0] bank1 [0:MEM_WORDS/4-1];
            logic [63:0] lo_q, hi_q;
            always_ff @(posedge clk) begin
                if (bi_mem_we_w && !bi_mem_waddr_w[1]) bank0[bi_mem_waddr_w[SLOT_BITS+7:2]] <= bulk_in_data;
                if (bi_mem_we_w &&  bi_mem_waddr_w[1]) bank1[bi_mem_waddr_w[SLOT_BITS+7:2]] <= bulk_in_data;
                if (bi_mem_re_w) begin
                    lo_q <= bank0[bi_mem_raddr_w[SLOT_BITS+7:2]];
                    hi_q <= bank1[bi_mem_raddr_w[SLOT_BITS+7:2]];
                end
            end
            assign bi_pair = bi_send_word_q[1] ? hi_q : lo_q;
            assign tx_dpp_quad_data_w = hi_q;
        end else begin : g_pair
            logic [63:0] mem [0:MEM_WORDS/2-1];
            logic [63:0] pair_q;
            always_ff @(posedge clk) begin
                if (bi_mem_we_w) mem[bi_mem_waddr_w[SLOT_BITS+7:1]] <= bulk_in_data;
                if (bi_mem_re_w) pair_q <= mem[bi_mem_raddr_w[SLOT_BITS+7:1]];
            end
            assign bi_pair = pair_q;
            assign tx_dpp_quad_data_w = '0;
        end
        assign bi_wr_bytes_w = {1'b0, popcount4(bulk_in_keep[3:0])} +
                               {1'b0, popcount4(bulk_in_keep[7:4])};
        assign bi_dpp_data = bi_send_word_q[0] ? bi_pair[63:32] : bi_pair[31:0];
        assign tx_dpp_hi_data_w = bi_pair[63:32];
    end else begin : g_narrow_bulk_ram
        logic [31:0] bo_mem [0:MEM_WORDS-1];
        logic [31:0] bi_mem [0:MEM_WORDS-1];
        logic [31:0] bo_rd_data_q, bi_rd_data_q;

        always_ff @(posedge clk) begin
            if (bo_mem_we_w)
                bo_mem[bo_mem_waddr_w] <= dpp_fifo_data[31:0];
            bo_rd_data_q <= bo_mem[bo_mem_raddr_w];
        end
        assign bulk_out_data = bo_rd_data_q;

        always_ff @(posedge clk) begin
            if (bi_mem_we_w)
                bi_mem[bi_mem_waddr_w] <= bulk_in_data;
            if (bi_mem_re_w)
                bi_rd_data_q <= bi_mem[bi_mem_raddr_w];
        end
        assign bi_wr_bytes_w = {1'b0, popcount4(bulk_in_keep)};
        assign bi_dpp_data = bi_rd_data_q;
        assign tx_dpp_hi_data_w = 32'd0;
        assign tx_dpp_quad_data_w = '0;
    end

    always_ff @(posedge clk) begin
        if (ep0_req_in_valid && ep0_req_in_ready) begin
            ep0_handler_mem[ep0_handler_words_q[8:0]] <= ep0_req_in_data;
        end
    end

endmodule

`default_nettype wire

// ===== rtl/common/usb3_ila_stub.sv =====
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

// ===== rtl/common/usb_10g_device.sv =====
//==============================================================================
// Module Name  : usb_10g_device
// Description  : Core top-level USB 3.2 Gen 2x1 (10 Gbps SuperSpeedPlus, with
//                Gen 1x1 5 Gbps fallback) device: clock generation, reset sync,
//                dual-speed Kintex-7 GTXE2 QPLL PHY, SuperSpeedPlus Link Layer,
//                vendor Bulk or optional CDC-ACM (with 42B BOS SSP capability)
//                and 32 KB internal loopback FIFO.
// Clock Domain : clk200_p/n (200 MHz), internal clk125 (125 MHz) & clk_oob
//                (15.625 MHz), GTX tx_clk/rx_clk (62.5 MHz @ 5G, 125 MHz @ 10G).
// Reset Type   : internal active-high core reset from PLL lock.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb_10g_device #(
    parameter bit          DIRECTED_LOOPBACK   = 1'b0,
    parameter bit          LOOPBACK_CAPABLE    = 1'b1,
    parameter bit          WITH_LPM            = 1'b0,
    parameter int          MAX_BURST           = 16,
    parameter int          BULK_IN_IDLE_CYCLES = 1024,
    parameter bit          ENABLE_CDC          = 1'b0,
    parameter bit          GEN2_CAPABLE        = 1'b1,
    parameter bit          RX_POLARITY_INVERT  = 1'b0,
    parameter bit          USE_FABRIC_REFCLK   = 1'b0,
    parameter bit          USE_NORTH_REFCLK    = 1'b1,
    parameter logic [71:0] RXCDR_CFG_GEN1      = 72'h0388008BFF40200008,
    parameter logic [71:0] RXCDR_CFG_GEN2      = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2     = 1'b1,
    parameter bit          WIDE_BULK           = 1'b1,
    parameter bit          EARLY_BULK_IN       = 1'b1,
    parameter logic [1:0]  BULK_T2_HOLD        = 2'd3,
    parameter bit          STREAM_BENCH        = 1'b0
) (
    input  wire clk200_p,
    input  wire clk200_n,
    input  wire ref125_p,
    input  wire ref125_n,
    output wire sfp_tx_p,
    output wire sfp_tx_n,
    input  wire sfp_rx_p,
    input  wire sfp_rx_n,
    output wire user_led0,
    output wire user_led1,
    output wire user_led2
);
    wire clk125_w;
    wire clk_oob_w;
    wire pll_locked_w;
    wire core_rst_w;

    localparam int BULK_BYTES = WIDE_BULK ? 8 : 4;
    wire        bulk_out_valid_w, bulk_out_ready_w, bulk_out_last_w;
    wire [BULK_BYTES*8-1:0] bulk_out_data_w;
    wire [BULK_BYTES-1:0]   bulk_out_keep_w;
    wire        bulk_in_valid_w, bulk_in_ready_w, bulk_in_last_w;
    wire [BULK_BYTES*8-1:0] bulk_in_data_w;
    wire [BULK_BYTES-1:0]   bulk_in_keep_w;
    wire        cdc_dtr_w, cdc_rts_w;

    wire        phy_rx_valid_w;
    wire [31:0] phy_rx_data_w;
    wire        phy_rx_hi_valid_w, phy_tx_hi_valid_w;
    wire [31:0] phy_rx_hi_data_w, phy_tx_hi_data_w;
    wire        phy_tx_quad_valid_w;
    wire [63:0] phy_tx_quad_data_w;
    wire [3:0]  phy_rx_ctrl_w;
    wire        phy_lc_valid_w, phy_lc_ready_w;
    wire [31:0] phy_lc_data_w;
    wire        phy_tx_valid_w, phy_tx_ready_w, phy_tx_first_w, phy_tx_last_w;
    wire [31:0] phy_tx_data_w;
    wire [3:0]  phy_tx_ctrl_w;
    wire        phy_tx_lc_valid_w, phy_tx_lc_ready_w;
    wire [31:0] phy_tx_lc_data_w;
    wire        u0_w, gen2_active_w, link_reset_w, link_activity_w;
    wire        recovery_req_w, usb_configured_w;
    wire        lgo_u1_w, lgo_u2_w, lgo_u3_w, lpma_w, tx_pending_w;
    wire [7:0]  u2_timeout_w;
    wire [15:0] compliance_ping_w;
    (* keep = "true" *) wire [15:0] rx_error_count_w;
    wire        warm_reset_w, remote_wakeup_w, u1_enable_w, u2_enable_w;
    wire [4:0]  ltssm_state_w;
    wire [63:0] dbg_phy_w, dbg_top_w;
    wire [21:0] dbg_clk_cnt_w;
    wire [31:0] dbg_ctrl_w, dbg_stat_w;
    wire        phy_ready_w;
    wire        ep0_req_setup_w, ep0_req_valid_w, ep0_req_stall_w, ep0_req_done_w;
    wire [7:0]  ep0_req_type_w, ep0_req_request_w;
    wire [15:0] ep0_req_value_w, ep0_req_index_w, ep0_req_length_w;
    wire        ep0_req_in_valid_w, ep0_req_in_ready_w, ep0_req_in_last_w;
    wire [31:0] ep0_req_in_data_w;
    wire [3:0]  ep0_req_in_be_w;
    wire        ep0_req_out_valid_w, ep0_req_out_last_w;
    wire [31:0] ep0_req_out_data_w;
    wire [3:0]  ep0_req_out_be_w;

    usb3_clockgen u_clockgen (
        .clk200_p (clk200_p),
        .clk200_n (clk200_n),
        .clk125   (clk125_w),
        .clk_oob  (clk_oob_w),
        .locked   (pll_locked_w)
    );

    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) u_reset_sync (
        .clk        (clk125_w),
        .pll_locked (pll_locked_w),
        .rst        (core_rst_w)
    );

    localparam bit STREAM = STREAM_BENCH && WIDE_BULK && !ENABLE_CDC && GEN2_CAPABLE;
    wire [127:0] stream_status_w;
    if (STREAM) begin : g_stream
        usb3_bulk_stream u_stream (
            .clk(clk125_w), .rst(core_rst_w | link_reset_w),
            .configured(usb_configured_w), .gen2_active(gen2_active_w),
            .out_valid(bulk_out_valid_w), .out_ready(bulk_out_ready_w),
            .out_data(bulk_out_data_w), .out_keep(bulk_out_keep_w), .out_last(bulk_out_last_w),
            .in_valid(bulk_in_valid_w), .in_ready(bulk_in_ready_w),
            .in_data(bulk_in_data_w), .in_keep(bulk_in_keep_w), .in_last(bulk_in_last_w),
            .status(stream_status_w)
        );
    end else begin : g_loopback
        assign stream_status_w = '0;
        usb3_bulk_loopback #(
            .DATA_WIDTH (8*BULK_BYTES),
            .KEEP_WIDTH (BULK_BYTES),
            .FIFO_DEPTH (32768/BULK_BYTES)
        ) u_bulk_loopback (
            .clk           (clk125_w),
            // Keep data across Recovery, not across link reset.
            .rst           (core_rst_w | link_reset_w),
            .s_axis_tvalid (bulk_out_valid_w),
            .s_axis_tready (bulk_out_ready_w),
            .s_axis_tdata  (bulk_out_data_w),
            .s_axis_tkeep  (bulk_out_keep_w),
            .s_axis_tlast  (bulk_out_last_w),
            .m_axis_tvalid (bulk_in_valid_w),
            .m_axis_tready (bulk_in_ready_w),
            .m_axis_tdata  (bulk_in_data_w),
            .m_axis_tkeep  (bulk_in_keep_w),
            .m_axis_tlast  (bulk_in_last_w)
        );
    end

    usb3_phy #(
        .WIDE_BULK         (WIDE_BULK),
        .EARLY_BULK_IN     (EARLY_BULK_IN),
        .GEN2_CAPABLE      (GEN2_CAPABLE),
        .USE_FABRIC_REFCLK (USE_FABRIC_REFCLK),
        .USE_NORTH_REFCLK  (USE_NORTH_REFCLK),
        .RXCDR_CFG_GEN1    (RXCDR_CFG_GEN1),
        .RXCDR_CFG_GEN2    (RXCDR_CFG_GEN2),
        .ENABLE_DFE_GEN2   (ENABLE_DFE_GEN2)
    ) u_phy (
        .sys_clk               (clk125_w),
        .sys_rst               (core_rst_w),
        .refclk_p              (ref125_p),
        .refclk_n              (ref125_n),
        .refclk_fabric         (clk125_w),
        .oob_clk               (clk_oob_w),
        .tx_polarity           (1'b0),
        .rx_polarity           (RX_POLARITY_INVERT),
        .tx_p                  (sfp_tx_p),
        .tx_n                  (sfp_tx_n),
        .rx_p                  (sfp_rx_p),
        .rx_n                  (sfp_rx_n),
        .tx_valid              (phy_tx_valid_w),
        .tx_ready              (phy_tx_ready_w),
        .tx_data               (phy_tx_data_w),
        .tx_hi_valid           (phy_tx_hi_valid_w),
        .tx_hi_data            (phy_tx_hi_data_w),
        .tx_quad_valid         (phy_tx_quad_valid_w),
        .tx_quad_data          (phy_tx_quad_data_w),
        .tx_ctrl               (phy_tx_ctrl_w),
        .tx_first              (phy_tx_first_w),
        .tx_last               (phy_tx_last_w),
        .tx_lc_valid           (phy_tx_lc_valid_w),
        .tx_lc_ready           (phy_tx_lc_ready_w),
        .tx_lc_data            (phy_tx_lc_data_w),
        .rx_valid              (phy_rx_valid_w),
        .rx_data               (phy_rx_data_w),
        .rx_hi_valid           (phy_rx_hi_valid_w),
        .rx_hi_data            (phy_rx_hi_data_w),
        .rx_ctrl               (phy_rx_ctrl_w),
        .rx_lc_valid           (phy_lc_valid_w),
        .rx_lc_ready           (phy_lc_ready_w),
        .rx_lc_data            (phy_lc_data_w),
        .directed_recovery     (recovery_req_w),
        .link_activity         (link_activity_w),
        .lgo_u1                (lgo_u1_w),
        .lgo_u2                (lgo_u2_w),
        .lgo_u3                (lgo_u3_w),
        .lpma                  (lpma_w),
        .tx_pending            (tx_pending_w),
        .u2_timeout            (u2_timeout_w),
        .directed_loopback     (DIRECTED_LOOPBACK),
        .loopback_capable      (LOOPBACK_CAPABLE),
        .remote_wakeup_req     (remote_wakeup_w),
        .phy_ready             (phy_ready_w),
        .gen2_active           (gen2_active_w),
        .u0                    (u0_w),
        .recovery              (),
        .polling_idle          (),
        .ess_inactive          (),
        .hot_reset             (),
        .loopback              (),
        .compliance            (),
        .warm_reset            (warm_reset_w),
        .compliance_ping_count (compliance_ping_w),
        .rx_error_count        (rx_error_count_w),
        .u1                    (),
        .u2                    (),
        .u3                    (),
        .ltssm_state           (ltssm_state_w),
        .dbg_phy               (dbg_phy_w),
        .dbg_clk_cnt           (dbg_clk_cnt_w),
        .dbg_ctrl              (dbg_ctrl_w),
        .dbg_stat              (dbg_stat_w),
        .link_reset            (link_reset_w)
    );

    usb3_device_core #(
        .QUAD_TX             (STREAM),
        .WIDE_BULK           (WIDE_BULK),
        // Single-direction OUT has no competing IN ACK traffic to protect.
        .BULK_T2_HOLD        (STREAM ? 2'd0 : BULK_T2_HOLD),
        .WITH_LPM            (WITH_LPM),
        .MAX_BURST           (MAX_BURST),
        .BULK_IN_IDLE_CYCLES (BULK_IN_IDLE_CYCLES),
        .ENABLE_CDC          (ENABLE_CDC),
        .WITH_SSP            (GEN2_CAPABLE),
        .WITH_FAST_TX_LC     (GEN2_CAPABLE)
    ) u_device_core (
        .clk               (clk125_w),
        .rst               (core_rst_w),
        .link_reset        (link_reset_w),
        .u0                (u0_w),
        .gen2_active       (gen2_active_w),
        .phy_rx_valid      (phy_rx_valid_w),
        .phy_rx_data       (phy_rx_data_w),
        .phy_rx_hi_valid   (phy_rx_hi_valid_w),
        .phy_rx_hi_data    (phy_rx_hi_data_w),
        .phy_rx_ctrl       (phy_rx_ctrl_w),
        .phy_lc_valid      (phy_lc_valid_w),
        .phy_lc_ready      (phy_lc_ready_w),
        .phy_lc_data       (phy_lc_data_w),
        .phy_tx_valid      (phy_tx_valid_w),
        .phy_tx_ready      (phy_tx_ready_w),
        .phy_tx_data       (phy_tx_data_w),
        .phy_tx_hi_valid   (phy_tx_hi_valid_w),
        .phy_tx_hi_data    (phy_tx_hi_data_w),
        .phy_tx_quad_valid (phy_tx_quad_valid_w),
        .phy_tx_quad_data  (phy_tx_quad_data_w),
        .phy_tx_ctrl       (phy_tx_ctrl_w),
        .phy_tx_first      (phy_tx_first_w),
        .phy_tx_last       (phy_tx_last_w),
        .phy_tx_lc_valid   (phy_tx_lc_valid_w),
        .phy_tx_lc_ready   (phy_tx_lc_ready_w),
        .phy_tx_lc_data    (phy_tx_lc_data_w),
        .bulk_out_valid    (bulk_out_valid_w),
        .bulk_out_ready    (bulk_out_ready_w),
        .bulk_out_data     (bulk_out_data_w),
        .bulk_out_keep     (bulk_out_keep_w),
        .bulk_out_last     (bulk_out_last_w),
        .bulk_in_valid     (bulk_in_valid_w),
        .bulk_in_ready     (bulk_in_ready_w),
        .bulk_in_data      (bulk_in_data_w),
        .bulk_in_keep      (bulk_in_keep_w),
        .bulk_in_last      (bulk_in_last_w),
        .bulk_in_flush     (1'b0),
        .ep0_req_setup     (ep0_req_setup_w),
        .ep0_req_valid     (ep0_req_valid_w),
        .ep0_req_type      (ep0_req_type_w),
        .ep0_req_request   (ep0_req_request_w),
        .ep0_req_value     (ep0_req_value_w),
        .ep0_req_index     (ep0_req_index_w),
        .ep0_req_length    (ep0_req_length_w),
        .ep0_req_stall     (ep0_req_stall_w),
        .ep0_req_in_valid  (ep0_req_in_valid_w),
        .ep0_req_in_ready  (ep0_req_in_ready_w),
        .ep0_req_in_data   (ep0_req_in_data_w),
        .ep0_req_in_be     (ep0_req_in_be_w),
        .ep0_req_in_last   (ep0_req_in_last_w),
        .ep0_req_out_valid (ep0_req_out_valid_w),
        .ep0_req_out_data  (ep0_req_out_data_w),
        .ep0_req_out_be    (ep0_req_out_be_w),
        .ep0_req_out_last  (ep0_req_out_last_w),
        .ep0_req_done      (ep0_req_done_w),
        .link_activity     (link_activity_w),
        .recovery_req      (recovery_req_w),
        .usb_configured    (usb_configured_w),
        .lgo_u1            (lgo_u1_w),
        .lgo_u2            (lgo_u2_w),
        .lgo_u3            (lgo_u3_w),
        .lpma              (lpma_w),
        .tx_pending        (tx_pending_w),
        .u2_timeout        (u2_timeout_w),
        .remote_wakeup_req (remote_wakeup_w),
        .u1_enable         (u1_enable_w),
        .u2_enable         (u2_enable_w)
    );

    usb3_ep0_handler #(
        .STREAM_BENCH (STREAM),
        .ENABLE_CDC (ENABLE_CDC)
    ) u_ep0_handler (
        .stream_status (stream_status_w),
        .clk           (clk125_w),
        .rst           (core_rst_w),
        .req_setup     (ep0_req_setup_w),
        .req_valid     (ep0_req_valid_w),
        .req_type      (ep0_req_type_w),
        .req_request   (ep0_req_request_w),
        .req_value     (ep0_req_value_w),
        .req_index     (ep0_req_index_w),
        .req_length    (ep0_req_length_w),
        .req_stall     (ep0_req_stall_w),
        .req_done      (ep0_req_done_w),
        .req_in_ready  (ep0_req_in_ready_w),
        .req_in_valid  (ep0_req_in_valid_w),
        .req_in_data   (ep0_req_in_data_w),
        .req_in_be     (ep0_req_in_be_w),
        .req_in_last   (ep0_req_in_last_w),
        .req_out_valid (ep0_req_out_valid_w),
        .req_out_data  (ep0_req_out_data_w),
        .req_out_be    (ep0_req_out_be_w),
        .req_out_last  (ep0_req_out_last_w),
        .cdc_dtr       (cdc_dtr_w),
        .cdc_rts       (cdc_rts_w)
    );

    assign user_led0 = u0_w;
    assign user_led1 = usb_configured_w;
    assign user_led2 = gen2_active_w;

    assign dbg_top_w[0]     = pll_locked_w;
    assign dbg_top_w[1]     = core_rst_w;
    assign dbg_top_w[2]     = link_reset_w;
    assign dbg_top_w[3]     = phy_ready_w;
    assign dbg_top_w[4]     = u0_w;
    assign dbg_top_w[5]     = usb_configured_w;
    assign dbg_top_w[6]     = link_activity_w;
    assign dbg_top_w[7]     = recovery_req_w;
    assign dbg_top_w[8]     = gen2_active_w;
    assign dbg_top_w[9]     = phy_lc_valid_w;
    assign dbg_top_w[10]    = lgo_u3_w;
    assign dbg_top_w[11]    = lpma_w;
    assign dbg_top_w[12]    = tx_pending_w;
    assign dbg_top_w[13]    = remote_wakeup_w;
    assign dbg_top_w[14]    = warm_reset_w;
    assign dbg_top_w[15]    = u1_enable_w;
    assign dbg_top_w[16]    = u2_enable_w;
    assign dbg_top_w[17]    = phy_tx_valid_w;
    assign dbg_top_w[18]    = phy_tx_ready_w;
    assign dbg_top_w[19]    = phy_rx_valid_w;
    assign dbg_top_w[20]    = phy_tx_first_w;
    assign dbg_top_w[21]    = phy_tx_last_w;
    assign dbg_top_w[25:22] = phy_rx_ctrl_w;
    assign dbg_top_w[29:26] = phy_tx_ctrl_w;
    // Mux RX vs TX 32-bit word into ILA (prefer RX when valid, else TX).
    assign dbg_top_w[61:30] = phy_rx_valid_w ? phy_rx_data_w :
                              phy_lc_valid_w ? phy_lc_data_w : phy_tx_data_w;
    // In Gen 2 expose double-word transfers without changing the probe width.
    assign dbg_top_w[63:62] = (WIDE_BULK && gen2_active_w) ?
        {phy_tx_hi_valid_w && phy_tx_ready_w, phy_rx_hi_valid_w} : rx_error_count_w[1:0];

    usb3_ila_sys u_ila_sys_debug (
        .clk         (clk125_w),
        .ltssm_state (ltssm_state_w),
        .dbg_phy     (dbg_phy_w),
        .dbg_top     (dbg_top_w),
        .dbg_stat    (dbg_stat_w),
        .dbg_ctrl    (dbg_ctrl_w)
    );

endmodule

`default_nettype wire

// ===== rtl/phy/xc7k/usb_10g_device_xc7k.sv =====
//==============================================================================
// Module Name  : usb_10g_device_xc7k
// Description  : Board top-level wrapper for ALINX AX7325 (XC7K325T-2FFG900I)
//                implementing USB 3.2 Gen 2x1 (10 Gbps, with Gen 1x1 5 Gbps
//                fallback) over SFP1 (GTX Quad 117 Ch0: TX K2/K1, RX K6/K5).
//                - Uses GTXE2_COMMON QPLL @ 10.0 GHz + dynamic DRP SSC-adapted
//                  RXCDR_CFG (RXCDR_CFG_GEN1 / RXCDR_CFG_GEN2).
//                - Default USE_FABRIC_REFCLK=0 + USE_NORTH_REFCLK=1 uses the
//                  onboard dedicated 125 MHz low-jitter differential oscillator
//                  on Bank 118 MGTREFCLK0 (C8/C7 -> IBUFDS_GTE2 ->
//                  GTNORTHREFCLK0 into Quad 117 QPLL).
//                - LED1 (A22): U0 link up
//                - LED2 (C19): USB Configured
//                - LED3 (B19): Gen 2 (10 Gbps) active
// Clock Domain : clk200_p/n (200 MHz) -> clk125 (125 MHz), clk_oob (15.625 MHz),
//                80-bit GTX tx_clk/rx_clk (62.5 MHz @ 5G, 125 MHz @ 10G).
// Reset Type   : internal active-high core reset from PLL lock.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb_10g_device_xc7k #(
    parameter bit          DIRECTED_LOOPBACK   = 1'b0,
    parameter bit          LOOPBACK_CAPABLE    = 1'b1,
    parameter bit          WITH_LPM            = 1'b0,
    parameter int          MAX_BURST           = 16,
    parameter int          BULK_IN_IDLE_CYCLES = 1024,
    parameter bit          ENABLE_CDC          = 1'b0,
    parameter bit          GEN2_CAPABLE        = 1'b1,
    parameter bit          RX_POLARITY_INVERT  = 1'b0,
    parameter bit          USE_FABRIC_REFCLK   = 1'b0,
    parameter bit          USE_NORTH_REFCLK    = 1'b1,
    parameter logic [71:0] RXCDR_CFG_GEN1      = 72'h0388008BFF40200008,
    parameter logic [71:0] RXCDR_CFG_GEN2      = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2     = 1'b1,
    parameter bit          WIDE_BULK           = 1'b1,
    parameter bit          EARLY_BULK_IN       = 1'b1,
    parameter logic [1:0]  BULK_T2_HOLD        = 2'd3,
    parameter bit          STREAM_BENCH        = 1'b0
) (
    input  wire clk200_p,
    input  wire clk200_n,
    input  wire ref125_p,
    input  wire ref125_n,
    output wire sfp_tx_p,
    output wire sfp_tx_n,
    input  wire sfp_rx_p,
    input  wire sfp_rx_n,
    output wire sfp_tx_disable,
    output wire user_led0,
    output wire user_led1,
    output wire user_led2
);
    assign sfp_tx_disable = 1'b0;

    usb_10g_device #(
        .STREAM_BENCH        (STREAM_BENCH),
        .WIDE_BULK           (WIDE_BULK),
        .EARLY_BULK_IN       (EARLY_BULK_IN),
        .BULK_T2_HOLD        (BULK_T2_HOLD),
        .DIRECTED_LOOPBACK   (DIRECTED_LOOPBACK),
        .LOOPBACK_CAPABLE    (LOOPBACK_CAPABLE),
        .WITH_LPM            (WITH_LPM),
        .MAX_BURST           (MAX_BURST),
        .BULK_IN_IDLE_CYCLES (BULK_IN_IDLE_CYCLES),
        .ENABLE_CDC          (ENABLE_CDC),
        .GEN2_CAPABLE        (GEN2_CAPABLE),
        .RX_POLARITY_INVERT  (RX_POLARITY_INVERT),
        .USE_FABRIC_REFCLK   (USE_FABRIC_REFCLK),
        .USE_NORTH_REFCLK    (USE_NORTH_REFCLK),
        .RXCDR_CFG_GEN1      (RXCDR_CFG_GEN1),
        .RXCDR_CFG_GEN2      (RXCDR_CFG_GEN2),
        .ENABLE_DFE_GEN2     (ENABLE_DFE_GEN2)
    ) u_usb_10g_device (
        .clk200_p  (clk200_p),
        .clk200_n  (clk200_n),
        .ref125_p  (ref125_p),
        .ref125_n  (ref125_n),
        .sfp_tx_p  (sfp_tx_p),
        .sfp_tx_n  (sfp_tx_n),
        .sfp_rx_p  (sfp_rx_p),
        .sfp_rx_n  (sfp_rx_n),
        .user_led0 (user_led0),
        .user_led1 (user_led1),
        .user_led2 (user_led2)
    );

endmodule

`default_nettype wire
