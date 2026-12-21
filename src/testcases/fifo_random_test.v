// TC25: constrained-random regression with reference model  - Vplan item 9.1 (and 6.3)
// 8 phases x 15000 words = 120000 transfers. Each phase has its own write / read
`include "../testcases/fifo_model.v"

integer rt_seed = 32'h5EED1234;
integer rt_target = 0;
integer rt_ph;
integer rt_pw;
integer rt_pr;
integer rt_hist [0:L];
integer rt_i;
integer rt_occ;

// occupancy histogram (sampled on every wr_clk falling edge)
always @(negedge wr_clk) begin
	if (model_en) begin
		rt_occ = model_wr_cnt - model_rd_cnt;
		if (rt_occ >= 0 && rt_occ <= L)
			rt_hist[rt_occ] = rt_hist[rt_occ] + 1;
	end
end

task rand_wr;
	input integer n;
	input integer pw;
	integer g, gap;
	begin
		g = 0; gap = 0;
		while (model_wr_cnt < n && g < 100*n + 1000) begin
			wdata = $random(rt_seed);
			if (gap > 0) begin
				gap = gap - 1;
				wr_inc = 0;
			end
			else begin
				wr_inc = (({$random(rt_seed)} % 100) < pw);
				if (({$random(rt_seed)} % 100) < 2)
					gap = {$random(rt_seed)} % 20;
			end
			@(negedge wr_clk);
			g = g + 1;
		end
		wr_inc = 0;
		if (model_wr_cnt < n) begin
			$display("FAIL rand_wr TIMEOUT: only %0d of %0d words accepted, Time = %0t", model_wr_cnt, n, $time);
			error_count = error_count + 1;
		end
	end
endtask

task rand_rd;
	input integer n;
	input integer pr;
	integer g, gap;
	begin
		g = 0; gap = 0;
		while (model_rd_cnt < n && g < 100*n + 1000) begin
			if (gap > 0) begin
				gap = gap - 1;
				rd_inc = 0;
			end
			else begin
				rd_inc = (({$random(rt_seed)} % 100) < pr);
				if (({$random(rt_seed)} % 100) < 2)
					gap = {$random(rt_seed)} % 20;
			end
			@(negedge rd_clk);
			g = g + 1;
		end
		rd_inc = 0;
		if (model_rd_cnt < n) begin
			$display("FAIL rand_rd TIMEOUT: only %0d of %0d words read, Time = %0t", model_rd_cnt, n, $time);
			error_count = error_count + 1;
		end
	end
endtask

task run_phase;
	input integer pw;
	input integer pr;
	begin
		rt_target = rt_target + 15000;
		$display("INFO phase %0d: write probability %0d %%, read probability %0d %%", rt_ph, pw, pr);
		fork
			rand_wr(rt_target, pw);
			rand_rd(rt_target, pr);
		join
		repeat (4) @(posedge rd_clk);
		#1;
		checker("TC25: words written so far", model_wr_cnt, rt_target);
		checker("TC25: words read so far", model_rd_cnt, rt_target);
	end
endtask

task run_test;
	begin
		if ($value$plusargs("seed=%d", rt_seed))
			$display("INFO seed = %0d (from +seed)", rt_seed);
		for (rt_i = 0; rt_i <= L; rt_i = rt_i + 1)
			rt_hist[rt_i] = 0;
		model_start;
		rt_ph = 0; run_phase(90, 90);
		rt_ph = 1; run_phase(90, 20);	// writer faster: FIFO fills
		rt_ph = 2; run_phase(20, 90);	// reader faster: FIFO drains
		rt_ph = 3; run_phase(50, 50);
		rt_ph = 4; run_phase(100, 100);
		rt_ph = 5; run_phase(10, 10);
		rt_ph = 6; run_phase(75, 30);
		rt_ph = 7; run_phase(30, 75);
		checker("TC25: FIFO empty at the end", rd_empty, 1);
		for (rt_i = 0; rt_i <= L; rt_i = rt_i + 1)
			checker("TC25: occupancy value visited", (rt_hist[rt_i] > 0), 1);
		checker("TC25: wr_full rose many times", (cov_full_rise > 100), 1);
		checker("TC25: rd_empty rose many times", (cov_empty_rise > 100), 1);
		model_check;
	end
endtask
