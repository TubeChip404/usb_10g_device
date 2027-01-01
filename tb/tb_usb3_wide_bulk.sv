// Gen2 link/core test, based on tb_usb3_gen2_enum. No transceiver models.
// RX and TX refer to the device. Count accepted beats, not 32-bit words.
`timescale 1ns / 1ps
module tb_usb3_wide_bulk #(
    parameter bit STREAM = 0,
    parameter bit CHECK_RETRY = 0,
    parameter bit QUAD = STREAM,
    parameter int ACK_DELAY = 90,
    parameter int WINDOW_GAP = 12,
    parameter int STREAM_PACKETS = 1024,
    parameter int CREDIT_DELAY = 90,
    parameter logic [1:0] HOLD = 0,
    parameter bit EARLY = 1,
    parameter int MIN_RATE = 800
);
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    logic clk = 0, rst = 1, u0 = 0;
    always #4 clk = ~clk;
    logic rx_valid = 0, rx_hi_valid = 0, lc_valid = 0;
    logic [31:0] rx_data = 0, rx_hi_data = 0, lc_data = 0;
    logic [3:0] rx_ctrl = 0;
    wire lc_ready, tx_valid, tx_hi_valid, tx_first, tx_last;
    wire [31:0] tx_data, tx_hi_data;
    wire tx_quad_valid;
    wire [63:0] tx_quad_data;
    wire [3:0] tx_ctrl;
    wire configured, recovery;
    wire bo_valid, bo_ready, bo_last, bi_valid, bi_ready, bi_last, fifo_ready;
    wire [63:0] bo_data, bi_data;
    wire [7:0] bo_keep, bi_keep;

    // Leave both overlapping 1024-byte transfers unstalled. Gate both halves
    // of the FIFO input handshake together when applying OUT backpressure.
    int cycle = 0;
    logic stress = 0;
    always @(posedge clk) cycle <= cycle + 1;
    wire pack_ready, fast_valid, fast_ready;
    wire [31:0] fast_data;
    wire [127:0] stream_status;
    bit stall_quad = 0;
    wire tx_ready = STREAM ? pack_ready : (!(stress || stall_quad) || (cycle % 11 > 1));
    wire bo_enable = !stress || (cycle % 7 > 1);
    assign bo_ready = fifo_ready && bo_enable;

    if (STREAM) begin : g_bench
        usb3_bulk_stream app (
            .clk(clk), .rst(rst), .configured(configured), .gen2_active(1'b1),
            .out_valid(bo_valid), .out_ready(fifo_ready), .out_data(bo_data),
            .out_keep(bo_keep), .out_last(bo_last), .in_valid(bi_valid),
            .in_ready(bi_ready), .in_data(bi_data), .in_keep(bi_keep),
            .in_last(bi_last), .status(stream_status));
    end else begin : g_echo
    usb3_bulk_loopback #(.DATA_WIDTH(64), .KEEP_WIDTH(8), .FIFO_DEPTH(256)) u_loop (
        .clk(clk), .rst(rst),
        .s_axis_tvalid(bo_valid && bo_enable), .s_axis_tready(fifo_ready),
        .s_axis_tdata(bo_data), .s_axis_tkeep(bo_keep), .s_axis_tlast(bo_last),
        .m_axis_tvalid(bi_valid), .m_axis_tready(bi_ready),
        .m_axis_tdata(bi_data), .m_axis_tkeep(bi_keep), .m_axis_tlast(bi_last)
    );
    end

    wire setup, req_valid, stall, req_done, ep_ready, ep_valid, ep_last;
    wire [7:0] req_type, request;
    wire [15:0] req_length, req_index, req_value;
    wire [31:0] ep_data;
    wire [3:0] ep_be;
    logic [127:0] snapshot;
    always @(posedge clk) if (setup) snapshot <= stream_status;
    usb3_ep0_handler #(.STREAM_BENCH(STREAM)) handler (
        .clk(clk), .rst(rst), .req_setup(setup), .req_valid(req_valid), .req_type(req_type),
        .req_request(request), .req_value(req_value), .req_index(req_index), .req_length(req_length),
        .req_stall(stall), .req_done(req_done), .req_in_ready(ep_ready), .req_in_valid(ep_valid),
        .req_in_data(ep_data), .req_in_be(ep_be), .req_in_last(ep_last), .stream_status(stream_status),
        .req_out_valid(1'b0), .req_out_data(0), .req_out_be(4'd0), .req_out_last(1'b0),
        .cdc_dtr(), .cdc_rts());

    usb3_device_core #(
        .QUAD_TX(QUAD),
        .WITH_LPM(1'b0), .WITH_SSP(1'b1), .WIDE_BULK(1'b1),
        .MAX_BURST(16), .BULK_IN_IDLE_CYCLES(STREAM ? 1024 : 32),
        .ENABLE_CDC(!STREAM), .WITH_FAST_TX_LC(STREAM), .BULK_T2_HOLD(HOLD), .CDC_ZLP_IDLE_CYCLES(12500)
    ) u_dut (
        .clk(clk), .rst(rst), .link_reset(1'b0), .u0(u0), .gen2_active(1'b1),
        .phy_rx_valid(rx_valid), .phy_rx_data(rx_data), .phy_rx_ctrl(rx_ctrl),
        .phy_rx_hi_valid(rx_hi_valid), .phy_rx_hi_data(rx_hi_data),
        .phy_lc_valid(lc_valid), .phy_lc_ready(lc_ready), .phy_lc_data(lc_data),
        .phy_tx_valid(tx_valid), .phy_tx_ready(tx_ready), .phy_tx_data(tx_data),
        .phy_tx_ctrl(tx_ctrl), .phy_tx_first(tx_first), .phy_tx_last(tx_last),
        .phy_tx_hi_valid(tx_hi_valid), .phy_tx_hi_data(tx_hi_data),
        .phy_tx_quad_valid(tx_quad_valid), .phy_tx_quad_data(tx_quad_data),
        .phy_tx_lc_valid(fast_valid), .phy_tx_lc_data(fast_data), .phy_tx_lc_ready(STREAM && fast_ready),
        .bulk_out_valid(bo_valid), .bulk_out_ready(bo_ready), .bulk_out_last(bo_last),
        .bulk_out_data(bo_data), .bulk_out_keep(bo_keep),
        .bulk_in_valid(bi_valid), .bulk_in_ready(bi_ready), .bulk_in_last(bi_last),
        .bulk_in_data(bi_data), .bulk_in_keep(bi_keep), .bulk_in_flush(1'b0),
        .ep0_req_setup(setup), .ep0_req_valid(req_valid), .ep0_req_type(req_type), .ep0_req_request(request),
        .ep0_req_value(req_value), .ep0_req_index(req_index), .ep0_req_length(req_length), .ep0_req_done(req_done),
        .ep0_req_out_valid(), .ep0_req_out_data(), .ep0_req_out_be(), .ep0_req_out_last(),
        .ep0_req_in_ready(ep_ready),
        .ep0_req_stall(stall), .ep0_req_in_valid(ep_valid), .ep0_req_in_data(ep_data),
        .ep0_req_in_be(ep_be), .ep0_req_in_last(ep_last),
        .link_activity(), .lgo_u1(), .lgo_u2(), .lgo_u3(), .lpma(), .tx_pending(),
        .u2_timeout(), .remote_wakeup_req(), .u1_enable(), .u2_enable(),
        .usb_configured(configured), .recovery_req(recovery)
    );

    localparam int PACKETS = STREAM ? STREAM_PACKETS : 22;
    function automatic int length_of(input int pkt);
        if (STREAM) return 1024;
        case (pkt)
            0, 1: length_of = 1024;
            2:    length_of = 1023;
            3:    length_of = 64;
            4:    length_of = 1020;
            5:    length_of = 1021;
            6:    length_of = 1022;
            default: length_of = pkt - 6; // 1..15: every tail with and without a pair
        endcase
    endfunction

    function automatic int payload_beats(input int len);
        payload_beats = len / 8 + ((len % 8) + 3) / 4;
    endfunction

    function automatic logic [7:0] pattern(input int pkt, input int pos);
        logic [31:0] w;
        if (STREAM) begin
            w = pkt*128 + pos/8;
            if (w % 131072 != 0) w = w % 131072;
            if (pos[2]) w = ~w;
            return w[pos[1:0]*8 +: 8];
        end
        pattern = 8'((pos * 73 + pkt * 113 + 19) ^ (pos >> 3) ^ (pos >> 7));
    endfunction

    // Independent reflected, serial CRC-32 reference; do not reuse the
    // parallel RTL CRC equations under test. Complement once at packet end.
    function automatic logic [31:0] crc_byte(input logic [31:0] crc, input logic [7:0] d);
        logic [31:0] v;
        v = crc ^ {24'b0, d};
        for (int i = 0; i < 8; i++) v = (v >> 1) ^ (v[0] ? 32'hEDB88320 : 32'd0);
        crc_byte = v;
    endfunction

    // Host LC advertisements, LGOOD and independent rotating Type 1/2 credits.
    logic [10:0] lc_queue [$];
    logic [1:0] credit1 = 0, credit2 = 0;
    logic [3:0] host_seq = 0;
    logic [6:0] dev_addr = 0;
    task automatic send_word(input logic [31:0] d, input logic [3:0] c,
                             input logic hi = 0, input logic [31:0] h = 0);
        rx_valid = 1;
        rx_data = d;
        rx_ctrl = c;
        rx_hi_valid = hi;
        rx_hi_data = h;
        @(negedge clk);
        rx_valid = 0;
        rx_hi_valid = 0;
    endtask

    task automatic send_hp(input logic [4:0] kind, input logic [31:0] dw1);
        logic [31:0] dw0;
        logic [15:0] crc;
        logic [10:0] info;
        dw0 = {dev_addr, 20'd0, kind};
        crc = crc16_word(crc16_word(crc16_word(16'hffff, dw0), dw1), 32'd0);
        info = {7'd0, host_seq};
        host_seq = host_seq + 1'b1;
        send_word(FRAMING_SHP, 4'hf);
        send_word(dw0, 0);
        send_word(dw1, 0);
        send_word(0, 0);
        send_word({crc5_11(info), info, crc16_value(crc)}, 0);
    endtask

    task automatic setup_request(input logic [63:0] setup_data);
        logic [31:0] crc;
        crc = '1;
        for (int i = 0; i < 8; i++) crc = crc_byte(crc, setup_data[8*i +: 8]);
        send_hp(TYPE_DP, {16'd8, 1'b1, TT_CONTROL, 4'd0, 1'b0, 1'b1, 1'b0, 5'd0});
        send_word(FRAMING_SDP, 4'hf);
        send_word(setup_data[31:0], 0);
        send_word(setup_data[63:32], 0);
        send_word(~crc, 0);
        send_word(FRAMING_END, 4'hf);
        repeat (60) @(negedge clk);
    endtask

    task automatic status_stage(input logic dir);
        send_hp(TYPE_TP, usb3_tp_dw1(TP_SUB_STATUS, 0, dir, 0, 0, 0));
        repeat (60) @(negedge clk);
    endtask

    int rx_pairs = 0, duplex = 0, bo_stalls = 0, tx_stalls = 0, quad_stalls = 0;
    logic reject_test = 0;
    task automatic send_bulk(input int pkt, input bit corrupt);
        int len, start_cycle, before_pairs, pos, width;
        logic [31:0] crc;
        logic [63:0] beat;
        logic [3:0] ctrl;
        len = length_of(pkt);
        crc = '1;
        for (int i = 0; i < len; i++) crc = crc_byte(crc, pattern(pkt, i));
        crc = ~crc;
        send_hp(TYPE_DP, {len[15:0], 1'b0, TT_BULK, 4'd2, 1'b0, 1'b1, 1'b0, pkt[4:0]});
        send_word(FRAMING_SDP, 4'hf);
        start_cycle = cycle;
        before_pairs = rx_pairs;
        // Serialize {payload, CRC, END} as a byte stream. Only two complete
        // payload words may share a cycle, never a word containing CRC.
        pos = 0;
        while (pos < len + 8) begin
            width = (len - pos >= 8) ? 8 : 4;
            beat = 0;
            ctrl = 0;
            for (int b = 0; b < width; b++) begin
                if (pos+b < len) beat[8*b +: 8] = pattern(pkt, pos+b);
                else if (pos+b < len+4) beat[8*b +: 8] = crc[8*(pos+b-len) +: 8];
                else if (pos+b < len+8) begin
                    beat[8*b +: 8] = FRAMING_END[8*(pos+b-len-4) +: 8];
                    ctrl[b] = 1;
                end
            end
            if (corrupt && pos == 0) beat[47] = ~beat[47]; // wrong high half, original CRC
            send_word(beat[31:0], ctrl, width == 8, beat[63:32]);
            pos += width;
        end
        if (cycle - start_cycle != payload_beats(len) + 2 || rx_pairs - before_pairs != len/8)
            $fatal(1, "RX pkt=%0d incorrect cycle/pair count", pkt);
        if (!STREAM) $display("RX pkt=%0d bytes=%0d payload_cycles=%0d pairs=%0d corrupt=%b",
                 pkt, len, cycle - start_cycle - 2, rx_pairs - before_pairs, corrupt);
    endtask

    // Handshake and packed AXIS checks are independent of the PHY monitors.
    int out_pkt = 0, in_pkt = 0, out_pos = 0, in_pos = 0;
    task automatic check_axis(input int pkt, input int pos, input logic [63:0] d,
                              input logic [7:0] keep, input logic last);
        int rem_bytes;
        logic [7:0] exp_keep;
        rem_bytes = length_of(pkt) - pos;
        exp_keep = (rem_bytes >= 8) ? 8'hff : 8'((1 << rem_bytes) - 1);
        if ((!STREAM && pkt >= PACKETS) || keep !== exp_keep || last !== (rem_bytes <= 8))
            $fatal(1, "AXIS pkt=%0d pos=%0d keep=%h expected=%h last=%b", pkt, pos, keep, exp_keep, last);
        for (int b = 0; b < 8; b++)
            if (exp_keep[b] && d[8*b +: 8] !== pattern(pkt, pos+b))
                $fatal(1, "AXIS pkt=%0d byte=%0d mismatch", pkt, pos+b);
    endtask

    logic hold_bo = 0, hold_tx = 0;
    logic [72:0] prev_bo;
    logic [135:0] prev_tx;
    always @(posedge clk) if (!rst) begin
        if (recovery !== 1'b0) $fatal(1, "Link recovery at cycle %0d", cycle);
        if (rx_hi_valid) begin
            rx_pairs++;
            if (tx_valid && tx_ready && tx_hi_valid) duplex++;
        end
        if (hold_bo && (bo_valid !== 1'b1 || {bo_data, bo_keep, bo_last} !== prev_bo))
            $fatal(1, "Bulk OUT changed while stalled");
        if (hold_tx && (tx_valid !== 1'b1 ||
            {tx_quad_valid, tx_quad_data, tx_hi_valid, tx_hi_data, tx_data, tx_ctrl, tx_first, tx_last} !== prev_tx))
            $fatal(1, "PHY TX changed while stalled");
        hold_bo = bo_valid && !bo_ready;
        hold_tx = tx_valid && !tx_ready;
        prev_bo = {bo_data, bo_keep, bo_last};
        prev_tx = {tx_quad_valid, tx_quad_data, tx_hi_valid, tx_hi_data, tx_data, tx_ctrl, tx_first, tx_last};
        if (hold_bo) bo_stalls++;
        if (hold_tx && tx_hi_valid) tx_stalls++;
        if (hold_tx && tx_quad_valid) quad_stalls++;
        if (reject_test && (bo_valid || bi_valid)) $fatal(1, "Corrupt DPP reached user stream");
        if (out_pkt < 2 && out_pos != 0 && (bo_valid && bo_ready) !== 1'b1)
            $fatal(1, "Bubble in 1024B user OUT at byte %0d", out_pos);
        if (in_pkt < 2 && in_pos != 0 && (bi_valid && bi_ready) !== 1'b1)
            $fatal(1, "Bubble in 1024B user IN at byte %0d", in_pos);
        if (bo_valid && bo_ready) begin
            check_axis(out_pkt, out_pos, bo_data, bo_keep, bo_last);
            if (bo_last) begin out_pkt++; out_pos = 0; end
            else out_pos += 8;
        end
        if (bi_valid && bi_ready) begin
            check_axis(in_pkt, in_pos, bi_data, bi_keep, bi_last);
            if (bi_last) begin in_pkt++; in_pos = 0; end
            else in_pos += 8;
        end
    end

    // Full 42-byte SSP BOS, little endian, WITH_LPM=0.
    localparam logic [335:0] BOS = {16'h000a, 32'h40b0000a, 32'h40300000, 32'h11000000,
        32'h0001000a, 32'h10140000, 32'h00030008, 32'h0003100a, 32'h00000000,
        32'h02100703, 32'h002a0f05};
    typedef enum {IDLE, LC, HP0, HP1, HP2, HP3, SDP, DPP} state_t;
    state_t state = IDLE;
    logic [31:0] dw0, dw1, tx_crc;
    logic [7:0] adv_credits = 0;
    logic saw_lgood = 0, saw_cap = 0, saw_bos = 0, saw_retry = 0, is_bulk;
    int headers = 0, acks = 0, tx_pkt = 0, status_reads = 0;
    int wire_in = 0, wire_out_ack = 0, t2_returned = 0;
    int len_tx, pos_tx, pairs_tx, beats_tx, first_cycle, payload_cycles;
    wire [127:0] tx_beat = {tx_quad_data, tx_hi_data, tx_data};

    task automatic header_done;
        if (tx_data[19:16] !== headers[3:0]) $fatal(1, "HP sequence mismatch at HP %0d", headers);
        headers++;
        if (!STREAM) lc_queue.push_back(LCMD_LGOOD | {7'd0, tx_data[19:16]});
        if (dw0[4:0] == TYPE_DP) begin
            if (!STREAM) begin lc_queue.push_back(LCMD_LCRD | {8'd0, 1'b1, credit2}); credit2++; end
            is_bulk = dw1[11:8] == 1;
            len_tx = dw1[31:16];
            if (is_bulk) begin
                if (tx_pkt >= PACKETS || dw0[31:25] !== 7'd5 || dw1[14:12] !== TT_BULK ||
                    dw1[7] !== 1'b1 || dw1[4:0] !== tx_pkt[4:0] || dw1[31:16] !== length_of(tx_pkt))
                    $fatal(1, "Incorrect EP1 DPH pkt=%0d dw0=%h dw1=%h", tx_pkt, dw0, dw1);
            end else if (dw1[11:7] !== 5'b00001 || dw1[14:12] !== TT_CONTROL ||
                         (saw_bos ? (!STREAM || len_tx != 16) : len_tx != 42))
                $fatal(1, "Unexpected EP0 DPH dw1=%h", dw1);
            state = SDP;
        end else begin
            if (!STREAM) begin lc_queue.push_back(LCMD_LCRD | {9'd0, credit1}); credit1++; end
            if (dw0 == 32'h0000_0080 && dw1 == 32'h0002_0000) saw_cap = 1;
            if (dw0[4:0] == TYPE_TP && dw1[11:8] == 2) begin
                if (dw1[3:0] !== TP_SUB_ACK || dw1[6] !== reject_test)
                    $fatal(1, "Unexpected EP2 TP dw1=%h", dw1);
                if (reject_test) saw_retry = 1;
                else acks++;
                if (dw1[25:21] !== acks[4:0]) $fatal(1, "Wrong EP2 ACK sequence dw1=%h", dw1);
            end
            state = IDLE;
        end
    endtask

    task automatic check_dpp;
        int width, idx;
        logic [7:0] value, expected;
        logic [31:0] final_crc;
        width = tx_quad_valid ? 16 : tx_hi_valid ? 8 : 4;
        if (tx_last !== (pos_tx + width >= len_tx + 8))
            $fatal(1, "TX last mismatch pkt=%0d pos=%0d", tx_pkt, pos_tx);
        if (pos_tx < len_tx) begin
            if (beats_tx == 0) first_cycle = cycle;
            beats_tx++;
            if (tx_hi_valid) pairs_tx += tx_quad_valid ? 2 : 1;
            payload_cycles = cycle - first_cycle + 1;
            if ((!QUAD || (!STREAM && !stall_quad)) && is_bulk && len_tx == 1024 && payload_cycles != beats_tx)
                $fatal(1, "Bubble in 1024B TX payload at byte %0d", pos_tx);
        end
        for (int b = 0; b < width; b++) begin
            idx = pos_tx + b;
            value = tx_beat[8*b +: 8];
            if (b < 4 && tx_ctrl[b] !== (idx >= len_tx+4 && idx < len_tx+8))
                $fatal(1, "TX ctrl mismatch pkt=%0d byte=%0d", tx_pkt, idx);
            if (idx < len_tx) begin
                expected = is_bulk ? pattern(tx_pkt, idx) : (saw_bos ? snapshot[8*idx +: 8] : BOS[8*idx +: 8]);
                if (value !== expected)
                    $fatal(1, "TX payload pkt=%0d byte=%0d got=%h expected=%h", tx_pkt, idx, value, expected);
                tx_crc = crc_byte(tx_crc, value);
            end else if (idx < len_tx + 4) begin
                final_crc = ~tx_crc;
                if (value !== final_crc[8*(idx-len_tx) +: 8])
                    $fatal(1, "TX CRC32 pkt=%0d byte=%0d expected CRC=%h", tx_pkt, idx, final_crc);
            end else if (idx < len_tx + 8 && value !== FRAMING_END[8*(idx-len_tx-4) +: 8])
                $fatal(1, "TX END mismatch pkt=%0d byte=%0d", tx_pkt, idx);
        end
        pos_tx += width;
        if (tx_last) begin
            if (is_bulk) begin
                if (pairs_tx != len_tx/8 || beats_tx != ((QUAD && len_tx==1024) ? 64 : payload_beats(len_tx)))
                    $fatal(1, "TX cycle/pair count mismatch pkt=%0d", tx_pkt);
                if (!STREAM) $display("TX pkt=%0d bytes=%0d payload_cycles=%0d beats=%0d pairs=%0d CRC32=%h",
                         tx_pkt, len_tx, payload_cycles, beats_tx, pairs_tx, ~tx_crc);
                tx_pkt++;
            end else if (saw_bos) status_reads++;
            else saw_bos = 1;
            state = IDLE;
        end
    endtask

    // The stream test uses the real 80-bit TX scheduler. Host responses are
    // triggered by accepted 128-bit blocks, not by queueing a DPH in the core.
    if (STREAM) begin : g_wire
        bit gt=0;
        initial begin #1.5; forever #4 gt=!gt; end
        wire bv,br,blast,skp;
        wire [127:0] blk;
        usb3_gen2_link_tx #(.WIDE_BULK(1),.EARLY_BULK_IN(EARLY)) packer (
            .sys_clk(clk),.sys_rst(rst),.tx_clk(gt),.tx_rst(rst),.flush(!u0),
            .s_valid(tx_valid),.s_ready(pack_ready),.s_ctrl(tx_ctrl),.s_data(tx_data),
            .s_hi_valid(tx_hi_valid),.s_hi_data(tx_hi_data),.s_lc_valid(fast_valid),
            .s_quad_valid(tx_quad_valid),.s_quad_data(tx_quad_data),
            .s_lc_ready(fast_ready),.s_lc_data(fast_data),.skp_pending(skp),
            .m_valid(bv),.m_ready(br),.m_data(blk),.m_last(blast));
        usb3_gen2_tx #(.DW(80)) serializer (
            .clk(gt),.rst(rst),.enable(u0),.tx_tseq(1'b0),.tx_ts1(1'b0),.tx_ts2(1'b0),
            .tx_data(1'b1),.link_config(8'd0),.s_valid(bv),.s_ready(br),.s_data(blk),
            .s_last(blast),.skp_pending_out(skp),.tx_os_pulse(),.tx_idle_pulse(),.m_valid(),.m_data());
        int n=0;
        bit is_dp, is_in, is_out_ack;
        always @(posedge gt) if (u0) begin
            if (n && br && !bv) $fatal(1,"underflow at block %0d",n);
            if (bv && br) begin
                if (n==0 && blast) begin
                    if (blk[42:32]==(LCMD_LGOOD|11'd15)) saw_lgood=1;
                    if ((blk[42:32]&11'h7f8)==LCMD_LCRD) begin
                        adv_credits[blk[34:32]]=1;
                        if (blk[34]) begin
                            if (blk[33:32]!==t2_returned[1:0]) $fatal(1,"LCRD2 index error");
                            t2_returned++;
                        end
                    end
                end else begin
                    if (n==0) begin
                        is_dp = blk[36:32]==TYPE_DP;
                        is_in = is_dp && blk[75:71]==5'b00011;
                        is_out_ack = blk[36:32]==TYPE_TP && blk[75:72]==2 && blk[67:64]==TP_SUB_ACK;
                        if (is_in && (blk[68:64]!==wire_in[4:0] || blk[95:80]!==1024)) $fatal(1,"bad wire DPH");
                    end
                    if (n==1) begin
                        lc_queue.push_back(LCMD_LGOOD | {7'd0,blk[19:16]});
                        if (is_dp) begin lc_queue.push_back(LCMD_LCRD | {8'd0,1'b1,credit2}); credit2++; end
                        else begin lc_queue.push_back(LCMD_LCRD | {9'd0,credit1}); credit1++; end
                    end
                    if (is_in) begin
                        for(int b=0;b<16;b++) begin
                            int pos;
                            pos = n*16+b-28;
                            if(pos>=0 && pos<1024 && blk[b*8+:8]!==pattern(wire_in,pos)) $fatal(1,"bad wire data");
                        end
                        if(blast !== (n==66)) $fatal(1,"wrong IN boundary");
                    end
                    if (blast) begin
                        if(is_in) wire_in++;
                        if(is_out_ack) wire_out_ack++;
                        n=0;
                    end else n++;
                end
            end
        end
    end

    // Do not count a stalled TX beat twice.
    always @(posedge clk) if (u0) begin : monitor
        logic [10:0] info;
        if (tx_valid !== 1'b1 && tx_hi_valid !== 1'b0) $fatal(1, "TX high without low valid");
        if (tx_quad_valid !== (QUAD && tx_valid && tx_hi_valid && is_bulk && len_tx==1024))
            $fatal(1,"TX quad flag invalid");
        if (tx_valid && tx_hi_valid !== (state == DPP && is_bulk && len_tx-pos_tx >= 8))
            $fatal(1, "TX high valid=%b state=%0d pkt=%0d pos=%0d", tx_hi_valid, state, tx_pkt, pos_tx);
        if (tx_valid && tx_ready) begin
            if (tx_first !== (state == IDLE)) $fatal(1, "TX first framing mismatch");
            if (state != DPP && tx_last !== (state == LC || (state == HP3 && dw0[4:0] != TYPE_DP)))
                $fatal(1, "TX last framing mismatch");
            if (state != DPP && tx_ctrl !== ((state == IDLE || state == SDP) ? 4'hf : 4'h0))
                $fatal(1, "TX framing ctrl mismatch");
            case (state)
                IDLE: if (tx_data == FRAMING_SLC) state = LC;
                      else if (tx_data == FRAMING_SHP) state = HP0;
                      else $fatal(1, "Unexpected framing %h", tx_data);
                LC: begin
                    if (tx_data[10:0] == (LCMD_LGOOD | 11'd15)) saw_lgood = 1;
                    if ((tx_data[10:0] & 11'h7f8) == LCMD_LCRD) adv_credits[tx_data[2:0]] = 1;
                    state = IDLE;
                end
                HP0: begin dw0 = tx_data; state = HP1; end
                HP1: begin dw1 = tx_data; state = HP2; end
                HP2: state = HP3;
                HP3: header_done();
                SDP: begin
                    if (tx_data !== FRAMING_SDP) $fatal(1, "Missing SDP");
                    pos_tx = 0;
                    beats_tx = 0;
                    pairs_tx = 0;
                    tx_crc = '1;
                    state = DPP;
                end
                DPP: check_dpp();
            endcase
        end
        if (!lc_valid || lc_ready) begin
            lc_valid <= lc_queue.size() != 0;
            if (lc_queue.size() != 0) begin
                info = lc_queue.pop_front();
                lc_data <= {crc5_11(info), info, crc5_11(info), info};
            end
        end
    end

    initial begin
        repeat (STREAM ? PACKETS*600+10000 : 20000) @(negedge clk);
        $fatal(1, "WIDE_BULK timeout: ACKs=%0d out=%0d in=%0d TX=%0d state=%0d", acks, out_pkt, in_pkt, tx_pkt, state);
    end

    task automatic read_status(input int count);
        setup_request(64'h0010_0000_0000_B0C0);
        send_hp(TYPE_TP,usb3_tp_dw1(TP_SUB_ACK,0,1,1,0,0));
        repeat(80) @(negedge clk);
        if(status_reads!=count || snapshot[63:0]!==64'h00000001_31444e55) $fatal(1,"B0 status %h",snapshot);
        status_stage(0);
    endtask

    // Model host scheduling/transport latency for returned Type 2 credits.
    // In particular the host must not be able to use a credit in the same
    // clock in which the device's block scheduler accepts the command.
    int released[0:CREDIT_DELAY-1];
    always @(posedge clk) if(STREAM) released[cycle%CREDIT_DELAY] <= t2_returned;

    task automatic measure_stream;
        int t0,dt_in,dt_out,credits0;
        read_status(1);
        repeat(2200) @(negedge clk); // allow the source to fill its 16 slots
        t0=cycle;
        for(int base=0;base<PACKETS;base+=8) begin
            send_hp(TYPE_TP,usb3_tp_dw1(TP_SUB_ACK,1,1,8,base[4:0],0));
            for(int i=1;i<=8;i++) begin
                while(wire_in<base+i) @(negedge clk);
                repeat(ACK_DELAY) @(negedge clk);
                send_hp(TYPE_TP,usb3_tp_dw1(TP_SUB_ACK,1,1,5'(8-i),5'(base+i),0));
            end
            repeat(WINDOW_GAP) @(negedge clk);
        end
        dt_in=cycle-t0;
        if(tx_pkt!=PACKETS || out_pkt!=0) $fatal(1,"unexpected IN count or OUT traffic");
        repeat(100) @(negedge clk);
        credits0=t2_returned;
        t0=cycle;
        for(int i=0;i<PACKETS;i++) begin
            // Max four Type 2 link credits and sixteen unacknowledged packets.
            while(i>=4+released[cycle%CREDIT_DELAY]-credits0 || i>=16+wire_out_ack) @(negedge clk);
            send_bulk(i,0);
        end
        while(wire_out_ack<PACKETS || out_pkt<PACKETS) @(negedge clk);
        dt_out=cycle-t0;
        read_status(2);
        if(snapshot[95:64]!==PACKETS*128 || stream_status[33] || wire_in!=PACKETS || acks!=PACKETS)
            $fatal(1,"wrong stream totals %h",stream_status);
        $display("TX width=%0d, payload stalls=%0d",QUAD ? 128 : 64,tx_stalls);
        $display("STREAM_MODEL packets=%0d ACK_delay=%0d window_gap=%0d credit_delay=%0d hold=%0d early=%0d IN=%0d clocks (%0.2f MB/s) OUT=%0d clocks (%0.2f MB/s)",
            PACKETS,ACK_DELAY,WINDOW_GAP,CREDIT_DELAY,HOLD,EARLY,dt_in,128000.0*PACKETS/dt_in,dt_out,128000.0*PACKETS/dt_out);
        if (dt_in*MIN_RATE>128000*PACKETS || dt_out*MIN_RATE>128000*PACKETS) $fatal(1,"below simulated target");
        $display("STREAM PASS: independent IN and OUT, 8-packet windows, EP0 status and payload checked");
        $finish;
    endtask

    initial begin
        repeat (6) @(negedge clk);
        rst = 0;
        repeat (4) @(negedge clk);
        lc_queue.push_back(LCMD_LGOOD | 11'd15);
        for (int i = 0; i < 8; i++) lc_queue.push_back(LCMD_LCRD | i[10:0]);
        u0 = 1;
        repeat (120) @(negedge clk);
        if (!saw_lgood || adv_credits !== 8'hff || !saw_cap) $fatal(1, "Missing SSP advertisement");
        setup_request(64'h002A_0000_0F00_0680); // GET_DESCRIPTOR(BOS)
        send_hp(TYPE_TP, usb3_tp_dw1(TP_SUB_ACK, 0, 1, 1, 0, 0));
        repeat (120) @(negedge clk);
        if (!saw_bos) $fatal(1, "Missing SSP BOS");
        status_stage(0);
        setup_request(64'h0000_0000_0005_0500); // SET_ADDRESS(5)
        status_stage(1);
        dev_addr = 5;
        setup_request(64'h0000_0000_0001_0900); // SET_CONFIGURATION(1)
        status_stage(1);
        if (configured !== 1'b1) $fatal(1, "SET_CONFIGURATION failed");
        $display("SSP enumeration: LGOOD_15, both credit pools, PortCap, 42B BOS, address and configuration");

        if (CHECK_RETRY) begin
            // Block the link queue, then reopen it on the exact cycle a
            // Retry ACK rewinds the endpoint. A pending DP must not escape.
            repeat (320) @(negedge clk);
            force u_dut.u_link.tx_hp_full = 1'b1;
            send_hp(TYPE_TP, usb3_tp_dw1(TP_SUB_ACK, 1, 1, 2, 0, 0));
            while (!u_dut.bi_dp_pend_q) @(negedge clk);
            send_hp(TYPE_TP, usb3_tp_dw1(TP_SUB_ACK, 1, 1, 1, 0, 1));
            while (!u_dut.bi_ack_tp_now_w) @(negedge clk);
            release u_dut.u_link.tx_hp_full;
            @(posedge clk);
            if (!u_dut.cur_retry_q || !u_dut.link_tx_hp_ready || !u_dut.bi_dp_pend_q)
                $fatal(1,"missed collision");
            if (u_dut.job_accept_dp) $fatal(1,"old DP accepted with Retry ACK");
            @(negedge clk);
            if (u_dut.bi_snd_ptr_q!=0 || u_dut.bi_dp_pend_q || u_dut.job_inprogress_q)
                $fatal(1,"rewind did not clear pending payload");
            while (wire_in<1) @(negedge clk);
            send_hp(TYPE_TP,usb3_tp_dw1(TP_SUB_ACK,1,1,0,1,0));
            repeat (250) @(negedge clk);
            if (wire_in!=1 || tx_pkt!=1 || u_dut.bi_ack_seq_q!=1)
                $fatal(1,"incorrect IN replay count or sequence");
            $display("IN_RETRY PASS"); $finish;
        end
        if (STREAM) measure_stream();

        reject_test = 1;
        send_bulk(0, 1);
        repeat (80) @(negedge clk);
        if (!saw_retry) $fatal(1, "No retry after corrupt high word");
        reject_test = 0;
        send_bulk(0, 0);
        for (int pkt = 0; pkt < PACKETS; pkt++) begin
            stress = pkt >= 2;
            stall_quad = QUAD && pkt == 1;
            if (pkt >= 2) send_bulk(pkt, 0);
            while (in_pkt <= pkt || acks <= pkt) @(negedge clk);
            // One packet per window: also ACK the preceding IN packet.
            send_hp(TYPE_TP, usb3_tp_dw1(TP_SUB_ACK, 1, 1, 1, pkt[4:0], 0));
            if (pkt == 0) begin
                // Start the OUT header with the IN header for quad mode: the
                // six framing clocks would otherwise cover 6 of 64 beats.
                if (QUAD) begin
                    while (!(tx_valid && tx_first && tx_data==FRAMING_SHP)) @(negedge clk);
                end else begin
                    while (!(tx_valid && tx_hi_valid)) @(negedge clk);
                end
                send_bulk(1, 0); // second OUT overlaps first IN, not just FIFO activity
            end
            while (tx_pkt <= pkt) @(negedge clk);
        end
        send_hp(TYPE_TP, usb3_tp_dw1(TP_SUB_ACK, 1, 1, 0, 5'(PACKETS), 0));
        repeat (80) @(negedge clk);
        if (acks != PACKETS || out_pkt != PACKETS || in_pkt != PACKETS || tx_pkt != PACKETS ||
            state != IDLE || duplex < (QUAD ? 64 : 120) || (QUAD && !quad_stalls) ||
            !bo_stalls || !tx_stalls || configured !== 1'b1)
            $fatal(1, "Bad completion: ACKs=%0d out=%0d in=%0d TX=%0d duplex=%0d stalls=%0d/%0d",
                   acks, out_pkt, in_pkt, tx_pkt, duplex, bo_stalls, tx_stalls);
        $display("WIDE_BULK PASS packets=%0d simultaneous_payload_cycles=%0d OUT_stalls=%0d TX_pair_stalls=%0d quad_stalls=%0d",
                 tx_pkt, duplex, bo_stalls, tx_stalls, quad_stalls);
        $finish;
    end
endmodule

module tb_usb3_stream;
    tb_usb3_wide_bulk #(.STREAM(1)) bench();
endmodule

module tb_usb3_in_retry;
    tb_usb3_wide_bulk #(.STREAM(1),.CHECK_RETRY(1)) bench();
endmodule

module tb_usb3_stream_slow;
    tb_usb3_wide_bulk #(.STREAM(1),.WINDOW_GAP(141)) bench();
endmodule

module tb_usb3_quad_mixed;
    tb_usb3_wide_bulk #(.QUAD(1)) bench();
endmodule

// Sensitivity experiments, not part of the 800 MB/s pass criterion. Use the
// same payload, DUT and monitor; vary only the explicit host/policy parameters.
module tb_usb3_stream_sweep #(
    parameter int GAP=12, CREDIT=90, RESERVE=0, PREFIX=1, QUAD=1
);
    tb_usb3_wide_bulk #(.STREAM(1),.QUAD(QUAD),.STREAM_PACKETS(128),.WINDOW_GAP(GAP),
        .CREDIT_DELAY(CREDIT),.HOLD(RESERVE),.EARLY(PREFIX),.MIN_RATE(0)) bench();
endmodule
