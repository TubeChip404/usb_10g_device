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
