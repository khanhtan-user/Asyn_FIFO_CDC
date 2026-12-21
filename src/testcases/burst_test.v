// TC19: back-to-back burst  - Vplan item 5.4
// wr_inc / rd_inc are held high for 10 consecutive cycles (L = 8): only 8 words
// are accepted, the last 2 cycles are ignored. Two rounds, so the pointers wrap.
`include "../testcases/fifo_model.v"

integer bu_i;
integer bu_r;
task run_test;
	begin
		model_start;
		for (bu_r = 0; bu_r < 2; bu_r = bu_r + 1) begin
			// ---- write burst ----
			@(negedge wr_clk);
			wr_inc = 1;
			for (bu_i = 0; bu_i < 10; bu_i = bu_i + 1) begin
				wdata = 8'hA0 + 16*bu_r + bu_i;
				@(negedge wr_clk);
			end
			wr_inc = 0;
			checker("TC19: write burst, accepted words", model_wr_cnt, 8*(bu_r+1));
			checker("TC19: write burst, wr_full", wr_full, 1);
			checker("TC19: write burst, wr_bin", wr_bin, (bu_r == 0) ? 4'b1000 : 4'b0000);
			checker("TC19: write burst, wr_ptr", wr_ptr, (bu_r == 0) ? 4'b1100 : 4'b0000);
			for (bu_i = 0; bu_i < 8; bu_i = bu_i + 1)
				checker("TC19: write burst, stored word", dut.u_fifo_mem.mem[bu_i], 8'hA0 + 16*bu_r + bu_i);

			// ---- read burst ----
			repeat (6) @(negedge rd_clk);
			@(negedge rd_clk);
			rd_inc = 1;
			repeat (10) @(negedge rd_clk);
			rd_inc = 0;
			repeat (2) @(negedge rd_clk);
			checker("TC19: read burst, accepted words", model_rd_cnt, 8*(bu_r+1));
			checker("TC19: read burst, rd_empty", rd_empty, 1);
			checker("TC19: read burst, rd_bin", rd_bin, (bu_r == 0) ? 4'b1000 : 4'b0000);
			checker("TC19: read burst, rd_ptr", rd_ptr, (bu_r == 0) ? 4'b1100 : 4'b0000);
			checker("TC19: read burst, last word", rdata, 8'hA7 + 16*bu_r);
			repeat (6) @(negedge wr_clk);
		end
		model_check;
	end
endtask
