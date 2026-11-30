// Read Gray pointer -> write clock domain (2-FF synchronizer)
module sync_r2w #(
    parameter PTR_WIDTH = 4
)(
    input                       wr_clk,
    input                       wr_rst_n,
    input  [PTR_WIDTH-1:0]      gray_rd_ptr,
    output reg [PTR_WIDTH-1:0]  wq2_rdptr
);

    reg [PTR_WIDTH-1:0] wq1_rdptr;

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wq1_rdptr <= 0;
            wq2_rdptr <= 0;
        end
        else begin
            wq1_rdptr <= gray_rd_ptr;
            wq2_rdptr <= wq1_rdptr;
        end
    end

endmodule