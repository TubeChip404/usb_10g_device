//==============================================================================
// Testbench  : tb_usb3_units
// Description: Self-checking unit tests for CRC packages, 8b/10b, scrambler,
//              TS1 generation/detection, RX SKP removal and framing
//              word alignment.
//==============================================================================
`timescale 1ns / 1ps

module tb_usb3_units;
    import usb3_pkg::*;
    import usb3_crc_pkg::*;

    logic clk125 = 1'b0;
    logic clk250 = 1'b0;
    always #4 clk125 = ~clk125;
    always #2 clk250 = ~clk250;

    logic rst250 = 1'b1;
    logic rst125 = 1'b1;
    logic rst_ts = 1'b1;

    integer errors = 0;

    task automatic fail(input string name);
        begin
            errors = errors + 1;
            $display("FAIL: %s", name);
        end
    endtask

    // 8b/10b DUTs.
    logic        enc_ce;
    logic [15:0] enc_data;
    logic [1:0]  enc_ctrl;
    wire  [19:0] enc_code;
    wire         enc_rd;
    usb3_8b10b_enc2 u_enc (
        .clk      (clk250),
        .rst      (rst250),
        .ce       (enc_ce),
        .data_in  (enc_data),
        .ctrl_in  (enc_ctrl),
        .code_out (enc_code),
        .rd_out   (enc_rd)
    );

    logic        dec_ce;
    logic [19:0] dec_code;
    wire  [15:0] dec_data;
    wire  [1:0]  dec_ctrl;
    wire         dec_err;
    usb3_8b10b_dec2 u_dec (
        .clk       (clk250),
        .rst       (rst250),
        .ce        (dec_ce),
        .code_in   (dec_code),
        .data_out  (dec_data),
        .ctrl_out  (dec_ctrl),
        .error_out (dec_err)
    );

    // LFPS RX burst classification: Ping, Polling, U1 and U2/U3 exits.
    logic lfps_rx_idle, lfps_rx_errors;
    wire  lfps_rx_polling, lfps_rx_u1, lfps_rx_u2, lfps_rx_ping, lfps_rx_reset;
    usb3_lfps_rx #(
        .BURST_MIN   (4),
        .BURST_MAX   (8),
        .U1_EXIT_MIN (2),
        .U2_EXIT_MIN (4),
        .PING_MIN    (1),
        .PING_MAX    (2),
        .RESET_DETECT_CYCLES (6)
    ) u_lfps_rx (
        .clk        (clk125),
        .rst        (rst125),
        .rx_idle    (lfps_rx_idle),
        .rx_errors  (lfps_rx_errors),
        .rx_polling (lfps_rx_polling),
        .rx_u1_exit (lfps_rx_u1),
        .rx_u2_exit (lfps_rx_u2),
        .rx_ping    (lfps_rx_ping),
        .rx_reset   (lfps_rx_reset)
    );

    // Scrambler / descrambler pair.
    logic        scr_clear, scr_ce;
    logic [31:0] scr_data_in, scr_data_out, dscr_data_out;
    logic [3:0]  scr_ctrl_in, scr_ctrl_out, dscr_ctrl_out;
    wire  [31:0] scr_data_mid;
    wire  [3:0]  scr_ctrl_mid;
    usb3_scrambler #(.INIT_STATE(16'h7DBD)) u_scr (
        .clk      (clk125),
        .rst      (rst125),
        .clear    (scr_clear),
        .ce       (scr_ce),
        .enable   (1'b1),
        .data_in  (scr_data_in),
        .ctrl_in  (scr_ctrl_in),
        .data_out (scr_data_mid),
        .ctrl_out (scr_ctrl_mid)
    );
    usb3_scrambler #(.INIT_STATE(16'h7DBD)) u_dscr (
        .clk      (clk125),
        .rst      (rst125),
        .clear    (scr_clear),
        .ce       (scr_ce),
        .enable   (1'b1),
        .data_in  (scr_data_mid),
        .ctrl_in  (scr_ctrl_mid),
        .data_out (dscr_data_out),
        .ctrl_out (dscr_ctrl_out)
    );

    // TS1 generator/detector.
    logic        ts_start_ts1, ts_ready;
    wire         ts_valid, ts_first, ts_last, ts_done, ts_active;
    wire  [31:0] ts_data;
    wire  [3:0]  ts_ctrl;
    wire         ts_detected;
    wire  [7:0]  ts_link_cfg;
    wire         ts_inv, ts2, ts1;
    usb3_ts_gen #(.TSEQ_SETS(2)) u_ts_gen (
        .clk            (clk125),
        .rst            (rst_ts),
        .start_tseq     (1'b0),
        .start_ts1      (ts_start_ts1),
        .start_ts2      (1'b0),
        .abort          (1'b0),
        .ts2_reset      (1'b0),
        .ts2_loopback   (1'b0),
        .ts2_scrambling (1'b1),
        .tx_ready       (ts_ready),
        .valid          (ts_valid),
        .data           (ts_data),
        .ctrl           (ts_ctrl),
        .first          (ts_first),
        .last           (ts_last),
        .done           (ts_done),
        .active         (ts_active)
    );
    usb3_ts_detect u_ts_detect (
        .clk             (clk125),
        .rst             (rst_ts),
        .valid           (ts_valid),
        .data            (ts_data),
        .ctrl            (ts_ctrl),
        .rx_ts1          (ts_detected),
        .rx_ts1_inv      (ts_inv),
        .rx_ts2          (ts2),
        .rx_ts2_link_cfg (ts_link_cfg)
    );

    // RX SKP remover and framing word aligner.
    logic        rst_skp = 1'b1;
    logic        rst_align = 1'b1;
    logic        skp_in_valid;
    logic [31:0] skp_in_data;
    logic [3:0]  skp_in_ctrl;
    wire         skp_out_valid;
    wire  [31:0] skp_out_data;
    wire  [3:0]  skp_out_ctrl;
    logic        al_in_valid;
    logic [31:0] al_in_data;
    logic [3:0]  al_in_ctrl;
    wire         al_out_valid;
    wire  [31:0] al_out_data;
    wire  [3:0]  al_out_ctrl;

    usb3_rx_skp_filter u_skp_filter (
        .clk       (clk125),
        .rst       (rst_skp),
        .in_valid  (skp_in_valid),
        .in_data   (skp_in_data),
        .in_ctrl   (skp_in_ctrl),
        .out_valid (skp_out_valid),
        .out_data  (skp_out_data),
        .out_ctrl  (skp_out_ctrl)
    );

    usb3_word_aligner #(
        .FRAMING (1'b1)
    ) u_frame_aligner (
        .clk       (clk125),
        .rst       (rst_align),
        .enable    (1'b1),
        .in_valid  (al_in_valid),
        .in_data   (al_in_data),
        .in_ctrl   (al_in_ctrl),
        .out_valid (al_out_valid),
        .out_data  (al_out_data),
        .out_ctrl  (al_out_ctrl)
    );

    task automatic reset_8b10b;
        begin
            @(negedge clk250);
            rst250 = 1'b1;
            enc_ce = 1'b0;
            dec_ce = 1'b0;
            repeat (4) @(posedge clk250);
            @(negedge clk250);
            rst250 = 1'b0;
        end
    endtask

    task automatic enc_pair(
        input  logic [15:0] d,
        input  logic [1:0]  c,
        output logic [19:0] code,
        output logic        rd
    );
        begin
            @(negedge clk250);
            enc_ce   = 1'b1;
            enc_data = d;
            enc_ctrl = c;
            @(negedge clk250);
            enc_ce   = 1'b0;
            @(posedge clk250);
            #1;
            code = enc_code;
            rd   = enc_rd;
        end
    endtask

    task automatic dec_pair(
        input logic [19:0] code,
        output logic [15:0] d,
        output logic [1:0]  c,
        output logic        err
    );
        begin
            @(negedge clk250);
            dec_ce   = 1'b1;
            dec_code = code;
            @(negedge clk250);
            dec_ce   = 1'b0;
            repeat (2) @(posedge clk250);
            #1;
            d   = dec_data;
            c   = dec_ctrl;
            err = dec_err;
        end
    endtask

    logic [19:0] enc_code_v;
    logic        enc_rd_v;
    logic [15:0] dec_data_v;
    logic [1:0]  dec_ctrl_v;
    logic        dec_err_v;
    integer      i;
    integer      ts_seen;
    integer      ts_det_seen;
    logic [31:0] words [0:7];
    logic [3:0]  ctrls [0:7];
    logic [31:0] exp_skp_data [0:3];
    integer      skp_idx;
    logic        al_ov;
    logic [31:0] al_od;
    logic [3:0]  al_oc;

    task automatic skp_word(input logic [31:0] d, input logic [3:0] c);
        begin
            @(negedge clk125);
            skp_in_valid = 1'b1;
            skp_in_data  = d;
            skp_in_ctrl  = c;
            @(posedge clk125);
            @(negedge clk125);
            skp_in_valid = 1'b0;
            @(posedge clk125);
            #1;
            if (skp_out_valid) begin
                if (skp_idx > 3 ||
                    skp_out_data !== exp_skp_data[skp_idx] ||
                    skp_out_ctrl !== 4'b0000)
                    fail("RX SKP remover output");
                skp_idx = skp_idx + 1;
            end
        end
    endtask

    task automatic align_word(
        input  logic [31:0] d,
        input  logic [3:0]  c,
        output logic        ov,
        output logic [31:0] od,
        output logic [3:0]  oc
    );
        begin
            @(negedge clk125);
            al_in_valid = 1'b1;
            al_in_data  = d;
            al_in_ctrl  = c;
            #1;
            ov = al_out_valid;
            od = al_out_data;
            oc = al_out_ctrl;
            @(posedge clk125);
            @(negedge clk125);
            al_in_valid = 1'b0;
        end
    endtask

    initial begin
        enc_ce = 1'b0; enc_data = 16'h0000; enc_ctrl = 2'b00;
        dec_ce = 1'b0; dec_code = 20'h00000;
        scr_clear = 1'b1; scr_ce = 1'b0;
        scr_data_in = 32'h0000_0000; scr_ctrl_in = 4'b0000;
        ts_start_ts1 = 1'b0; ts_ready = 1'b1;
        skp_in_valid = 1'b0; skp_in_data = 32'h0; skp_in_ctrl = 4'b0;
        al_in_valid = 1'b0; al_in_data = 32'h0; al_in_ctrl = 4'b0;
        lfps_rx_idle = 1'b1;
        lfps_rx_errors = 1'b0;

        // ------------------------------------------------------------------
        // CRC known-answer tests.
        // ------------------------------------------------------------------
        if (crc5_11(11'h2AA) !== 5'h16) fail("crc5 2AA");
        if (crc16_value(crc16_word(16'hFFFF, 32'h78563412)) !== 16'hF197)
            fail("crc16 12 34 56 78");
        if (crc32_value(crc32_4byte(32'hFFFF_FFFF, 32'h04030201)) !==
            32'hB63CFBCD)
            fail("crc32 01 02 03 04");

        // ------------------------------------------------------------------
        // 8b/10b known-answer tests.
        // ------------------------------------------------------------------
        reset_8b10b();
        enc_pair(16'h4A4A, 2'b00, enc_code_v, enc_rd_v);
        if (enc_code_v !== 20'hAAAAA || enc_rd_v !== 1'b0)
            fail("D10.2 pair code");

        reset_8b10b();
        enc_pair(16'hBCBC, 2'b11, enc_code_v, enc_rd_v);
        if (enc_code_v !== 20'hA0D7C || enc_rd_v !== 1'b0)
            fail("K28.5 pair code");

        reset_8b10b();
        dec_pair(20'hAAAAA, dec_data_v, dec_ctrl_v, dec_err_v);
        if (dec_data_v !== 16'h4A4A || dec_ctrl_v !== 2'b00 || dec_err_v !== 1'b0)
            fail("D10.2 decode");

        reset_8b10b();
        dec_pair(20'hA0D7C, dec_data_v, dec_ctrl_v, dec_err_v);
        if (dec_data_v !== 16'hBCBC || dec_ctrl_v !== 2'b11 || dec_err_v !== 1'b0)
            fail("K28.5 decode");

        reset_8b10b();
        dec_pair(20'h00000, dec_data_v, dec_ctrl_v, dec_err_v);
        if (dec_data_v !== 16'h9C9C || dec_ctrl_v !== 2'b11 || dec_err_v !== 1'b1)
            fail("invalid symbol substitution to K28.4");

        // ------------------------------------------------------------------
        // Scrambler / descrambler round-trip with COM and SKP.
        // ------------------------------------------------------------------
        @(negedge clk125);
        rst125 = 1'b1;
        scr_clear = 1'b1;
        scr_ce = 1'b0;
        repeat (4) @(posedge clk125);
        @(negedge clk125);
        rst125 = 1'b0;
        scr_clear = 1'b0;
        scr_ce = 1'b1;

        words[0] = 32'h1234_5678; ctrls[0] = 4'b0000;
        words[1] = 32'h9ABC_DEF0; ctrls[1] = 4'b0000;
        words[2] = 32'h0000_00BC; ctrls[2] = 4'b0001; // COM
        words[3] = 32'hDEAD_BEEF; ctrls[3] = 4'b0000;
        words[4] = 32'h0000_003C; ctrls[4] = 4'b0001; // SKP
        words[5] = 32'hA5A5_5A5A; ctrls[5] = 4'b0000;
        words[6] = 32'h0F0F_F0F0; ctrls[6] = 4'b0000;
        words[7] = 32'h1122_3344; ctrls[7] = 4'b0000;

        for (i = 0; i < 8; i = i + 1) begin
            @(negedge clk125);
            scr_data_in = words[i];
            scr_ctrl_in = ctrls[i];
            #1;
            if (dscr_data_out !== words[i] || dscr_ctrl_out !== ctrls[i])
                fail("scrambler round-trip");
            @(posedge clk125);
        end

        // ------------------------------------------------------------------
        // TS1 generator + detector (8 sets => one detection in 16 sets).
        // ------------------------------------------------------------------
        @(negedge clk125);
        rst_ts = 1'b1;
        ts_start_ts1 = 1'b0;
        repeat (4) @(posedge clk125);
        @(negedge clk125);
        rst_ts = 1'b0;
        ts_start_ts1 = 1'b1;
        @(negedge clk125);
        ts_start_ts1 = 1'b0;

        ts_seen = 0;
        ts_det_seen = 0;
        for (i = 0; i < 70; i = i + 1) begin
            if (ts_valid) ts_seen = ts_seen + 1;
            if (ts_detected) ts_det_seen = ts_det_seen + 1;
            @(negedge clk125);
        end
        if (ts_seen < 64) fail("TS1 generator did not emit 16 sets");
        if (ts_det_seen == 0) fail("TS1 detector did not detect 8 sets");

        // ------------------------------------------------------------------
        // RX SKP remover: SKP symbols at every position, including runs.
        // ------------------------------------------------------------------
        @(negedge clk125);
        rst_skp = 1'b1;
        rst_align = 1'b1;
        repeat (3) @(posedge clk125);
        @(negedge clk125);
        rst_skp = 1'b0;
        rst_align = 1'b0;
        exp_skp_data[0] = 32'h4433_2211;
        exp_skp_data[1] = 32'h8877_6655;
        exp_skp_data[2] = 32'hCCBB_AA99;
        exp_skp_data[3] = 32'h00FF_EEDD;
        skp_idx = 0;
        skp_word(32'h3322_113C, 4'b0001);
        skp_word(32'h6655_3C44, 4'b0010);
        skp_word(32'h3C3C_8877, 4'b1100);
        skp_word(32'hCCBB_AA99, 4'b0000);
        skp_word(32'h3C3C_3C3C, 4'b1111);
        skp_word(32'h00FF_EEDD, 4'b0000);
        if (skp_idx != 4) fail("RX SKP remover count");

        // ------------------------------------------------------------------
        // Framing word aligner: SHP at symbol 1 rotates the following word.
        // ------------------------------------------------------------------
        align_word(32'h1122_3344, 4'b0000, al_ov, al_od, al_oc);
        align_word(32'h0000_FB00, 4'b0010, al_ov, al_od, al_oc);
        align_word(32'hD4C3_B2A1, 4'b0000, al_ov, al_od, al_oc);
        if (!al_ov || al_oc !== 4'b0001 || al_od !== 32'hA100_00FB)
            fail("framing word aligner rotation");

        // ------------------------------------------------------------------
        // LFPS RX burst classification.
        // ------------------------------------------------------------------
        @(negedge clk125);
        lfps_rx_idle = 1'b0;
        @(posedge clk125);
        @(negedge clk125);
        lfps_rx_idle = 1'b1;
        @(posedge clk125);
        #1;
        if (!lfps_rx_ping) fail("LFPS Ping classification");
        @(posedge clk125);

        @(negedge clk125);
        lfps_rx_idle = 1'b0;
        repeat (5) @(posedge clk125);
        @(negedge clk125);
        lfps_rx_idle = 1'b1;
        @(posedge clk125);
        #1;
        if (!lfps_rx_polling) fail("LFPS Polling classification");
        @(posedge clk125);

        @(negedge clk125);
        lfps_rx_idle = 1'b0;
        repeat (2) @(posedge clk125);
        #1;
        if (!lfps_rx_u1) fail("LFPS U1 exit qualification");
        @(negedge clk125);
        lfps_rx_idle = 1'b1;
        @(posedge clk125);

        @(negedge clk125);
        lfps_rx_idle = 1'b0;
        repeat (4) @(posedge clk125);
        #1;
        if (!lfps_rx_u2) fail("LFPS U2 exit qualification");
        @(negedge clk125);
        lfps_rx_idle = 1'b1;
        @(posedge clk125);

        @(negedge clk125);
        lfps_rx_idle = 1'b0;
        lfps_rx_errors = 1'b1;
        repeat (6) @(posedge clk125);
        #1;
        if (!lfps_rx_reset) fail("LFPS Warm Reset detection");
        @(negedge clk125);
        lfps_rx_idle = 1'b1;
        lfps_rx_errors = 1'b0;
        @(posedge clk125);
        @(posedge clk125);
        #1;
        if (lfps_rx_reset) fail("LFPS Warm Reset release");

        if (errors == 0)
            $display("UNITS PASS");
        else
            $display("UNITS FAIL errors=%0d", errors);
        $finish;
    end

endmodule
