// fifo_model.v - reference model for the concurrent tests (plain Verilog).
// NOT a testcase: it is `included by the testcases that need it, so the
// testbench itself stays unchanged. It must be included before `task run_test`.
//
// The model stores every accepted write in a circular buffer and compares every
// accepted read with the oldest stored word. It also checks overflow, underflow
// and that wr_full / rd_empty are never wrong in the unsafe direction.
// A testcase calls model_start, then stream(...), then model_check.

reg                 model_en        = 0;
reg  [W-1:0]        model_mem [0:255];
integer             model_wr_cnt    = 0;   // accepted writes
integer             model_rd_cnt    = 0;   // accepted reads
reg                 model_pend      = 0;   // a read was accepted at the previous rd_clk edge
reg  [W-1:0]        model_exp       = 0;   // data expected for that read
integer             model_mismatch  = 0;
integer             model_over      = 0;
integer             model_under     = 0;
integer             model_full_err  = 0;
integer             model_empty_err = 0;
integer             model_occ       = 0;
integer             cov_full_rise   = 0;
integer             cov_full_fall   = 0;
integer             cov_empty_rise  = 0;
integer             cov_empty_fall  = 0;

// write side: store the accepted word
always @(posedge wr_clk) begin
    if (model_en && write_accept) begin
        model_mem[model_wr_cnt % 256] = wdata;
        model_wr_cnt = model_wr_cnt + 1;
        if ((model_wr_cnt - model_rd_cnt) > L)
            model_over = model_over + 1;
    end
end

// read side: rdata is valid one rd_clk edge after an accepted read
always @(posedge rd_clk) begin
    if (model_en) begin
        if (model_pend && (rdata !== model_exp)) begin
            model_mismatch = model_mismatch + 1;
            if (model_mismatch <= 5)
                $display("MODEL MISMATCH: rdata = 0x%0h, expected 0x%0h, Time = %0t",
                         rdata, model_exp, $time);
        end
        model_pend = read_accept;
        if (read_accept) begin
            if (model_rd_cnt >= model_wr_cnt)
                model_under = model_under + 1;
            model_exp    = model_mem[model_rd_cnt % 256];
            model_rd_cnt = model_rd_cnt + 1;
        end
    end
end

// flags may be late to deassert, but never wrong in the unsafe direction
always @(negedge wr_clk) begin
    if (model_en) begin
        model_occ = model_wr_cnt - model_rd_cnt;
        if (model_occ == L && !wr_full)
            model_full_err = model_full_err + 1;
    end
end

always @(negedge rd_clk) begin
    if (model_en) begin
        model_occ = model_wr_cnt - model_rd_cnt;
        if (model_occ == 0 && !rd_empty)
            model_empty_err = model_empty_err + 1;
    end
end

// simple functional coverage counters
always @(posedge wr_full)  if (model_en) cov_full_rise  = cov_full_rise  + 1;
always @(negedge wr_full)  if (model_en) cov_full_fall  = cov_full_fall  + 1;
always @(posedge rd_empty) if (model_en) cov_empty_rise = cov_empty_rise + 1;
always @(negedge rd_empty) if (model_en) cov_empty_fall = cov_empty_fall + 1;

// call when the FIFO is empty and out of reset
task model_start;
    begin
        model_wr_cnt = 0;  model_rd_cnt = 0;  model_pend = 0;
        model_mismatch = 0; model_over = 0; model_under = 0;
        model_full_err = 0; model_empty_err = 0;
        cov_full_rise = 0;  cov_full_fall = 0;
        cov_empty_rise = 0; cov_empty_fall = 0;
        model_en = 1;
    end
endtask

task model_check;
    begin
        checker("MODEL: rdata mismatches vs written data", model_mismatch, 0);
        checker("MODEL: overflow events (occupancy > L)", model_over, 0);
        checker("MODEL: underflow events (read of a missing word)", model_under, 0);
        checker("MODEL: wr_full = 0 while the FIFO is full", model_full_err, 0);
        checker("MODEL: rd_empty = 0 while the FIFO is empty", model_empty_err, 0);
    end
endtask

// word value of the idx-th write (a permutation of 0..255, so neighbours differ)
function [W-1:0] model_pat;
    input integer idx;
    begin
        model_pat = (idx * 13 + 5) % 256;
    end
endfunction

// writer: attempts a write every (wgap+1) wr_clk cycles (wgap = 0: every cycle),
// until n words (in total) have been accepted. A rejected attempt is retried
// with the same data.
task stream_wr;
    input integer n;
    input integer wgap;
    integer g, k;
    begin
        g = 0;
        k = 0;
        while (model_wr_cnt < n && g < 50*n + 1000) begin
            wdata  = model_pat(model_wr_cnt);
            wr_inc = (k == 0);
            @(negedge wr_clk);
            if (k >= wgap) k = 0; else k = k + 1;
            g = g + 1;
        end
        wr_inc = 0;
        if (model_wr_cnt < n) begin
            $display("FAIL stream_wr TIMEOUT: only %0d of %0d words accepted, Time = %0t", model_wr_cnt, n, $time);
            error_count = error_count + 1;
        end
    end
endtask

// reader: attempts a read every (rgap+1) rd_clk cycles, until n words (in total) were read
task stream_rd;
    input integer n;
    input integer rgap;
    integer g, k;
    begin
        g = 0;
        k = 0;
        while (model_rd_cnt < n && g < 50*n + 1000) begin
            rd_inc = (k == 0);
            @(negedge rd_clk);
            if (k >= rgap) k = 0; else k = k + 1;
            g = g + 1;
        end
        rd_inc = 0;
        if (model_rd_cnt < n) begin
            $display("FAIL stream_rd TIMEOUT: only %0d of %0d words read, Time = %0t", model_rd_cnt, n, $time);
            error_count = error_count + 1;
        end
    end
endtask

// writer and reader at the same time, until n words (in total) were written and read
task stream;
    input integer n;
    input integer wgap;
    input integer rgap;
    begin
        fork
            stream_wr(n, wgap);
            stream_rd(n, rgap);
        join
        repeat (4) @(posedge rd_clk);   // the last read is compared one rd_clk edge later
        #1;
    end
endtask
