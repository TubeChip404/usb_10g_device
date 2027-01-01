// AX7325 RX ILA, 2026-12-30. Each sample is an affected SKP OS followed
// by two scrambled Logical Idle blocks. Values are polarity-normalized.
`timescale 1ns/1ps
`default_nettype none
module tb_usb3_skp_first_error;
    import usb3_pkg::*;
    bit clk=0,rst=1,valid=0;
    always #4 clk=!clk;
    logic [79:0] raw,acc;
    logic [131:0] next0[0:3],next1[0:3];
    logic [31:0] trailer[0:3];
    wire [127:0] payload;
    wire [3:0] header;
    wire [5:0] count;
    wire [22:0] state_out;
    wire v,skp,err,sync,aligned,locked;
    usb3_gen2_block_aligner #(.DW(80)) dut (
        .clk(clk),.rst(rst),.s_valid(valid),.s_data(raw),.m_valid(v),.m_header(header),
        .m_data(payload),.m_sync(sync),.m_header_err(),.aligned(aligned),.locked(locked),
        .polarity(),.align_err(err),.skp_valid(skp),.skp_count(count),.skp_lfsr(state_out));
    int used,inv,off,sample,blocks,skps,errors,cases=0;
    logic [195:0] os;
    bit negative;
    task automatic emit(input logic [195:0] x,input int n);
        for(int j=0;j<n;j++) begin
            acc[used]=x[j];used++;
            if(used==80) begin
                raw=acc^{80{inv[0]}};valid=1;
                @(negedge clk);used=0;
            end
        end
    endtask
    always @(posedge clk) if(!rst) begin
        if(err) errors++;
        if(skp) begin
            skps++;
            if(negative || count!==20 || state_out!=={trailer[sample][14:8],trailer[sample][23:16],trailer[sample][31:24]})
                $fatal(1,"unexpected SKP count or LFSR");
        end
        if(v && !sync && header==GEN2_HDR_DATA) begin
            if(!negative && blocks<2 && {payload,header} !== (blocks==0 ? next0[sample] : next1[sample]))
                $fatal(1,"wrong data following SKP, sample %d offset %d",sample,off);
            blocks++;
        end
    end
    task automatic run_case(input int mode);
        @(negedge clk);rst=1;valid=0;acc=0;used=off;blocks=0;errors=0;skps=0;negative=mode>=9;
        repeat(5) @(negedge clk);rst=0;
        repeat(8) emit({GEN2_SYNC_PAYLOAD,GEN2_HDR_CTRL},132);
        emit({GEN2_SDS_PAYLOAD,GEN2_HDR_CTRL},132);
        os={trailer[sample],{20{GEN2_SYM_SKP}},GEN2_HDR_CTRL};
        if(mode==0) os[11:4]=(sample==0)?8'hec:8'hc4;
        else if(mode<=8) os[mode+3]=~os[mode+3];
        else if(mode==9) os[11:4]=8'hc5; // two-bit error, not a repair candidate
        else if(mode==10) begin os[11:4]=8'hc4;os[68]=~os[68];end // no 11-byte corroboration
        else if(mode==11) begin os[11:4]=8'hec;os[3:0]=4'b1111;end // invalid header
        else if(mode==12) begin os[11:4]=8'hc4;os[3:0]=GEN2_HDR_DATA;end
        else if(mode==13) begin os[11:4]=8'hec;os[171:164]=8'h32;end // bad SKPEND
        if(mode==12) emit(os,132);else emit(os,196);
        emit(next0[sample],132);emit(next1[sample],132);
        repeat(12) emit({128'h1234,GEN2_HDR_DATA},132);
        valid=0;repeat(6) @(negedge clk);
        if(!negative && (errors!=0 || skps!=1 || blocks<2 || !aligned || !locked))
            $fatal(1,"SKP sample=%0d offset=%0d inv=%0d mode=%0d errors=%0d skps=%0d",sample,off,inv,mode,errors,skps);
        if(mode==12 && (errors!=0 || blocks<3 || !locked)) $fatal(1,"data misclassified");
        if((mode==11 || mode==13) && !errors) $fatal(1,"ignored malformed header/end");
        cases++;
    endtask
    initial begin
        trailer[0]=32'h9e0b5a33;next0[0]=132'h9f4ce6826bc7376208a8581a638eacd33;next1[0]=132'hb644abed98fd02d3d1843bc746d25dd73;
        trailer[1]=32'he13b6333;next0[1]=132'hc8dbf1593e06a78bc2eedc34b29685c53;next1[1]=132'h9d10886b82403f20d5d098c3e1d6d4133;
        trailer[2]=32'h31f3ab33;next0[2]=132'h6d918b59a0f720d94f14ce95525061383;next1[2]=132'h88642fe6d8825c3d8351c32600f831653;
        trailer[3]=32'h21559533;next0[3]=132'h2f7551913ea4774b96f81b1e3034141e3;next1[3]=132'h0f72ed8d55cb0db8fa1a640277b553be3;
        for(inv=0;inv<2;inv++) for(off=0;off<80;off++) begin
            for(sample=0;sample<4;sample++)run_case(0);
            sample=off%4;
            for(int mode=1;mode<=13;mode++)run_case(mode);
        end
        $display("SKP_FIRST PASS: %0d cases, four ILA samples, 80 offsets x 2 polarities, single-bit and negative tests",cases);$finish;
    end
endmodule
`default_nettype wire
