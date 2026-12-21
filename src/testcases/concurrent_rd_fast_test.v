// TC17: concurrent read/write, reader faster than writer  - Vplan item 5.2 (and 6.3)
// The clocks are fixed (wr 10 ns, rd 14 ns), so the reader is made faster by
// slowing the writer down: one write every 4 wr_clk cycles (40 ns) against one
// read attempt every rd_clk cycle (14 ns). The FIFO keeps draining.
`include "../testcases/fifo_model.v"

task run_test;
	begin
		model_start;
		stream(200, 3, 0);
		checker("TC17: words written", model_wr_cnt, 200);
		checker("TC17: words read", model_rd_cnt, 200);
		checker("TC17: FIFO drained (rd_empty rose)", (cov_empty_rise > 0), 1);
		checker("TC17: rd_empty fell again", (cov_empty_fall > 0), 1);
		checker("TC17: FIFO empty at the end", rd_empty, 1);
		model_check;
	end
endtask
