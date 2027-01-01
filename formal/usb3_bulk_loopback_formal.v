//==============================================================================
// Formal wrapper for usb3_bulk_loopback.
// The ghost queue mirrors accepted/consumed words and checks overflow,
// underflow, ordering, output stability and first-word availability.
//==============================================================================
module usb3_bulk_loopback_formal #(
    parameter integer DATA_WIDTH = 4,
    parameter integer KEEP_WIDTH = 1,
    parameter integer FIFO_DEPTH = 4
) (
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  s_axis_tvalid,
    output wire                  s_axis_tready,
    input  wire [DATA_WIDTH-1:0] s_axis_tdata,
    input  wire [KEEP_WIDTH-1:0] s_axis_tkeep,
    input  wire                  s_axis_tlast,
    output wire                  m_axis_tvalid,
    input  wire                  m_axis_tready,
    output wire [DATA_WIDTH-1:0] m_axis_tdata,
    output wire [KEEP_WIDTH-1:0] m_axis_tkeep,
    output wire                  m_axis_tlast
);

    localparam integer WORD_WIDTH = DATA_WIDTH + KEEP_WIDTH + 1;
    localparam integer ADDR_WIDTH = $clog2(FIFO_DEPTH);
    localparam integer CNT_WIDTH  = ADDR_WIDTH + 1;

    wire [WORD_WIDTH-1:0] out_word;
    wire                  s_fire;
    wire                  m_fire;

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

    assign out_word = {m_axis_tlast, m_axis_tkeep, m_axis_tdata};
    assign s_fire   = s_axis_tvalid && s_axis_tready;
    assign m_fire   = m_axis_tvalid && m_axis_tready;

    // Public cover predicates. They are also usable as targets of bounded SAT
    // reachability checks when a cover cell cannot be handled by the SAT back end.
    wire f_cover_handshake_w;
    wire f_cover_full_w;
    wire f_cover_full_count_w;
    wire f_cover_stall_w;
    assign f_cover_handshake_w   = m_axis_tvalid && m_axis_tready;
    assign f_cover_full_w        = (s_axis_tready == 1'b0);
    assign f_cover_full_count_w  = (exp_count == FIFO_DEPTH);
    assign f_cover_stall_w       = m_axis_tvalid && !m_axis_tready;

    // Ghost FIFO (deliberately simple and independent of the DUT implementation).
    reg [WORD_WIDTH-1:0] exp_mem [0:FIFO_DEPTH-1];
    reg [CNT_WIDTH-1:0]  exp_wr;
    reg [CNT_WIDTH-1:0]  exp_rd;
    reg [CNT_WIDTH-1:0]  exp_count;

    always @(posedge clk) begin
        if (rst) begin
            exp_wr    <= {CNT_WIDTH{1'b0}};
            exp_rd    <= {CNT_WIDTH{1'b0}};
            exp_count <= {CNT_WIDTH{1'b0}};
        end else begin
            if (s_fire) begin
                exp_mem[exp_wr[ADDR_WIDTH-1:0]] <= {s_axis_tlast, s_axis_tkeep, s_axis_tdata};
                exp_wr <= exp_wr + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
            end
            if (m_fire) begin
                exp_rd <= exp_rd + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
            end
            case ({s_fire, m_fire})
                2'b10:   exp_count <= exp_count + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
                2'b01:   exp_count <= exp_count - {{(CNT_WIDTH-1){1'b0}}, 1'b1};
                default: exp_count <= exp_count;
            endcase
        end
    end

    reg f_past_valid = 1'b0;
    always @(posedge clk) begin
        f_past_valid <= 1'b1;
    end

    always @(posedge clk) begin
        // Force reset at time zero so all checks start from a known state.
        if (!f_past_valid) begin
            assume(rst);
        end

        if (f_past_valid && !rst) begin
            // Overflow protection and full/ready consistency.
            assert(exp_count <= FIFO_DEPTH);
            assert(s_axis_tready == (exp_count < FIFO_DEPTH));

            // No output without data; a prefetch is always completed one cycle
            // after data becomes available.
            if (m_axis_tvalid) begin
                assert(exp_count != 0);
            end

            // Once at least two words are queued, the output must stay valid.
            if (exp_count >= 2) begin
                assert(m_axis_tvalid);
            end

            // The head word must always match the oldest accepted word.
            if (m_axis_tvalid) begin
                assert(out_word == exp_mem[exp_rd[ADDR_WIDTH-1:0]]);
            end

            // AXIS stability while the consumer stalls the output.
            if (f_past_valid && $past(!rst) && $past(m_axis_tvalid && !m_axis_tready)) begin
                assert(m_axis_tvalid);
                assert(out_word == $past(out_word));
            end

            // A pending non-empty queue with an invalid output must present the
            // first word on the following cycle.
            if (f_past_valid && $past(!rst) && $past((exp_count != 0) && !m_axis_tvalid)) begin
                assert(m_axis_tvalid);
            end
        end
    end

    // Vacuity checks: the formal environment must be able to fill, stall and
    // complete transfers.
    always @(posedge clk) begin
        cover(f_cover_handshake_w);
        cover(f_cover_full_w);
        cover(f_cover_full_count_w);
        cover(f_cover_stall_w);
    end

endmodule
