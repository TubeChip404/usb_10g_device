//==============================================================================
// Module Name  : usb3_ssp_lfps
// Description  : USB 3.2 SuperSpeedPlus (Gen 2x1) Polling LFPS signaling:
//                - usb3_ssp_scd_gen   : SCD1 (0010b) / SCD2 (1101b) & plain
//                                       Polling.LFPS burst generator.
//                - usb3_ssp_scd_chk   : SCD1 / SCD2 / plain Polling.LFPS
//                                       receiver using inter-burst period.
//                - usb3_ssp_lbpm_gen  : 8-bit LBPM PWM generator (tPWM=2.2us).
//                - usb3_ssp_lbpm_chk  : 8-bit LBPM PWM receiver.
//                - usb3_ssp_polling   : SuperSpeedPlus Polling FSM
//                                       (Polling.LFPS -> LFPSPlus -> SCD-End ->
//                                        PortMatch -> PortConfig -> Done /
//                                        SS-Fallback / Fail).
// Clock Domain : clk (sys_clk, 125 MHz).
// Reset Type   : rst, active-high synchronous.
// Latency      : Edge/pulse outputs are 1 cycle synchronous to clk.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_ssp_scd_gen #(
    parameter int SYS_CLK_HZ  = 125_000_000,
    parameter int TIMER_SCALE = 1
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire [1:0]  mode,      // 0=plain (10us), 1=SCD1 (0010b), 2=SCD2 (1101b)
    output wire        tx_lfps,
    output wire [15:0] count
);
    import usb3_pkg::*;

    localparam int BURST_CYC    = ((SYS_CLK_HZ / 1_000_000) / TIMER_SCALE < 2) ? 2 :
                                  ((SYS_CLK_HZ / 1_000_000) / TIMER_SCALE);
    localparam int REPEAT0_CYC  = ((SYS_CLK_HZ / 1_000_000) * 15 / (2 * TIMER_SCALE) < 4) ? 4 :
                                  ((SYS_CLK_HZ / 1_000_000) * 15 / (2 * TIMER_SCALE));
    localparam int REPEAT1_CYC  = ((SYS_CLK_HZ / 1_000_000) * 25 / (2 * TIMER_SCALE) < 8) ? 8 :
                                  ((SYS_CLK_HZ / 1_000_000) * 25 / (2 * TIMER_SCALE));
    localparam int REPEATN_CYC  = ((SYS_CLK_HZ / 1_000_000) * 10 / TIMER_SCALE < 6) ? 6 :
                                  ((SYS_CLK_HZ / 1_000_000) * 10 / TIMER_SCALE);

    logic [15:0] timer_q;
    logic [1:0]  bit_idx_q;
    logic [15:0] count_q;

    logic cur_bit_w;
    logic [15:0] repeat_cyc_w;

    always_comb begin
        if (mode == 2'd1) begin
            cur_bit_w    = SSP_SCD1[bit_idx_q];
            repeat_cyc_w = cur_bit_w ? 16'(REPEAT1_CYC) : 16'(REPEAT0_CYC);
        end else if (mode == 2'd2) begin
            cur_bit_w    = SSP_SCD2[bit_idx_q];
            repeat_cyc_w = cur_bit_w ? 16'(REPEAT1_CYC) : 16'(REPEAT0_CYC);
        end else begin
            cur_bit_w    = 1'b0;
            repeat_cyc_w = 16'(REPEATN_CYC);
        end
    end

    always_ff @(posedge clk) begin
        if (rst || !enable) begin
            timer_q   <= 16'd0;
            bit_idx_q <= 2'd0;
            count_q   <= 16'd0;
        end else begin
            if (timer_q >= repeat_cyc_w - 16'd1) begin
                timer_q   <= 16'd0;
                bit_idx_q <= bit_idx_q + 2'd1;
                if ((mode == 2'd0) || (bit_idx_q == 2'd3)) begin
                    if (count_q != 16'hFFFF) begin
                        count_q <= count_q + 16'd1;
                    end
                end
            end else begin
                timer_q <= timer_q + 16'd1;
            end
        end
    end

    assign tx_lfps = enable && (timer_q < 16'(BURST_CYC));
    assign count   = count_q;

endmodule


module usb3_ssp_scd_chk #(
    parameter int SYS_CLK_HZ  = 125_000_000,
    parameter int TIMER_SCALE = 1
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        clear,
    input  wire        burst_start_d,
    input  wire [23:0] period,
    output wire        scd1,
    output wire        scd2,
    output wire        plain
);
    import usb3_pkg::*;

    // Period windows (USB 3.2 Table 6-32): 0 = [6us, 9us], 1 = [11us, 14us],
    // guard band (9..11us) = plain Gen 1 Polling.LFPS.
    localparam int P_LO0 = ((SYS_CLK_HZ / 1_000_000) * 6  / TIMER_SCALE < 3) ? 3 :
                           ((SYS_CLK_HZ / 1_000_000) * 6  / TIMER_SCALE);
    localparam int P_HI0 = ((SYS_CLK_HZ / 1_000_000) * 9  / TIMER_SCALE < 5) ? 5 :
                           ((SYS_CLK_HZ / 1_000_000) * 9  / TIMER_SCALE);
    localparam int P_LO1 = ((SYS_CLK_HZ / 1_000_000) * 11 / TIMER_SCALE < 7) ? 7 :
                           ((SYS_CLK_HZ / 1_000_000) * 11 / TIMER_SCALE);
    localparam int P_HI1 = ((SYS_CLK_HZ / 1_000_000) * 14 / TIMER_SCALE < 9) ? 9 :
                           ((SYS_CLK_HZ / 1_000_000) * 14 / TIMER_SCALE);

    logic [3:0] bits_q;
    logic [2:0] valid_q;
    logic       scd1_q, scd2_q, plain_q;

    wire b0_w      = (period >= 24'(P_LO0)) && (period <= 24'(P_HI0));
    wire b1_w      = (period >= 24'(P_LO1)) && (period <= 24'(P_HI1));
    wire polling_w = (period >= 24'(P_LO0)) && (period <= 24'(P_HI1));
    wire [3:0] next_bits_w = {b1_w, bits_q[3:1]};

    always_ff @(posedge clk) begin
        if (rst || clear) begin
            bits_q  <= 4'd0;
            valid_q <= 3'd0;
            scd1_q  <= 1'b0;
            scd2_q  <= 1'b0;
            plain_q <= 1'b0;
        end else begin
            scd1_q  <= 1'b0;
            scd2_q  <= 1'b0;
            plain_q <= 1'b0;
            if (burst_start_d) begin
                if (b0_w || b1_w) begin
                    bits_q <= next_bits_w;
                    if (valid_q < 3'd4) begin
                        valid_q <= valid_q + 3'd1;
                    end
                    if (valid_q >= 3'd3) begin
                        scd1_q <= (next_bits_w == SSP_SCD1);
                        scd2_q <= (next_bits_w == SSP_SCD2);
                    end
                end else begin
                    valid_q <= 3'd0;
                    plain_q <= polling_w;
                end
            end
        end
    end

    assign scd1  = scd1_q;
    assign scd2  = scd2_q;
    assign plain = plain_q;

endmodule


module usb3_ssp_lbpm_gen #(
    parameter int SYS_CLK_HZ  = 125_000_000,
    parameter int TIMER_SCALE = 1
) (
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,
    input  wire [7:0] data,
    output wire       tx_lfps,
    output wire       sent,
    output wire [7:0] current
);
    // tPWM = 2.2 us; USB 3.2 Table 6-33:
    //   tLFPS-0 in [1/4, 1/3] tPWM -> target ~0.29 tPWM (0.64 us, centered in [0.50, 0.80] us)
    //   tLFPS-1 in [2/3, 3/4] tPWM -> target ~0.71 tPWM (1.56 us, centered in [1.33, 1.80] us)
    // delimiter = tPWM LFPS followed by tPWM EI.
    localparam int T_PWM = ((SYS_CLK_HZ / 100_000) * 22 / (100 * TIMER_SCALE) < 6) ? 6 :
                           ((SYS_CLK_HZ / 100_000) * 22 / (100 * TIMER_SCALE));
    localparam int T_0   = ((T_PWM * 29) / 100 < 2) ? 2 : ((T_PWM * 29) / 100);
    localparam int T_1   = ((T_PWM * 71) / 100 < 4) ? 4 : ((T_PWM * 71) / 100);

    logic [15:0] timer_q;
    logic [3:0]  index_q;   // 0 = delimiter, 1..8 = current[0..7]
    logic        phase_q;   // delimiter phase: 0 = LFPS, 1 = EI
    logic [7:0]  current_q;
    logic        sent_q;

    logic cur_bit_w;
    always_comb begin
        if ((index_q >= 4'd1) && (index_q <= 4'd8)) begin
            cur_bit_w = current_q[index_q - 4'd1];
        end else begin
            cur_bit_w = 1'b0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst || !enable) begin
            timer_q   <= 16'd0;
            index_q   <= 4'd0;
            phase_q   <= 1'b0;
            current_q <= data;
            sent_q    <= 1'b0;
        end else begin
            sent_q <= 1'b0;
            if (timer_q >= 16'(T_PWM - 1)) begin
                timer_q <= 16'd0;
                if (index_q == 4'd0) begin
                    phase_q <= ~phase_q;
                    if (phase_q) begin
                        index_q <= 4'd1;
                    end
                end else if (index_q == 4'd8) begin
                    index_q   <= 4'd0;
                    phase_q   <= 1'b0;
                    sent_q    <= 1'b1;
                    current_q <= data;
                end else begin
                    index_q <= index_q + 4'd1;
                end
            end else begin
                timer_q <= timer_q + 16'd1;
            end
        end
    end

    assign tx_lfps = !enable ? 1'b0 :
                     (index_q == 4'd0) ? (~phase_q) :
                     (timer_q < (cur_bit_w ? 16'(T_1) : 16'(T_0)));
    assign sent    = sent_q;
    assign current = current_q;

endmodule


module usb3_ssp_lbpm_chk #(
    parameter int SYS_CLK_HZ  = 125_000_000,
    parameter int TIMER_SCALE = 1
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        clear,
    input  wire        burst_end_d,
    input  wire [23:0] burst,
    input  wire [23:0] gap,
    output wire        received,
    output wire [7:0]  data
);
    localparam int T_PWM = ((SYS_CLK_HZ / 100_000) * 22 / (100 * TIMER_SCALE) < 6) ? 6 :
                           ((SYS_CLK_HZ / 100_000) * 22 / (100 * TIMER_SCALE));
    localparam int LO0   = ((T_PWM * 45)  / 220 < 1) ? 1 : ((T_PWM * 45)  / 220);
    localparam int HI0   = ((T_PWM * 85)  / 220) + 1;
    localparam int LO1   = ((T_PWM * 128) / 220 < HI0 + 1) ? (HI0 + 1) : ((T_PWM * 128) / 220);
    localparam int HI1   = ((T_PWM * 185) / 220) + 1;
    localparam int DELIM = ((T_PWM * 190) / 220 < HI1) ? HI1 : ((T_PWM * 190) / 220);
    localparam int GAP_MAX = 3 * T_PWM;

    logic       started_q;
    logic [3:0] count_q;
    logic [7:0] shift_q;
    logic       received_q;
    logic [7:0] data_q;

    wire is0_w = (burst >= 24'(LO0)) && (burst <= 24'(HI0));
    wire is1_w = (burst >= 24'(LO1)) && (burst <= 24'(HI1));
    wire isd_w = (burst >= 24'(DELIM));

    always_ff @(posedge clk) begin
        if (rst || clear) begin
            started_q  <= 1'b0;
            count_q    <= 4'd0;
            shift_q    <= 8'd0;
            received_q <= 1'b0;
            data_q     <= 8'd0;
        end else begin
            received_q <= 1'b0;
            if (gap > 24'(GAP_MAX)) begin
                started_q <= 1'b0;
                count_q   <= 4'd0;
            end
            if (burst_end_d) begin
                if (isd_w) begin
                    if (started_q && (count_q == 4'd8)) begin
                        received_q <= 1'b1;
                        data_q     <= shift_q;
                    end
                    started_q <= 1'b1;
                    count_q   <= 4'd0;
                end else if (started_q && (is0_w || is1_w) && (count_q != 4'd8)) begin
                    shift_q <= {is1_w, shift_q[7:1]};
                    count_q <= count_q + 4'd1;
                end else begin
                    started_q <= 1'b0;
                    count_q   <= 4'd0;
                end
            end
        end
    end

    assign received = received_q;
    assign data     = data_q;

endmodule


module usb3_ssp_polling #(
    parameter int SYS_CLK_HZ   = 125_000_000,
    parameter int TIMER_SCALE  = 1,
    parameter bit GEN2_CAPABLE = 1'b1
) (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       rx_idle,      // filtered RX electrical idle
    output wire       tx_active,    // 1 when SSPPolling drives TX LFPS/idle
    output wire       tx_lfps,      // 1 during LFPS burst, 0 during EI
    output wire       done,         // SSP handshake succeeded (check gen2)
    output wire       ss_fallback,  // partner is Gen 1 only
    output wire       fail,         // LBPM timeout
    output wire       gen2,         // negotiated Gen 2x1
    output wire [3:0] state
);
    localparam logic [3:0] ST_IDLE       = 4'd0;
    localparam logic [3:0] ST_POLL_LFPS  = 4'd1;
    localparam logic [3:0] ST_POLL_PLUS  = 4'd2;
    localparam logic [3:0] ST_SCD_END    = 4'd3;
    localparam logic [3:0] ST_PORT_MATCH = 4'd4;
    localparam logic [3:0] ST_PORT_CFG   = 4'd5;
    localparam logic [3:0] ST_DONE       = 4'd6;
    localparam logic [3:0] ST_FALLBACK   = 4'd7;
    localparam logic [3:0] ST_FAIL       = 4'd8;

    localparam int BURST_1US     = ((SYS_CLK_HZ / 1_000_000) / TIMER_SCALE < 2) ? 2 :
                                   ((SYS_CLK_HZ / 1_000_000) / TIMER_SCALE);
    localparam int SCD_END_CYC   = BURST_1US + 2 * (((SYS_CLK_HZ / 1_000_000) * 14 / TIMER_SCALE < 9) ? 9 :
                                                    ((SYS_CLK_HZ / 1_000_000) * 14 / TIMER_SCALE));
    localparam int LBPM_TIMEOUT  = ((SYS_CLK_HZ / 1000) * 12 / TIMER_SCALE < 64) ? 64 :
                                   ((SYS_CLK_HZ / 1000) * 12 / TIMER_SCALE);

    // Front-end burst/period/gap measurement on rx_idle.
    logic        idle_d_q;
    logic        start_d_q, end_d_q;
    logic [23:0] period_cnt_q, period_q;
    logic [23:0] burst_cnt_q, burst_q;
    logic [23:0] gap_cnt_q;

    wire burst_start_w = idle_d_q & ~rx_idle;
    wire burst_end_w   = ~idle_d_q & rx_idle;

    always_ff @(posedge clk) begin
        if (rst) begin
            idle_d_q     <= 1'b1;
            start_d_q    <= 1'b0;
            end_d_q      <= 1'b0;
            period_cnt_q <= 24'd0;
            period_q     <= 24'd0;
            burst_cnt_q  <= 24'd0;
            burst_q      <= 24'd0;
            gap_cnt_q    <= 24'd0;
        end else begin
            idle_d_q  <= rx_idle;
            start_d_q <= burst_start_w;
            end_d_q   <= burst_end_w;

            if (burst_start_w) begin
                period_q     <= period_cnt_q;
                period_cnt_q <= 24'd1;
            end else if (period_cnt_q != 24'hFFFFFF) begin
                period_cnt_q <= period_cnt_q + 24'd1;
            end

            if (burst_start_w) begin
                burst_cnt_q <= 24'd1;
            end else if (!rx_idle && (burst_cnt_q != 24'hFFFFFF)) begin
                burst_cnt_q <= burst_cnt_q + 24'd1;
            end
            if (burst_end_w) begin
                burst_q <= burst_cnt_q;
            end

            if (!rx_idle) begin
                gap_cnt_q <= 24'd0;
            end else if (gap_cnt_q != 24'hFFFFFF) begin
                gap_cnt_q <= gap_cnt_q + 24'd1;
            end
        end
    end

    logic [3:0]  state_q;
    logic        scd_rx_q;
    logic [15:0] scd_sent_ref_q;
    logic [4:0]  plain_cnt_q;
    logic [23:0] timer_q;
    logic [7:0]  tx_cap_q;
    logic [7:0]  rx_last_q;
    logic [2:0]  rx_cnt_q;
    logic [2:0]  tx_cnt_q;
    logic        gen2_q;

    wire scd_gen_en_w = (state_q == ST_POLL_LFPS) || (state_q == ST_POLL_PLUS);
    wire [1:0] scd_mode_w = (state_q == ST_POLL_PLUS) ? 2'd2 : 2'd1;
    wire scd_tx_lfps_w;
    wire [15:0] scd_count_w;

    usb3_ssp_scd_gen #(
        .SYS_CLK_HZ  (SYS_CLK_HZ),
        .TIMER_SCALE (TIMER_SCALE)
    ) u_scd_gen (
        .clk     (clk),
        .rst     (rst),
        .enable  (scd_gen_en_w),
        .mode    (scd_mode_w),
        .tx_lfps (scd_tx_lfps_w),
        .count   (scd_count_w)
    );

    wire scd1_rx_w, scd2_rx_w, plain_rx_w;
    usb3_ssp_scd_chk #(
        .SYS_CLK_HZ  (SYS_CLK_HZ),
        .TIMER_SCALE (TIMER_SCALE)
    ) u_scd_chk (
        .clk           (clk),
        .rst           (rst),
        .clear         (state_q == ST_IDLE),
        .burst_start_d (start_d_q),
        .period        (period_q),
        .scd1          (scd1_rx_w),
        .scd2          (scd2_rx_w),
        .plain         (plain_rx_w)
    );

    wire lbpm_gen_en_w = (state_q == ST_PORT_MATCH) || (state_q == ST_PORT_CFG);
    wire [7:0] lbpm_tx_data_w = (state_q == ST_PORT_CFG) ? 8'h01 : tx_cap_q;
    wire lbpm_tx_lfps_w, lbpm_sent_w;
    wire [7:0] lbpm_cur_w;

    usb3_ssp_lbpm_gen #(
        .SYS_CLK_HZ  (SYS_CLK_HZ),
        .TIMER_SCALE (TIMER_SCALE)
    ) u_lbpm_gen (
        .clk     (clk),
        .rst     (rst),
        .enable  (lbpm_gen_en_w),
        .data    (lbpm_tx_data_w),
        .tx_lfps (lbpm_tx_lfps_w),
        .sent    (lbpm_sent_w),
        .current (lbpm_cur_w)
    );

    wire lbpm_rx_w;
    wire [7:0] lbpm_rx_data_w;

    usb3_ssp_lbpm_chk #(
        .SYS_CLK_HZ  (SYS_CLK_HZ),
        .TIMER_SCALE (TIMER_SCALE)
    ) u_lbpm_chk (
        .clk         (clk),
        .rst         (rst),
        .clear       (state_q == ST_IDLE),
        .burst_end_d (end_d_q),
        .burst       (burst_q),
        .gap         (gap_cnt_q),
        .received    (lbpm_rx_w),
        .data        (lbpm_rx_data_w)
    );

    always_ff @(posedge clk) begin
        if (rst || !start) begin
            state_q        <= ST_IDLE;
            scd_rx_q       <= 1'b0;
            scd_sent_ref_q <= 16'd0;
            plain_cnt_q    <= 5'd0;
            timer_q        <= 24'd0;
            tx_cap_q       <= {5'b0, GEN2_CAPABLE, 2'b00};
            rx_last_q      <= 8'd0;
            rx_cnt_q       <= 3'd0;
            tx_cnt_q       <= 3'd0;
            gen2_q         <= 1'b0;
        end else begin
            case (state_q)
                ST_IDLE: begin
                    tx_cap_q    <= {5'b0, GEN2_CAPABLE, 2'b00};
                    scd_rx_q    <= 1'b0;
                    plain_cnt_q <= 5'd0;
                    timer_q     <= 24'd0;
                    rx_cnt_q    <= 3'd0;
                    tx_cnt_q    <= 3'd0;
                    gen2_q      <= 1'b0;
                    state_q     <= ST_POLL_LFPS;
                end

                ST_POLL_LFPS: begin
                    if (!scd_rx_q && (scd1_rx_w || scd2_rx_w)) begin
                        scd_rx_q       <= 1'b1;
                        scd_sent_ref_q <= scd_count_w;
                    end
                    if (plain_rx_w && (plain_cnt_q < 5'd16)) begin
                        plain_cnt_q <= plain_cnt_q + 5'd1;
                    end
                    if (scd_rx_q && (scd_count_w >= scd_sent_ref_q + 16'd2)) begin
                        scd_rx_q <= 1'b0;
                        state_q  <= ST_POLL_PLUS;
                    end else if (!scd_rx_q && (plain_cnt_q >= 5'd16) && (scd_count_w >= 16'd4)) begin
                        gen2_q  <= 1'b0;
                        state_q <= ST_FALLBACK;
                    end
                end

                ST_POLL_PLUS: begin
                    if (!scd_rx_q && scd2_rx_w) begin
                        scd_rx_q       <= 1'b1;
                        scd_sent_ref_q <= scd_count_w;
                    end
                    if (scd_rx_q && (scd_count_w >= scd_sent_ref_q + 16'd2)) begin
                        timer_q <= 24'd0;
                        state_q <= ST_SCD_END;
                    end
                end

                ST_SCD_END: begin
                    if (timer_q >= 24'(SCD_END_CYC)) begin
                        timer_q  <= 24'd0;
                        rx_cnt_q <= 3'd0;
                        tx_cnt_q <= 3'd0;
                        state_q  <= ST_PORT_MATCH;
                    end else begin
                        timer_q <= timer_q + 24'd1;
                    end
                end

                ST_PORT_MATCH: begin
                    if (timer_q >= 24'(LBPM_TIMEOUT)) begin
                        state_q <= ST_FAIL;
                    end else begin
                        timer_q <= timer_q + 24'd1;
                        if (lbpm_rx_w) begin
                            if (lbpm_rx_data_w[1:0] == 2'b00) begin
                                tx_cap_q <= lbpm_rx_data_w & tx_cap_q;
                                if (lbpm_rx_data_w == tx_cap_q) begin
                                    if (rx_cnt_q < 3'd2) rx_cnt_q <= rx_cnt_q + 3'd1;
                                end else begin
                                    rx_cnt_q <= 3'd0;
                                    tx_cnt_q <= 3'd0;
                                end
                            end else if (lbpm_rx_data_w[1:0] == 2'b01) begin
                                // Partner already advanced to PHY Ready.
                                if (rx_cnt_q < 3'd2) rx_cnt_q <= rx_cnt_q + 3'd1;
                            end else begin
                                rx_cnt_q <= 3'd0;
                                tx_cnt_q <= 3'd0;
                            end
                        end
                        if (lbpm_sent_w) begin
                            if ((lbpm_cur_w == tx_cap_q) && (rx_cnt_q == 3'd2)) begin
                                tx_cnt_q <= tx_cnt_q + 3'd1;
                            end else begin
                                tx_cnt_q <= 3'd0;
                            end
                        end
                        if (tx_cnt_q >= 3'd4) begin
                            gen2_q   <= tx_cap_q[2];
                            rx_cnt_q <= 3'd0;
                            tx_cnt_q <= 3'd0;
                            rx_last_q <= 8'd0;
                            state_q  <= ST_PORT_CFG;
                        end
                    end
                end

                ST_PORT_CFG: begin
                    // LBPM 12 ms timeout continues from ST_PORT_MATCH without reset.
                    if (timer_q >= 24'(LBPM_TIMEOUT)) begin
                        state_q <= ST_FAIL;
                    end else begin
                        timer_q <= timer_q + 24'd1;
                        if (lbpm_rx_w) begin
                            rx_last_q <= lbpm_rx_data_w;
                            if ((lbpm_rx_data_w[1:0] == 2'b01) &&
                                (lbpm_rx_data_w == rx_last_q) && !lbpm_rx_data_w[7]) begin
                                if (rx_cnt_q < 3'd2) rx_cnt_q <= rx_cnt_q + 3'd1;
                            end else if (lbpm_rx_data_w[1:0] == 2'b01) begin
                                rx_cnt_q <= 3'd1;
                                tx_cnt_q <= 3'd0;
                            end else begin
                                rx_cnt_q <= 3'd0;
                                tx_cnt_q <= 3'd0;
                            end
                        end
                        if (lbpm_sent_w && (lbpm_cur_w == 8'h01) && (rx_cnt_q == 3'd2)) begin
                            tx_cnt_q <= tx_cnt_q + 3'd1;
                        end
                        if (tx_cnt_q >= 3'd4) begin
                            state_q <= ST_DONE;
                        end
                    end
                end

                ST_DONE:     state_q <= ST_DONE;
                ST_FALLBACK: state_q <= ST_FALLBACK;
                ST_FAIL:     state_q <= ST_FAIL;
                default:     state_q <= ST_IDLE;
            endcase
        end
    end

    assign tx_active   = (state_q == ST_POLL_LFPS) || (state_q == ST_POLL_PLUS) ||
                         (state_q == ST_SCD_END)   || (state_q == ST_PORT_MATCH) ||
                         (state_q == ST_PORT_CFG);
    assign tx_lfps     = scd_gen_en_w ? scd_tx_lfps_w :
                         (state_q == ST_SCD_END) ? (timer_q < 24'(BURST_1US)) :
                         lbpm_gen_en_w ? lbpm_tx_lfps_w : 1'b0;
    assign done        = (state_q == ST_DONE);
    assign ss_fallback = (state_q == ST_FALLBACK);
    assign fail        = (state_q == ST_FAIL);
    assign gen2        = gen2_q;
    assign state       = state_q;

endmodule

`default_nettype wire
