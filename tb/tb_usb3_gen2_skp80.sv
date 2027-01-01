// Independent bitstream generator. Tests SKP lengths unlike the 20-symbol TX.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_gen2_skp80;
    import usb3_pkg::*;
    logic clk=0, rst=1, valid=0;
    always #4 clk=!clk;
    logic [79:0] raw;
    wire [127:0] payload;
    wire [3:0] hdr;
    wire [5:0] nskp;
    wire [22:0] lfsr;
    wire block, skp, bad, sync, onebit;
    usb3_gen2_block_aligner #(.DW(80)) dut (
        .clk(clk),.rst(rst),.s_valid(valid),.s_data(raw),.m_valid(block),
        .m_header(hdr),.m_data(payload),.m_sync(sync),.m_header_err(onebit),
        .aligned(),.locked(),.polarity(),.align_err(bad),.skp_valid(skp),
        .skp_count(nskp),.skp_lfsr(lfsr));
    logic [79:0] bits;
    integer used, offset, checks=0, words, ordered;
    task automatic emit(input logic [319:0] value, input int length);
        if ($test$plusargs("trace")) $display("emit n=%0d bits=%h used=%d",length,value[39:0],used);
        for (int b=0;b<length;b++) begin
            bits[used]=value[b];
            used++;
            if (used==80) begin
                raw=bits[79:0]; valid=1;
                @(negedge clk);
                used=0;
            end
        end
    endtask
    always @(posedge clk) if (!rst) begin
        if ($test$plusargs("trace")) $display("%t raw=%h p=%0d locked=%b valid=%b sync=%b norm=%b skp0=%b win4=%h",$time,raw,dut.ptr_pos_q,dut.locked_q,dut.ptr_valid_q,dut.sync_hit_w,dut.p_norm_q[dut.p_rd_w],dut.p_bskp0_q[dut.p_rd_w],dut.win_q[dut.p_rd_w+:40]);
        if (bad) $fatal(1,"lost alignment offset=%d words=%d skps=%d",offset,words,ordered);
        if (skp) begin
            if (nskp !== 4*(ordered%10) || lfsr !== 23'h125634)
                $fatal(1,"SKP %d: len=%d state=%h",ordered,nskp,lfsr);
            ordered++; checks++;
        end
        if (block && !sync) begin
            if (hdr!==GEN2_HDR_DATA || payload!==128'(words) || onebit!==words[0])
                $fatal(1,"payload/header mismatch offset=%d words=%d payload=%h",offset,words,payload);
            words++;
        end
    end
    initial begin
        for(offset=0;offset<80;offset++) begin
            @(negedge clk); rst=1; valid=0; words=0; ordered=0; bits=0; used=offset;
            repeat(4) @(negedge clk); rst=0;
            emit({GEN2_SYNC_PAYLOAD,GEN2_HDR_CTRL},132);
            for(int i=0;i<20;i++) begin
                emit({316'd0,GEN2_HDR_CTRL},4);
                for(int j=0;j<(i%10)*4;j++) emit({312'd0,GEN2_SYM_SKP},8);
                emit({8'h34,8'h56,8'h92,GEN2_SYM_SKPEND},32);
                for (int z=0;z<3;z++) emit({128'(3*i+z), GEN2_HDR_DATA ^ {3'd0,1'((3*i+z)%2)}},132);
            end
            for(int i=60;i<70;i++) emit({128'(i), GEN2_HDR_DATA ^ {3'd0,i[0]}},132);
            valid=0; repeat(5) @(negedge clk);
            if(ordered!=20 || words<60) $fatal(1,"not all SKPs/payload received");
        end
        $display("GEN2_SKP80 PASS: %0d variable-length ordered sets", checks);
        $finish;
    end
endmodule
`default_nettype wire
