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
