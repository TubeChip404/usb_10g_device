//==============================================================================
// ILA/VIO debug probes. Not included in the production build.
//==============================================================================
`default_nettype none

module usb3_ila_sys (
    input  wire        clk,
    input  wire [4:0]  ltssm_state,
    input  wire [63:0] dbg_phy,
    input  wire [63:0] dbg_top,
    input  wire [31:0] dbg_stat,
    output wire [31:0] dbg_ctrl
);
    ila_sys u_ila_sys (
        .clk    (clk),
        .probe0 (ltssm_state),
        .probe1 (dbg_phy),
        .probe2 (dbg_top)
    );

    // A 125 MHz ILA only covers 65.5 us. Preserve the LTSSM transition
    // history across link resets, including failures which last milliseconds.
    // Read pages with dbg_ctrl = page << 28 (no DRP strobe or GT controls).
    // Page 0 retains the original live status. F clears the history only.
    reg [4:0] prev_state = 0;
    reg [59:0] history = 0, frozen = 0;
    reg [7:0] flags = 0, frozen_flags = 0;
    reg [7:0] n_rec = 0, n_reset = 0, n_u3 = 0, n_cfg = 0;
    reg [7:0] local_rec = 0, peer_rec = 0, other_rec = 0, loss = 0;
    reg armed = 0, cfg_d = 0, lock_d = 0, local_d = 0, ts1_d = 0;
    wire [3:0] page = (dbg_ctrl[27:0] == 0) ? dbg_ctrl[31:28] : 4'd0;
    wire [59:0] transitions = {history[54:0], ltssm_state};
    wire [7:0] events = {dbg_top[1], !dbg_phy[0], !dbg_phy[1], dbg_phy[12],
                         dbg_top[10], dbg_top[7], dbg_phy[20],
                         dbg_top[4] && dbg_top[8] && !dbg_phy[10]};
    always @(posedge clk) begin
        prev_state <= ltssm_state;
        cfg_d <= dbg_top[5];
        lock_d <= dbg_phy[10];
        local_d <= dbg_top[7];
        ts1_d <= dbg_phy[20];
        if (page == 15) begin
            history <= {55'd0, ltssm_state}; frozen <= 0;
            flags <= 0; frozen_flags <= 0; armed <= dbg_top[5];
            n_rec <= 0; n_reset <= 0; n_u3 <= 0; n_cfg <= 0;
            local_rec <= 0; peer_rec <= 0; other_rec <= 0; loss <= 0;
        end else begin
            if (ltssm_state != prev_state) history <= transitions;
            if (dbg_top[5] && !cfg_d) begin
                armed <= 1; flags <= 0;
                if (!(&n_cfg)) n_cfg <= n_cfg + 1'b1;
            end
            if (armed) begin
                flags <= flags | events;
                if (lock_d && events[0] && !(&loss)) loss <= loss + 1'b1;
                if (ltssm_state != prev_state && ltssm_state == 13 && !(&n_u3))
                    n_u3 <= n_u3 + 1'b1;
                if (ltssm_state != prev_state && ltssm_state == 7) begin
                    if (!(&n_rec)) n_rec <= n_rec + 1'b1;
                    if (local_d) begin
                        if (!(&local_rec)) local_rec <= local_rec + 1'b1;
                    end else if (ts1_d) begin
                        if (!(&peer_rec)) peer_rec <= peer_rec + 1'b1;
                    end else if (!(&other_rec)) other_rec <= other_rec + 1'b1;
                end
                if (dbg_top[2] || dbg_top[1]) begin
                    armed <= 0;
                    if (!(&n_reset)) n_reset <= n_reset + 1'b1;
                    if (n_reset == 0) begin
                        frozen <= (ltssm_state != prev_state) ? transitions : history;
                        frozen_flags <= flags | events;
                    end
                end
            end
        end
    end
    reg [31:0] monitor_stat;
    always @* begin
        case (page)
            1: monitor_stat = {n_cfg, n_u3, n_reset, n_rec};
            2: monitor_stat = {local_rec, peer_rec, other_rec, loss};
            3: monitor_stat = frozen[31:0];
            4: monitor_stat = {4'd0, frozen[59:32]};
            5: monitor_stat = {frozen_flags, flags, dbg_top[15:0]};
            6: monitor_stat = history[31:0];
            7: monitor_stat = {4'd0, history[59:32]};
            8: monitor_stat = {dbg_phy[47:32], dbg_phy[15:0]};
            default: monitor_stat = dbg_stat;
        endcase
    end
    vio_ctrl u_vio_ctrl (
        .clk        (clk),
        .probe_in0  (monitor_stat),
        .probe_out0 (dbg_ctrl)
    );
endmodule

module usb3_ila_rx (
    input  wire        clk,
    input  wire [19:0] rx_code,
    input  wire [16:0] rx_flags,
    input  wire [35:0] rx_word
);
    ila_rx u_ila_rx (
        .clk    (clk),
        .probe0 (rx_code),
        .probe1 (rx_flags),
        .probe2 (rx_word)
    );
endmodule

`default_nettype wire
