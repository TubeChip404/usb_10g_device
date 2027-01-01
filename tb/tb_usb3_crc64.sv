`timescale 1ns/1ps
`default_nettype none
module tb_usb3_crc64;
    import usb3_crc_pkg::*;
    task automatic check(input logic [95:0] v);
        logic [31:0] ref_crc, wide_crc;
        ref_crc = crc32_4byte(crc32_4byte(v[31:0],v[63:32]),v[95:64]);
        wide_crc = crc32_8byte(v[31:0],v[95:32]);
        if(wide_crc !== ref_crc) $fatal(1,"CRC32 %h: %h expected %h",v,wide_crc,ref_crc);
    endtask
    task automatic check128(input logic [159:0] v);
        logic [31:0] ref_crc;
        ref_crc = v[31:0];
        for (int i=1; i<=4; i++) ref_crc = crc32_4byte(ref_crc,v[32*i+:32]);
        if(crc32_16byte(v[31:0],v[159:32]) !== ref_crc) $fatal(1,"CRC128 mismatch: %h",v);
    endtask
    initial begin
        logic [31:0] crc;
        check(96'b0);
        for(int i=0;i<96;i++) check(96'd1 << i);
        for(int i=0;i<4096;i++) check({$urandom(),$urandom(),$urandom()});
        check128(0);
        for(int i=0;i<160;i++) check128(160'd1 << i);
        for(int i=0;i<4096;i++) check128({$urandom(),$urandom(),$urandom(),$urandom(),$urandom()});
        $display("CRC128 PASS: 160 basis vectors, 4096 random cases");
        // Standard CRC-32 test message "123456789". The low byte goes first.
        crc=crc32_8byte(32'hffffffff,64'h3837363534333231);
        crc=crc32_1byte(crc,32'h39);
        if(crc32_value(crc) !== 32'hcbf43926) $fatal(1,"CRC32 check value mismatch");
        $display("CRC64 PASS: 96 basis vectors, 4096 random cases, check value CBF43926");
        $finish;
    end
endmodule
`default_nettype wire
