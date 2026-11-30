module async_fifo_top #(
    parameter ADDR_WIDTH = 3,
    parameter DATA_WIDTH = 8
)(
    input                       wr_clk,
    input                       wr_rst_n,
    input                       wr_inc,
    input  [DATA_WIDTH-1:0]     wdata,
    output                      wr_full,

    input                       rd_clk,
    input                       rd_rst_n,
    input                       rd_inc,
    output [DATA_WIDTH-1:0]     rdata,
    output                      rd_empty
);

    localparam PTR_WIDTH = ADDR_WIDTH + 1;

    // Write pointer signals
    wire [ADDR_WIDTH:0]   wr_bin;
    wire [ADDR_WIDTH:0]   gray_wr_ptr;
    wire [ADDR_WIDTH-1:0] wr_addr;

    // Read pointer signals
    wire [ADDR_WIDTH:0]   rd_bin;
    wire [ADDR_WIDTH:0]   gray_rd_ptr;
    wire [ADDR_WIDTH-1:0] rd_addr;

    // Synchronized pointers (CDC)
    wire [ADDR_WIDTH:0]   wq2_rdptr;
    wire [ADDR_WIDTH:0]   rq2_wrptr;

    // Valid operations
    wire wr_en = wr_inc && !wr_full;   // write_accept
    wire rd_en = rd_inc && !rd_empty;  // read_accept

    assign wr_addr = wr_bin[ADDR_WIDTH-1:0];
    assign rd_addr = rd_bin[ADDR_WIDTH-1:0];

    sync_r2w #(.PTR_WIDTH(PTR_WIDTH)) u_sync_r2w (
        .wr_clk      (wr_clk),
        .wr_rst_n    (wr_rst_n),
        .gray_rd_ptr (gray_rd_ptr),
        .wq2_rdptr   (wq2_rdptr)
    );

    sync_w2r #(.PTR_WIDTH(PTR_WIDTH)) u_sync_w2r (
        .rd_clk      (rd_clk),
        .rd_rst_n    (rd_rst_n),
        .gray_wr_ptr (gray_wr_ptr),
        .rq2_wrptr   (rq2_wrptr)
    );

    wr_ptr_full #(.ADDR_WIDTH(ADDR_WIDTH)) u_wr_ptr_full (
        .wr_clk      (wr_clk),
        .wr_rst_n    (wr_rst_n),
        .wr_inc      (wr_inc),
        .wq2_rdptr   (wq2_rdptr),
        .gray_wr_ptr (gray_wr_ptr),
        .wr_bin      (wr_bin),
        .wr_full     (wr_full)
    );

    rd_ptr_empty #(.ADDR_WIDTH(ADDR_WIDTH)) u_rd_ptr_empty (
        .rd_clk      (rd_clk),
        .rd_rst_n    (rd_rst_n),
        .rd_inc      (rd_inc),
        .rq2_wrptr   (rq2_wrptr),
        .rd_empty    (rd_empty),
        .gray_rd_ptr (gray_rd_ptr),
        .rd_bin      (rd_bin)
    );

    fifo_mem #(.ADDR_WIDTH(ADDR_WIDTH), .DATA_WIDTH(DATA_WIDTH)) u_fifo_mem (
        .wr_clk  (wr_clk),
        .wr_en   (wr_en),
        .wr_addr (wr_addr),
        .wdata   (wdata),
        .rd_clk  (rd_clk),
        .rd_en   (rd_en),
        .rd_addr (rd_addr),
        .rdata   (rdata)
    );

endmodule
