// TC18: traffic rate sweep  - Vplan item 5.3 (and 6.3)
`include "../testcases/fifo_model.v"

integer rs_total;

task run_rate;
	input integer wgap;
	input integer rgap;
	begin
		$display("INFO rate: write gap = %0d, read gap = %0d cycles", wgap, rgap);
		rs_total = rs_total + 100;
		stream(rs_total, wgap, rgap);
		checker("TC18: words written", model_wr_cnt, rs_total);
		checker("TC18: words read", model_rd_cnt, rs_total);
		checker("TC18: FIFO empty at the end of the run", rd_empty, 1);
	end
endtask

task run_test;
	begin
		rs_total = 0;
		model_start;
		run_rate(0, 0);		// both sides every cycle
		run_rate(0, 1);
		run_rate(1, 0);
		run_rate(0, 3);		// reader much slower: FIFO saturates
		run_rate(3, 0);		// writer much slower: FIFO drains
		run_rate(2, 5);
		run_rate(5, 2);
		run_rate(0, 7);
		run_rate(7, 0);
		checker("TC18: wr_full rose during the sweep", (cov_full_rise > 0), 1);
		checker("TC18: rd_empty rose during the sweep", (cov_empty_rise > 0), 1);
		model_check;
	end
endtask
