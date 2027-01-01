`timescale 1ns/1ps
`default_nettype none
module tb_usb3_gen1_80;
    import usb3_pkg::*;
    import usb3_8b10b_pkg::*;
    bit sys_clk, tx_clk, rx_clk;
    always #4 sys_clk = ~sys_clk;
    integer tx_half_ps = 8000;
    integer rx_half_ps = 7995;
    initial begin #1; forever #(tx_half_ps * 1ps) tx_clk = ~tx_clk; end
    initial begin #2; forever #(rx_half_ps * 1ps) rx_clk = ~rx_clk; end
    bit rst = 1, use_rx_source, enable_skp;
    wire tx_rst, rx_rst;
    wire rx_user_clk = use_rx_source ? rx_clk : tx_clk;
    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) u_tx_reset (.clk(tx_clk), .pll_locked(!rst), .rst(tx_rst));
    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) u_rx_reset (.clk(rx_user_clk), .pll_locked(!rst), .rst(rx_rst));
    bit valid, first, last;
    bit [31:0] data;
    bit [3:0] ctrl;
    wire ready, m_valid, dec_valid, dec_error, full;
    wire [79:0] tx_code;
    wire [35:0] m_word;
    logic [79:0] rx_source;
    localparam int NSETS=65536;
    bit launch;
    integer mode;
    wire tr_valid,tr_first,tr_last,tr_done,tr_active;
    wire [31:0] tr_data;
    wire [3:0] tr_ctrl;
    usb3_gen1_training80 #(.TSEQ_SETS(NSETS)) u_training (
        .clk(sys_clk), .rst(rst), .abort(1'b0), .start_tseq(launch),
        .start_ts1(tr_done && mode==0), .start_ts2(tr_done && mode==1),
        .ts2_reset(1'b0), .ts2_loopback(1'b0), .ts2_scrambling(1'b1),
        .tx_ready(ready), .valid(tr_valid), .first(tr_first), .last(tr_last),
        .active(tr_active), .done(tr_done), .data(tr_data), .ctrl(tr_ctrl)
    );
    always @(posedge sys_clk) begin
        if (rst) mode<=0;
        else if (tr_done) mode<=mode+1;
    end
    wire tseq = tr_active && mode==0;
    usb3_gen1_tx80 dut_tx (
        .sys_clk(sys_clk), .sys_rst(rst), .tx_clk(tx_clk), .tx_rst(tx_rst),
        .enable_skp(!tseq && enable_skp), .tseq(tseq), .s_valid(tr_active ? tr_valid : valid),
        .s_ready(ready), .s_data(tr_active ? tr_data : data), .s_ctrl(tr_active ? tr_ctrl : ctrl),
        .s_first(tr_active ? tr_first : first), .s_last(tr_active ? tr_last : last), .tx_code(tx_code)
    );
    usb3_gen1_rx80 dut_rx (
        .sys_clk(sys_clk), .sys_rst(rst), .rx_clk(rx_user_clk), .rx_rst(rx_rst),
        .rx_code(use_rx_source ? rx_source : tx_code), .dec_valid(dec_valid),
        .dec_error(dec_error), .packed_valid(), .packed_low(), .fifo_full(full),
        .fifo_empty(), .m_valid(m_valid), .m_word(m_word)
    );
    wire ts1, ts2;
    usb3_ts_detect u_detect (.clk(sys_clk), .rst(rst), .valid(m_valid),
        .data(m_word[31:0]), .ctrl(m_word[35:32]), .rx_ts1(ts1),
        .rx_ts1_inv(), .rx_ts2(ts2), .rx_ts2_link_cfg());
    integer num_ts1 = 0, num_ts2 = 0, err_count = 0, skps = 0;
    integer sent, checked, tseq_seen, prefix;
    bit started;
    logic [35:0] expected [0:2047];
    localparam [35:0] MARK = {4'hf, FRAMING_SHP};
    always @(posedge sys_clk) begin
        if (rst) begin
            started = 0;
            checked = 0;
            sent = 0;
            tseq_seen = 0;
        end else begin
            if (!use_rx_source && (valid || tr_valid) && ready) begin
                if (tseq) begin
                    if (tr_data !== (tseq_seen%4==0 ? TSEQ_W0 : tseq_seen%4==1 ? TSEQ_W1 :
                                    tseq_seen%4==2 ? TSEQ_W2 : TSEQ_W3)) $fatal(1,"bad TSEQ");
                    tseq_seen++;
                end
                expected[sent%2048] = tr_active ? {tr_ctrl,tr_data} : {ctrl,data};
                sent++;
                if (tseq && tseq_seen%4==0) repeat (4) begin
                    expected[sent%2048] = {4'd0,TSEQ_W4};
                    sent++;
                end
            end
            if (ts1) num_ts1++;
            if (ts2) num_ts2++;
            if (m_valid && (started || m_word===MARK)) begin
                started = 1;
                if (checked < sent) begin
                    if (!use_rx_source && checked==prefix+8*NSETS && m_word!=={4'hf,TS1_W0})
                        $fatal(1,"gap before TS1");
                    if (m_word !== expected[checked%2048])
                        $fatal(1,"RX word %0d got %h expected %h", checked, m_word, expected[checked%2048]);
                    checked++;
                end
            end
        end
    end
    always @(posedge rx_user_clk) if (!rx_rst) begin
        if (full) $fatal(1,"RX overflow");
        if (dec_valid && dec_error) begin
            err_count++;
            if (!use_rx_source) $fatal(1,"TX running disparity or invalid 10b code");
        end
    end
    always @(posedge tx_clk) if (!tx_rst && !use_rx_source)
        for (int i=0;i<8;i++)
            if (tx_code[i*10+:10]==10'h27c || tx_code[i*10+:10]==10'h183) skps++;
    task automatic send(input logic [31:0] d, input logic [3:0] k,
                        input bit f, input bit l);
        {ctrl,data}={k,d}; first=f; last=l; valid=1;
        do @(posedge sys_clk); while (!ready);
        @(negedge sys_clk);
    endtask
    task automatic reset_paths(input bit source);
        rst=1; valid=0; enable_skp=0;
        repeat(5) @(negedge sys_clk);
        use_rx_source=source;
        repeat(10) @(negedge sys_clk);
        rst=0;
        repeat(10) @(negedge sys_clk);
    endtask
    task automatic verify(input integer target);
        repeat (96) @(negedge sys_clk);
        if (checked < target) $fatal(1,"checked only %0d of %0d",checked,target);
        $display("checked=%0d TS1=%0d TS2=%0d SKP=%0d errors=%0d",checked,num_ts1,num_ts2,skps,err_count);
    endtask
    task automatic train_and_data(input integer words);
        reset_paths(0);
        prefix=tx_half_ps==8000 ? 2 : 1;
        if (prefix==1) launch=1;
        send(MARK[31:0],4'hf,0,0);
        if (prefix==2) begin
            launch=1;
            send(0,0,0,0);
        end
        launch=0;
        valid=0;
        enable_skp=1;
        while (mode!=3) @(negedge sys_clk);
        if (tseq_seen!=4*NSETS) $fatal(1,"wrong TSEQ count");
        $display("TX half-period %0d ps: %0d TSEQ sets",tx_half_ps,tseq_seen/4);
        for (int w=0; w<words; w++) begin
            case (w%263)
                0: send(FRAMING_SDP,15,1,0);
                261: send(FRAMING_END,15,0,1);
                default: send($urandom,0,0,0);
            endcase
        end
        // The real PHY always supplies valid logical idles after the payload.
        repeat (512) send(32'h4a4a4a4a,0,0,0);
        valid=0;
        verify(sent-512);
        if (num_ts1==0 || num_ts2==0 || skps<4*(words/176-2)) $fatal(1,"missing TS/SKP");
    endtask
    task automatic arbitrary_skp;
        logic [10:0] enc;
        logic [7:0] d;
        logic k,rd;
        logic [35:0] exp_word;
        integer n;
        rx_source={8{10'h2aa}};
        reset_paths(1);
        rd=0; n=0;
        for (int b=0;b<12000;b++) begin
            @(negedge rx_clk);
            if (b==6000) rx_half_ps=8040;
            for (int i=0;i<8;i++) begin
                k=0; d=$urandom;
                if (b==0 && i<4) begin k=1; d=MARK[8*i+:8]; end
                else if (b>0 && b%27==1) begin k=1; d=SYM_SKP; end
                else if (b>1 && (b+i)%17==0) begin k=1; d=SYM_SKP; end
                enc=enc_lut(d,k,rd);
                if (b==77 && i==4) begin enc={rd,10'b0}; k=1; d=SYM_SUB; end
                if (b==197 && i==7) begin enc=enc_lut(SYM_COM,1,!rd); k=1; d=SYM_SUB; end
                rd=enc[10];
                rx_source[10*i+:10]=enc[9:0];
                if (!(k && d==SYM_SKP)) begin
                    exp_word[n*8+:8]=d; exp_word[32+n]=k;
                    if (n==3) begin expected[sent%2048]=exp_word; sent++; end
                    n=(n+1)%4;
                end
            end
        end
        @(negedge rx_clk);
        rx_source={8{10'h2aa}};
        verify(sent);
        if (err_count!=2) $fatal(1,"bad error count %0d",err_count);
    endtask
    initial begin
        train_and_data(12000);
        tx_half_ps=8040;
        train_and_data(12000);
        tx_half_ps=7995;
        train_and_data(12000);
        arbitrary_skp();
        $display("PASS: Gen1 80-bit bridge");
        $finish;
    end
    initial #20000000 $fatal(1,"timeout");
endmodule
`default_nettype wire
