// Write Gray pointer -> read clock domain (2-FF synchronizer)
module sync_w2r #(
    parameter PTR_WIDTH = 4
)(
    input                       rd_clk,
    input                       rd_rst_n,
    input  [PTR_WIDTH-1:0]      gray_wr_ptr,
    output reg [PTR_WIDTH-1:0]  rq2_wrptr
);

    reg [PTR_WIDTH-1:0] rq1_wrptr;

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rq1_wrptr <= 0;
            rq2_wrptr <= 0;
        end
        else begin
            rq1_wrptr <= gray_wr_ptr;
            rq2_wrptr <= rq1_wrptr;
        end
    end

endmodule