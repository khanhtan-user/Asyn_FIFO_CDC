module fifo_mem #(
    parameter ADDR_WIDTH = 3,
    parameter DATA_WIDTH = 8
)(
    input                      wr_clk,
    input                      wr_en,
    input  [ADDR_WIDTH-1:0]    wr_addr,
    input  [DATA_WIDTH-1:0]    wdata,

    input                      rd_clk,
    input                      rd_en,
    input  [ADDR_WIDTH-1:0]    rd_addr,
    output reg [DATA_WIDTH-1:0] rdata
);

    // FIFO_DEPTH = 2^ADDR_WIDTH words
    reg [DATA_WIDTH-1:0] mem [0:(1<<ADDR_WIDTH)-1];

    // Synchronous write
    always @(posedge wr_clk) begin
        if (wr_en)
            mem[wr_addr] <= wdata;
    end

    // Registered read
    always @(posedge rd_clk) begin
        if (rd_en)
            rdata <= mem[rd_addr];
    end

endmodule
