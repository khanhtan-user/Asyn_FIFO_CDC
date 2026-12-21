// TC16: concurrent read/write, writer faster than reader  - Vplan item 5.1 (and 6.3)
// wr_clk = 10 ns, rd_clk = 14 ns; both sides issue a command every cycle.
// 200 words are streamed; the reference model (fifo_model.v) compares every word
// and checks overflow / underflow / flag safety.
`include "../testcases/fifo_model.v"

task run_test;
	begin
		model_start;
		stream(200, 0, 0);
		checker("TC16: words written", model_wr_cnt, 200);
		checker("TC16: words read", model_rd_cnt, 200);
		checker("TC16: FIFO saturated (wr_full rose)", (cov_full_rise > 0), 1);
		checker("TC16: wr_full fell again", (cov_full_fall > 0), 1);
		checker("TC16: FIFO empty at the end", rd_empty, 1);
		model_check;
	end
endtask
