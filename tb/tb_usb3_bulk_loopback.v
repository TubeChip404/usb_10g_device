`timescale 1ns / 1ps

//==============================================================================
// Testbench : tb_usb3_bulk_loopback
// Purpose   : Self-checking FIFO/stream test for usb3_bulk_loopback. Covers
//             reset, continuous traffic, full-FIFO back-pressure, random ready
//             jitter, packet boundaries, output stability and data ordering.
//==============================================================================
module tb_usb3_bulk_loopback;

    localparam integer DATA_WIDTH = 32;
    localparam integer KEEP_WIDTH = 4;
    localparam integer FIFO_DEPTH = 64;
    localparam integer WORD_WIDTH = DATA_WIDTH + KEEP_WIDTH + 1;

    reg                   clk;
    reg                   rst;
    reg                   s_axis_tvalid;
    wire                  s_axis_tready;
    reg  [DATA_WIDTH-1:0] s_axis_tdata;
    reg  [KEEP_WIDTH-1:0] s_axis_tkeep;
    reg                   s_axis_tlast;
    wire                  m_axis_tvalid;
    reg                   m_axis_tready;
    wire [DATA_WIDTH-1:0] m_axis_tdata;
    wire [KEEP_WIDTH-1:0] m_axis_tkeep;
    wire                  m_axis_tlast;

    integer err_cnt;
    integer i;
    integer rnd;
    integer q_head;
    integer q_tail;
    integer q_count;
    reg [WORD_WIDTH-1:0] q_mem [0:131071];
    reg [WORD_WIDTH-1:0] out_word;
    reg                  stall_active;
    reg [WORD_WIDTH-1:0] stall_word;
    reg                  input_stalled;

    usb3_bulk_loopback #(
        .DATA_WIDTH (DATA_WIDTH),
        .KEEP_WIDTH (KEEP_WIDTH),
        .FIFO_DEPTH (FIFO_DEPTH)
    ) dut (
        .clk           (clk),
        .rst           (rst),
        .s_axis_tvalid (s_axis_tvalid),
        .s_axis_tready (s_axis_tready),
        .s_axis_tdata  (s_axis_tdata),
        .s_axis_tkeep  (s_axis_tkeep),
        .s_axis_tlast  (s_axis_tlast),
        .m_axis_tvalid (m_axis_tvalid),
        .m_axis_tready (m_axis_tready),
        .m_axis_tdata  (m_axis_tdata),
        .m_axis_tkeep  (m_axis_tkeep),
        .m_axis_tlast  (m_axis_tlast)
    );

    always #4 clk = ~clk;

    function [31:0] lfsr_next;
        input [31:0] seed;
        begin
            lfsr_next = {seed[30:0], seed[31] ^ seed[21] ^ seed[1] ^ seed[0]};
        end
    endfunction

    task fail;
        input [8*80-1:0] msg;
        begin
            err_cnt = err_cnt + 1;
            if (err_cnt <= 20) begin
                $display("[ERROR] %0t: %0s", $time, msg);
            end
        end
    endtask

    // Reference scoreboard, protocol checks and output stability checks.
    always @(posedge clk) begin
        if (rst) begin
            q_head       = 0;
            q_tail       = 0;
            q_count      = 0;
            stall_active <= 1'b0;
            stall_word   <= {WORD_WIDTH{1'b0}};
            input_stalled <= 1'b0;
        end else begin
            out_word = {m_axis_tlast, m_axis_tkeep, m_axis_tdata};

            // An output that was stalled must remain valid and unchanged.
            if (stall_active) begin
                if (m_axis_tvalid !== 1'b1) begin
                    fail("m_axis_tvalid dropped while stalled");
                end
                if (out_word !== stall_word) begin
                    fail("m_axis data/keep/last changed while stalled");
                end
            end

            // Occupancy and handshake checks.
            if (s_axis_tready !== (q_count < FIFO_DEPTH)) begin
                fail("s_axis_tready does not match reference occupancy");
            end
            if (m_axis_tvalid !== (q_count != 0)) begin
                fail("m_axis_tvalid does not match reference occupancy");
            end

            // Any valid output word must equal the oldest accepted word.
            if (m_axis_tvalid) begin
                if (out_word !== q_mem[q_head]) begin
                    fail("output word order/content mismatch");
                end
            end

            // Accept a new input word.
            if (s_axis_tvalid && s_axis_tready) begin
                if (q_count >= FIFO_DEPTH) begin
                    fail("accepted a word while reference FIFO was full");
                end
                q_mem[q_tail] = {s_axis_tlast, s_axis_tkeep, s_axis_tdata};
                q_tail = q_tail + 1;
                q_count = q_count + 1;
            end

            // Consume an output word.
            if (m_axis_tvalid && m_axis_tready) begin
                if (q_count == 0) begin
                    fail("consumed a word while reference FIFO was empty");
                end
                q_head = q_head + 1;
                q_count = q_count - 1;
            end

            if (q_count > FIFO_DEPTH) begin
                fail("reference occupancy exceeded FIFO depth");
            end

            if (m_axis_tvalid && !m_axis_tready) begin
                stall_active <= 1'b1;
                stall_word   <= out_word;
            end else begin
                stall_active <= 1'b0;
            end

            // Remember whether the upstream transfer was stalled at this edge.
            input_stalled <= s_axis_tvalid && !s_axis_tready;
        end
    end

    initial begin
        clk            = 1'b0;
        rst            = 1'b1;
        s_axis_tvalid  = 1'b0;
        s_axis_tdata   = 32'd0;
        s_axis_tkeep   = 4'hF;
        s_axis_tlast   = 1'b0;
        m_axis_tready  = 1'b0;
        err_cnt        = 0;
        q_head         = 0;
        q_tail         = 0;
        q_count        = 0;
        stall_active   = 1'b0;

        // Reset and initial state.
        repeat (5) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        @(negedge clk);
        if (s_axis_tready !== 1'b1) fail("s_axis_tready not high after reset");
        if (m_axis_tvalid !== 1'b0) fail("m_axis_tvalid not low after reset");

        // Empty -> one word, then replace the head on each transfer.
        m_axis_tready = 1'b1;
        s_axis_tvalid = 1'b1;
        for (i = 0; i < 128; i = i + 1) begin
            s_axis_tdata = i;
            s_axis_tlast = i[0];
            s_axis_tkeep = i[0] ? 4'h3 : 4'hf;
            @(negedge clk);
            if (i == 0) $display("FIFO first beat valid after one clock: %b", m_axis_tvalid);
        end
        s_axis_tvalid = 1'b0;
        @(negedge clk);
        if (q_count != 0) fail("128 transfers took more than 129 clocks");

        // Reset with both a stalled head and buffered RAM words.
        m_axis_tready = 1'b0;
        s_axis_tvalid = 1'b1;
        repeat (8) @(negedge clk);
        rst = 1'b1;
        s_axis_tvalid = 1'b0;
        @(negedge clk);
        rst = 1'b0;

        // Fill the FIFO while holding the output stalled.
        m_axis_tready = 1'b0;
        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
            s_axis_tvalid = 1'b1;
            s_axis_tdata  = 32'h1000_0000 + i;
            s_axis_tkeep  = 4'hF;
            s_axis_tlast  = ((i % 5) == 4);
            @(negedge clk);
        end
        s_axis_tvalid = 1'b0;
        @(negedge clk);
        if (q_count !== FIFO_DEPTH) fail("FIFO did not fill to requested depth");
        if (s_axis_tready !== 1'b0) fail("s_axis_tready did not de-assert when full");

        // Random traffic with long stalled-output intervals and back-pressure.
        rnd = 32'h1ACE_BE0F;
        for (i = 0; i < 20000; i = i + 1) begin
            rnd = lfsr_next(rnd);

            if ((i < 80) || ((i % 257) < 64)) begin
                // Force occasional full-FIFO stalls.
                m_axis_tready = 1'b0;
            end else begin
                m_axis_tready = rnd[4];
            end

            // Obey AXIS: keep the input unchanged while it is stalled.
            if (!input_stalled) begin
                if ((i % 1000) < 32) begin
                    s_axis_tvalid = 1'b0;
                end else begin
                    s_axis_tvalid = (rnd[2:0] != 3'b000);
                end
                rnd = lfsr_next(rnd);
                s_axis_tdata  = 32'h2000_0000 + i;
                s_axis_tlast  = (rnd[7:5] == 3'b000);
                if (s_axis_tlast) begin
                    s_axis_tkeep = 4'hF >> rnd[9:8];
                end else begin
                    s_axis_tkeep = 4'hF;
                end
            end

            @(negedge clk);
        end

        // Drain all queued words.
        s_axis_tvalid = 1'b0;
        m_axis_tready = 1'b1;
        while ((q_count != 0) || (m_axis_tvalid !== 1'b0)) begin
            @(negedge clk);
        end
        repeat (5) @(negedge clk);

        if (q_count != 0) fail("reference queue not empty after drain");
        if (m_axis_tvalid !== 1'b0) fail("m_axis_tvalid remained high after drain");
        if (q_head != q_tail) fail("reference head/tail mismatch after drain");

        if (err_cnt == 0) begin
            $display("[PASS] Simulation completed with 0 errors.");
            $finish;
        end else begin
            $display("[FAIL] Simulation failed with %0d errors.", err_cnt);
            $fatal(1, "tb_usb3_bulk_loopback failed");
        end
    end

endmodule
