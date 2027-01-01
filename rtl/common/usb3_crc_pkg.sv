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
