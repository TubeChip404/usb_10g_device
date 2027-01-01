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
