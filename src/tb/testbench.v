`timescale 1ns/1ps

module tb_async_fifo();

    //================================================
    // PARAMETERS
    //================================================

    parameter W = 8;
    parameter L = 8;


    //================================================
    // SIGNAL DECLARATION
    //================================================

    // Write domain
    reg wr_clk;
    reg wr_rst_n;
    reg wr_inc;
    reg [W-1:0] wdata;
    wire wr_full;

    // Read domain
    reg rd_clk;
    reg rd_rst_n;
    reg rd_inc;
    wire [W-1:0] rdata;
    wire rd_empty;

    // Checker
    integer error_count = 0;


    //================================================
    // DUT INSTANTIATION
    //================================================

    async_fifo_top #(
        .DATA_WIDTH(W),
        .ADDR_WIDTH($clog2(L))
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_inc(wr_inc),
        .wdata(wdata),
        .wr_full(wr_full),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_inc(rd_inc),
        .rdata(rdata),
        .rd_empty(rd_empty)
    );



wire [$clog2(L):0] wr_bin       = dut.wr_bin;
wire [$clog2(L):0] rd_bin       = dut.rd_bin;
wire [$clog2(L):0] wr_ptr       = dut.gray_wr_ptr;
wire [$clog2(L):0] rd_ptr       = dut.gray_rd_ptr;
wire [$clog2(L):0] wq2_rdptr    = dut.wq2_rdptr;
wire [$clog2(L):0] rq2_wrptr    = dut.rq2_wrptr;
wire               write_accept = wr_inc && !wr_full;
wire               read_accept  = rd_inc && !rd_empty;


    //================================================
    // CLOCK GENERATION
    //================================================

    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end


    //================================================
    // WRITE TASK
    //================================================

    task fifo_write(input [W-1:0] data);
        begin
            @(negedge wr_clk);
                wr_inc = 1;
                wdata = data;

            @(negedge wr_clk);
                wr_inc = 0;
        end
    endtask


    //================================================
    // READ TASK
    //================================================

    task fifo_read;
        begin
            @(negedge rd_clk);
                rd_inc = 1;

            @(negedge rd_clk);
                rd_inc = 0;
        end
    endtask


    //================================================
    // WRITE + READ TASK
    //================================================

    task fifo_write_read(input [W-1:0] data);
        begin
            fork
                fifo_write(data);
                fifo_read();
            join
        end
    endtask


    //================================================
    // CHECKER
    //================================================

    task checker(
        input [511:0] name,
        input [31:0] actual,
        input [31:0] expected
    );
        begin
            if (actual !== expected) begin
                $display(
                    "FAIL %0s. Actual = 0x%0h, Expected = 0x%0h, Time = %0t",
                    name, actual, expected, $time
                );
                error_count = error_count + 1;
            end
            else begin
                $display(
                    "PASS %0s. Actual = 0x%0h, Time = %0t",
                    name, actual, $time
                );
            end
        end
    endtask


    //================================================
    // TEST FILE
    //================================================

  
 `include "run_test.v"

    //================================================
    // RESET + MAIN
    //================================================

    initial begin
 
        wr_rst_n = 0;
        rd_rst_n = 0;

        wr_inc = 0;
        rd_inc = 0;
        wdata = 0;

        // Wait for both clock domains
        repeat (3) @(posedge wr_clk);
        repeat (3) @(posedge rd_clk);

        // Release reset
        wr_rst_n = 1;
        rd_rst_n = 1;

        // Wait for reset release
        repeat (3) @(posedge wr_clk);
        repeat (3) @(posedge rd_clk);

        // Run test cases
        run_test;

        // Final result
        if (error_count == 0)
            $display("TEST RESULT: PASSED");
        else
            $display("TEST RESULT: FAILED");

        $finish;
    end

endmodule

