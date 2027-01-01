//==============================================================================
// Testbench  : tb_usb3_ltssm
// Description: LTSSM-level test for the simplified low-power states.
//              Trains to U0 by driving the LFPS and training-sequence status
//              inputs, then checks:
//                - LGO+LPMA/PM_ENTRY -> U1/U2/U3
//                - U1/U2/U3 host exit LFPS handshake and remote wakeup
//                - U1->U2 inactivity timeout and exit failure timeout
//                - TS2 Reset -> HotReset, TS2 Loopback -> Loopback
//                - Polling.LFPS timeout -> Compliance
//==============================================================================
`timescale 1ns / 1ps

module tb_usb3_ltssm;
    logic clk = 1'b0;
    always #4 clk = ~clk;

    logic rst;
    logic [15:0] lfps_tx_count;
    logic lfps_rx_polling;
    logic lfps_tx_burst;
    logic ts_active;
    logic ts_tx_done;
    logic ts_rx_ts1;
    logic ts_rx_ts1_inv;
    logic ts_rx_ts2;
    logic [7:0] ts_rx_ts2_link_cfg;
    logic idle_handshake_done;
    logic phy_ready;
    logic directed_recovery;
    logic link_activity;
    logic lgo_u1, lgo_u2, lgo_u3;
    logic lpma;
    logic lfps_rx_u1_exit, lfps_rx_u2_exit;
    logic lfps_rx_ping;
    logic lfps_rx_reset;
    logic tx_pending;
    logic [7:0] u2_timeout;
    logic directed_loopback, loopback_capable;
    logic remote_wakeup_req;

    wire lfps_tx_polling;
    wire lfps_tx_exit;
    wire [15:0] compliance_ping_count;
    wire ts_tx_tseq;
    wire ts_abort;
    wire ts_start_tseq, ts_start_ts1, ts_start_ts2;
    wire ts_tx_ts2_reset, ts_tx_ts2_loopback, ts_tx_ts2_scrambling;
    wire idle_handshake;
    wire tx_ready, rx_ready;
    wire u0, recovery, polling_idle, ess_inactive;
    wire hot_reset, loopback, compliance;
    wire u1, u2, u3, link_reset;
    wire [4:0] state;
    wire rx_polarity;
    wire warm_reset;

    integer errors;

    localparam logic [4:0] ST_POLL_ENTRY = 5'd0;
    localparam logic [4:0] ST_U0         = 5'd6;
    localparam logic [4:0] ST_REC_ACTIVE = 5'd7;
    localparam logic [4:0] ST_REC_CONFIG = 5'd8;
    localparam logic [4:0] ST_REC_IDLE   = 5'd9;
    localparam logic [4:0] ST_U1         = 5'd11;
    localparam logic [4:0] ST_U2         = 5'd12;
    localparam logic [4:0] ST_U3         = 5'd13;
    localparam logic [4:0] ST_HOT_RESET_ACTIVE = 5'd14;
    localparam logic [4:0] ST_HOT_RESET_EXIT   = 5'd15;
    localparam logic [4:0] ST_LOOPBACK    = 5'd16;
    localparam logic [4:0] ST_WARM_RESET  = 5'd18;
    localparam logic [4:0] ST_COMPLIANCE  = 5'd17;

    usb3_ltssm #(
        .SYS_CLK_HZ  (125_000_000),
        .TIMER_SCALE (1250)
    ) u_dut (
        .clk                (clk),
        .rst                (rst),
        .lfps_tx_count      (lfps_tx_count),
        .lfps_rx_polling    (lfps_rx_polling),
        .lfps_rx_u1_exit    (lfps_rx_u1_exit),
        .lfps_rx_u2_exit    (lfps_rx_u2_exit),
        .rx_idle            (1'b1),
        .lfps_rx_ping       (lfps_rx_ping),
        .lfps_rx_reset      (lfps_rx_reset),
        .lfps_tx_burst      (lfps_tx_burst),
        .ts_active          (ts_active),
        .ts_tx_done         (ts_tx_done),
        .ts_rx_ts1          (ts_rx_ts1),
        .ts_rx_ts1_inv      (ts_rx_ts1_inv),
        .ts_rx_ts2          (ts_rx_ts2),
        .ts_rx_ts2_link_cfg (ts_rx_ts2_link_cfg),
        .idle_handshake_done(idle_handshake_done),
        .phy_ready          (phy_ready),
        .ssp_done           (1'b0),
        .ssp_fallback       (1'b0),
        .ssp_fail           (1'b0),
        .ssp_gen2           (1'b0),
        .directed_recovery  (directed_recovery),
        .link_activity      (link_activity),
        .lgo_u1             (lgo_u1),
        .lgo_u2             (lgo_u2),
        .lgo_u3             (lgo_u3),
        .lpma               (lpma),
        .tx_pending         (tx_pending),
        .u2_timeout         (u2_timeout),
        .directed_loopback  (directed_loopback),
        .loopback_capable   (loopback_capable),
        .remote_wakeup_req  (remote_wakeup_req),
        .lfps_tx_polling    (lfps_tx_polling),
        .lfps_tx_exit       (lfps_tx_exit),
        .lfps_tx_idle       (),
        .serdes_rx_align    (),
        .ts_tx_tseq         (ts_tx_tseq),
        .ts_abort           (ts_abort),
        .ts_start_tseq      (ts_start_tseq),
        .ts_start_ts1       (ts_start_ts1),
        .ts_start_ts2       (ts_start_ts2),
        .ts_tx_ts2_reset    (ts_tx_ts2_reset),
        .ts_tx_ts2_loopback (ts_tx_ts2_loopback),
        .ts_tx_ts2_scrambling(ts_tx_ts2_scrambling),
        .idle_handshake     (idle_handshake),
        .tx_ready           (tx_ready),
        .rx_ready           (rx_ready),
        .u0                 (u0),
        .recovery           (recovery),
        .polling_idle       (polling_idle),
        .ess_inactive       (ess_inactive),
        .hot_reset          (hot_reset),
        .loopback           (loopback),
        .compliance         (compliance),
        .compliance_ping_count(compliance_ping_count),
        .u1                 (u1),
        .u2                 (u2),
        .u3                 (u3),
        .link_reset         (link_reset),
        .ssp_polling        (),
        .gen2_active        (),
        .rx_keep            (),
        .state              (state)
        ,.rx_polarity       (rx_polarity)
        ,.warm_reset        (warm_reset)
    );

    task automatic check(input logic condition, input string message);
        begin
            if (!condition) begin
                errors = errors + 1;
                $display("[FAIL] %s", message);
            end
        end
    endtask

    task automatic clear_inputs;
        begin
            lfps_tx_count = 16'd0;
            lfps_rx_polling = 1'b0;
            lfps_tx_burst = 1'b0;
            ts_active = 1'b0;
            ts_tx_done = 1'b0;
            ts_rx_ts1 = 1'b0;
            ts_rx_ts1_inv = 1'b0;
            ts_rx_ts2 = 1'b0;
            ts_rx_ts2_link_cfg = 8'h00;
            idle_handshake_done = 1'b0;
            phy_ready = 1'b0;
            directed_recovery = 1'b0;
            link_activity = 1'b0;
            lgo_u1 = 1'b0;
            lgo_u2 = 1'b0;
            lgo_u3 = 1'b0;
            lpma = 1'b0;
            lfps_rx_u1_exit = 1'b0;
            lfps_rx_u2_exit = 1'b0;
            lfps_rx_ping = 1'b0;
            lfps_rx_reset = 1'b0;
            tx_pending = 1'b0;
            u2_timeout = 8'd0;
            directed_loopback = 1'b0;
            loopback_capable = 1'b0;
            remote_wakeup_req = 1'b0;
        end
    endtask

    task automatic train_to_u0;
        begin
            clear_inputs();
            rst = 1'b1;
            repeat (3) @(posedge clk);
            rst = 1'b0;
            phy_ready = 1'b1;
            @(posedge clk);

            // Polling.LFPS: host LFPS then 16 + 4 TX bursts.
            lfps_rx_polling = 1'b1;
            @(posedge clk);
            lfps_rx_polling = 1'b0;
            lfps_tx_count = 16'd16;
            @(posedge clk);
            lfps_tx_count = 16'd20;
            repeat (4) @(posedge clk);

            // Polling.RxEQ -> Polling.Active.
            ts_tx_done = 1'b1;
            @(posedge clk);
            ts_tx_done = 1'b0;
            @(posedge clk);

            // Polling.Active: TS1 seen.
            ts_rx_ts1 = 1'b1;
            ts_tx_done = 1'b1;
            @(posedge clk);
            ts_rx_ts1 = 1'b0;
            ts_tx_done = 1'b0;
            @(posedge clk);

            // Polling.Configuration: TS2 seen, then a second TS2 burst.
            ts_rx_ts2 = 1'b1;
            ts_tx_done = 1'b1;
            @(posedge clk);
            ts_rx_ts2 = 1'b0;
            ts_tx_done = 1'b0;
            @(posedge clk);
            ts_rx_ts2 = 1'b1;
            ts_tx_done = 1'b1;
            @(posedge clk);
            ts_rx_ts2 = 1'b0;
            ts_tx_done = 1'b0;
            @(posedge clk);

            // Polling.Idle handshake.
            idle_handshake_done = 1'b1;
            @(posedge clk);
            idle_handshake_done = 1'b0;
            @(posedge clk);
        end
    endtask

    task automatic pulse_lgo(input integer kind);
        begin
            if (kind == 1) lgo_u1 = 1'b1;
            else if (kind == 2) lgo_u2 = 1'b1;
            else lgo_u3 = 1'b1;
            @(posedge clk);
            lgo_u1 = 1'b0;
            lgo_u2 = 1'b0;
            lgo_u3 = 1'b0;
            @(posedge clk);
        end
    endtask

    task automatic pulse_lpma;
        begin
            lpma = 1'b1;
            @(posedge clk);
            lpma = 1'b0;
            @(posedge clk);
        end
    endtask

    task automatic host_u1_exit;
        begin
            lfps_rx_u1_exit = 1'b1;
            repeat (5) @(posedge clk);
            lfps_rx_u1_exit = 1'b0;
            repeat (10) @(posedge clk);
        end
    endtask

    task automatic host_u2u3_exit;
        begin
            lfps_rx_u2_exit = 1'b1;
            repeat (5) @(posedge clk);
            lfps_rx_u2_exit = 1'b0;
            repeat (110) @(posedge clk);
        end
    endtask

    task automatic partner_u2u3_exit;
        begin
            lfps_rx_u2_exit = 1'b1;
            repeat (5) @(posedge clk);
            lfps_rx_u2_exit = 1'b0;
        end
    endtask

    task automatic host_lfps_exit;
        begin
            lfps_rx_polling = 1'b1;
            @(posedge clk);
            lfps_rx_polling = 1'b0;
            @(posedge clk);
        end
    endtask

    initial begin
        errors = 0;
        clear_inputs();
        rst = 1'b1;

        // U1 entry and host LFPS exit.
        train_to_u0();
        check((state == ST_U0) && u0, "training reaches U0");
        pulse_lgo(1);
        pulse_lpma();
        check((state == ST_U1) && u1, "LGO_U1 enters U1");
        host_u1_exit();
        check((state == ST_REC_ACTIVE) && recovery, "U1 host LFPS exit to Recovery");

        // U2 Inactivity Timeout: U1 -> U2 directly without LPMA/U2 entry.
        train_to_u0();
        u2_timeout = 8'd4;
        pulse_lgo(1);
        pulse_lpma();
        check((state == ST_U1) && u1, "U1 timeout test enters U1");
        // At TIMER_SCALE=1250, T_256US = 25 cycles -> 4 * 26 = 104 cycles.
        repeat (115) @(posedge clk);
        check((state == ST_U2) && u2,
              "U1 transitions to U2 on inactivity timeout");
        u2_timeout = 8'd0;

        // U2 entry and remote wakeup.
        train_to_u0();
        check((state == ST_U0) && u0, "U2 test training reaches U0");
        pulse_lgo(2);
        repeat (5) @(posedge clk);
        check((state == ST_U2) && u2, "LGO_U2 enters U2 on PM_ENTRY");
        remote_wakeup_req = 1'b1;
        repeat (2) @(posedge clk);
        check(lfps_tx_exit, "U2 remote wakeup drives LFPS");
        lfps_rx_u2_exit = 1'b1;
        repeat (20) @(posedge clk);
        lfps_rx_u2_exit = 1'b0;
        check((state == ST_REC_ACTIVE) && recovery, "U2 remote wakeup to Recovery");
        remote_wakeup_req = 1'b0;

        // U3 entry and remote wakeup.
        train_to_u0();
        check((state == ST_U0) && u0, "U3 test training reaches U0");
        pulse_lgo(3);
        pulse_lpma();
        check((state == ST_U3) && u3, "LGO_U3 enters U3");
        remote_wakeup_req = 1'b1;
        repeat (2) @(posedge clk);
        check(lfps_tx_exit, "U3 remote wakeup drives LFPS");
        lfps_rx_u2_exit = 1'b1;
        repeat (120) @(posedge clk);
        lfps_rx_u2_exit = 1'b0;
        check((state == ST_REC_ACTIVE) && recovery, "U3 remote wakeup to Recovery");
        remote_wakeup_req = 1'b0;

        // U3 wakeup timeout stays in U3 and retries after tU3WakeupRetryDelay.
        train_to_u0();
        pulse_lgo(3);
        pulse_lpma();
        check((state == ST_U3) && u3, "U3 retry test enters U3");
        remote_wakeup_req = 1'b1;
        repeat (5) @(posedge clk);
        check(lfps_tx_exit, "U3 wakeup retry test starts LFPS");
        repeat (1050) @(posedge clk);
        check((state == ST_U3) && u3,
              "U3 wakeup timeout stays in U3");
        repeat (10100) @(posedge clk);
        check(lfps_tx_exit, "U3 wakeup retries after 100 ms");
        lfps_rx_u2_exit = 1'b1;
        repeat (120) @(posedge clk);
        lfps_rx_u2_exit = 1'b0;
        check((state == ST_REC_ACTIVE) && recovery,
              "U3 wakeup retry succeeds");
        remote_wakeup_req = 1'b0;
        // U3 host wakeup LFPS exits to Recovery.
        train_to_u0();
        check((state == ST_U0) && u0, "U3 exit test training reaches U0");
        pulse_lgo(3);
        pulse_lpma();
        check((state == ST_U3) && u3, "LGO_U3 enters U3 for host exit");
        host_u2u3_exit();
        check((state == ST_REC_ACTIVE) && recovery,
              "U3 host LFPS exit to Recovery");

        // U2 host exit and U1 self-initiated exit.
        train_to_u0();
        pulse_lgo(2);
        repeat (5) @(posedge clk);
        check((state == ST_U2) && u2, "U2 host-exit test enters U2");
        host_u2u3_exit();
        check((state == ST_REC_ACTIVE) && recovery,
              "U2 host LFPS exit to Recovery");

        train_to_u0();
        pulse_lgo(1);
        pulse_lpma();
        check((state == ST_U1) && u1, "U1 pending-traffic test enters U1");
        tx_pending = 1'b1;
        repeat (3) @(posedge clk);
        check(lfps_tx_exit, "U1 pending traffic starts exit LFPS");
        lfps_rx_u1_exit = 1'b1;
        repeat (10) @(posedge clk);
        lfps_rx_u1_exit = 1'b0;
        tx_pending = 1'b0;
        check((state == ST_REC_ACTIVE) && recovery,
              "U1 pending traffic exit to Recovery");

        // No partner response: U1 exit fails after tNoLFPSResponseTimeout.
        train_to_u0();
        pulse_lgo(1);
        pulse_lpma();
        tx_pending = 1'b1;
        repeat (3) @(posedge clk);
        check(lfps_tx_exit, "U1 failed-exit test sends LFPS");
        repeat (230) @(posedge clk);
        check((state == 5'd10) && ess_inactive,
              "U1 exit timeout to eSS.Inactive");
        tx_pending = 1'b0;

        // Hot Reset from U0 via TS2 Reset.
        train_to_u0();
        check((state == ST_U0) && u0, "Hot Reset test training reaches U0");
        ts_rx_ts2 = 1'b1;
        ts_rx_ts2_link_cfg = 8'h01;
        @(posedge clk);
        ts_rx_ts2 = 1'b0;
        ts_rx_ts2_link_cfg = 8'h00;
        @(posedge clk);
        check((state == ST_HOT_RESET_ACTIVE) && hot_reset,
              "TS2 Reset enters HotReset.Active");
        check(ts_tx_ts2_reset, "HotReset.Active transmits TS2 Reset");
        repeat (20) @(posedge clk);
        check(!ts_tx_ts2_reset, "HotReset.Active clears own TS2 Reset");
        ts_rx_ts2 = 1'b1;
        ts_rx_ts2_link_cfg = 8'h00;
        @(posedge clk);
        ts_rx_ts2 = 1'b0;
        @(posedge clk);
        ts_tx_done = 1'b1;
        @(posedge clk);
        ts_tx_done = 1'b0;
        @(posedge clk);
        check(state == ST_HOT_RESET_ACTIVE,
              "HotReset.Active sends full cleared TS2 burst");
        ts_tx_done = 1'b1;
        @(posedge clk);
        ts_tx_done = 1'b0;
        @(posedge clk);
        check(state == ST_HOT_RESET_EXIT, "HotReset.Active goes to HotReset.Exit");
        idle_handshake_done = 1'b1;
        @(posedge clk);
        idle_handshake_done = 1'b0;
        @(posedge clk);
        check((state == ST_U0) && u0, "HotReset.Exit returns to U0");

        // Loopback slave entry from TS2 Loopback and LFPS exit.
        train_to_u0();
        check((state == ST_U0) && u0, "Loopback test training reaches U0");
        ts_rx_ts2 = 1'b1;
        ts_rx_ts2_link_cfg = 8'h04;
        @(posedge clk);
        ts_rx_ts2 = 1'b0;
        ts_rx_ts2_link_cfg = 8'h00;
        @(posedge clk);
        check((state == ST_LOOPBACK) && loopback,
              "TS2 Loopback enters Loopback");
        host_lfps_exit();
        check(state == ST_POLL_ENTRY, "Loopback LFPS exit to Polling.Entry");

        // Loopback slave exit on the master's U2/Loopback exit burst.
        train_to_u0();
        ts_rx_ts2 = 1'b1;
        ts_rx_ts2_link_cfg = 8'h04;
        @(posedge clk);
        ts_rx_ts2 = 1'b0;
        ts_rx_ts2_link_cfg = 8'h00;
        @(posedge clk);
        check((state == ST_LOOPBACK) && loopback,
              "Loopback slave re-enters Loopback");
        phy_ready = 1'b0;
        lfps_rx_u2_exit = 1'b1;
        repeat (5) @(posedge clk);
        lfps_rx_u2_exit = 1'b0;
        repeat (20) @(posedge clk);
        check(state == ST_POLL_ENTRY,
              "Loopback slave exit handshake to Polling.Entry");

        // Directed Loopback master: U0 -> Recovery (TS2 Loopback) -> Loopback,
        // then directed exit via a U2/Loopback LFPS handshake.
        train_to_u0();
        check((state == ST_U0) && u0, "Directed Loopback test starts in U0");
        directed_loopback = 1'b1;
        loopback_capable = 1'b1;
        @(posedge clk);
        @(posedge clk);
        check(state == ST_REC_ACTIVE,
              "Directed Loopback enters Recovery");
        ts_rx_ts1 = 1'b1;
        ts_tx_done = 1'b1;
        @(posedge clk);
        ts_rx_ts1 = 1'b0;
        ts_tx_done = 1'b0;
        @(posedge clk);
        check(state == ST_REC_CONFIG,
              "Directed Loopback reaches Recovery.Config");
        check(ts_tx_ts2_loopback,
              "Loopback master sets TS2 Loopback in Recovery.Config");
        ts_rx_ts2 = 1'b1;
        ts_tx_done = 1'b1;
        @(posedge clk);
        ts_rx_ts2 = 1'b0;
        ts_tx_done = 1'b0;
        @(posedge clk);
        ts_tx_done = 1'b1;
        @(posedge clk);
        ts_tx_done = 1'b0;
        @(posedge clk);
        check(state == ST_REC_IDLE,
              "Directed Loopback reaches Recovery.Idle");
        @(posedge clk);
        check((state == ST_LOOPBACK) && loopback,
              "Directed Loopback enters Loopback master");
        phy_ready = 1'b0;
        directed_loopback = 1'b0;
        @(posedge clk);
        repeat (3) @(posedge clk);
        check(lfps_tx_exit, "Loopback master exit starts LFPS");
        lfps_rx_u2_exit = 1'b1;
        repeat (20) @(posedge clk);
        lfps_rx_u2_exit = 1'b0;
        check(state == ST_POLL_ENTRY,
              "Loopback master exit handshake to Polling.Entry");

        // Compliance entry on Polling.LFPS timeout with no previous handshake.
        clear_inputs();
        rst = 1'b1;
        repeat (3) @(posedge clk);
        rst = 1'b0;
        phy_ready = 1'b1;
        @(posedge clk);
        repeat (36050) @(posedge clk);
        check((state == ST_COMPLIANCE) && compliance,
              "Polling.LFPS timeout enters Compliance");
        lfps_rx_ping = 1'b1;
        @(posedge clk);
        lfps_rx_ping = 1'b0;
        @(posedge clk);
        check(compliance_ping_count == 16'd1,
              "Compliance counts Ping.LFPS");
        phy_ready = 1'b0;
        lfps_rx_reset = 1'b1;
        repeat (3) @(posedge clk);
        check((state == ST_WARM_RESET) && warm_reset,
              "Warm Reset LFPS enters WarmReset");
        check(lfps_tx_exit, "WarmReset responder transmits LFPS");
        lfps_rx_reset = 1'b0;
        repeat (3) @(posedge clk);
        check(state == ST_POLL_ENTRY,
              "Warm Reset exit to Polling.Entry");

        // Inverted TS1 in Polling.Active flips the RX polarity.
        clear_inputs();
        rst = 1'b1;
        repeat (3) @(posedge clk);
        rst = 1'b0;
        phy_ready = 1'b1;
        @(posedge clk);
        lfps_rx_polling = 1'b1;
        @(posedge clk);
        lfps_rx_polling = 1'b0;
        lfps_tx_count = 16'd16;
        @(posedge clk);
        lfps_tx_count = 16'd20;
        repeat (4) @(posedge clk);
        ts_tx_done = 1'b1;
        @(posedge clk);
        ts_tx_done = 1'b0;
        @(posedge clk);
        ts_rx_ts1_inv = 1'b1;
        ts_tx_done = 1'b1;
        @(posedge clk);
        ts_rx_ts1_inv = 1'b0;
        ts_tx_done = 1'b0;
        @(posedge clk);
        check(rx_polarity == 1'b1,
              "inverted TS1 flips RX polarity");

        if (errors == 0) begin
            $display("LTSSM PASS");
        end else begin
            $display("LTSSM FAIL errors=%0d", errors);
        end
        $finish;
    end
endmodule
