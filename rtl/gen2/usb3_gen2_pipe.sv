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
