// TC10: reset of both domains during operation  - Vplan item 1.2
integer rb_seed = 32'h1B2C3D4E;
integer rb_round;
integer rb_dly;
reg     rb_traffic = 0;
reg [7:0] rb_word;

// random traffic, only while rb_traffic = 1
always @(negedge wr_clk) if (rb_traffic) begin
	wr_inc = $random(rb_seed);
	wdata  = $random(rb_seed);
end
always @(negedge rd_clk) if (rb_traffic) begin
	rd_inc = $random(rb_seed);
end

task reset_round;
	input integer kind;		// 0 = empty, 1 = full, 2 = random traffic
	begin
		if (kind == 1) begin
			repeat (8) fifo_write(8'h30 + rb_round);
			checker("TC10: FIFO full before reset (wr_full)", wr_full, 1);
			repeat (6) @(negedge rd_clk);
		end
		if (kind == 2) begin
			rb_traffic = 1;
			rb_dly = 100 + ({$random(rb_seed)} % 500);
			#(rb_dly);
		end
		$display("INFO round %0d (kind %0d): before reset wr_bin = %0d, rd_bin = %0d", rb_round, kind, wr_bin, rd_bin);

		// both resets together, at an arbitrary time (not on a clock edge)
		wr_rst_n = 0;
		rd_rst_n = 0;
		#1;
		checker("TC10: reset, wr_bin", wr_bin, 0);
		checker("TC10: reset, wr_ptr", wr_ptr, 0);
		checker("TC10: reset, wr_full", wr_full, 0);
		checker("TC10: reset, rd_bin", rd_bin, 0);
		checker("TC10: reset, rd_ptr", rd_ptr, 0);
		checker("TC10: reset, rd_empty", rd_empty, 1);
		repeat (5) @(negedge wr_clk);
		repeat (5) @(negedge rd_clk);
		checker("TC10: reset held, wq2_rdptr", wq2_rdptr, 0);
		checker("TC10: reset held, rq2_wrptr", rq2_wrptr, 0);
		checker("TC10: reset held, wr_bin stays 0", wr_bin, 0);
		checker("TC10: reset held, rd_bin stays 0", rd_bin, 0);

		// stop the traffic, release
		rb_traffic = 0;
		wr_inc = 0;
		rd_inc = 0;
		@(negedge wr_clk);
		wr_rst_n = 1;
		@(negedge rd_clk);
		rd_rst_n = 1;
		repeat (3) @(negedge wr_clk);
		repeat (3) @(negedge rd_clk);
		checker("TC10: after release, wr_full = 0", wr_full, 0);
		checker("TC10: after release, rd_empty = 1", rd_empty, 1);

		// the FIFO works again, and no word from before the reset is readable
		rb_word = 8'hC0 + rb_round;
		fifo_write(rb_word);
		checker("TC10: after release, write accepted (wr_bin)", wr_bin, 1);
		repeat (6) @(negedge rd_clk);
		checker("TC10: after release, rd_empty falls", rd_empty, 0);
		fifo_read();
		checker("TC10: after release, rdata = new word", rdata, rb_word);
		checker("TC10: after release, rd_bin = 1", rd_bin, 1);
		checker("TC10: after release, rd_empty = 1 (no old word left)", rd_empty, 1);
		fifo_read();
		checker("TC10: extra read rejected, rd_bin = 1", rd_bin, 1);
		checker("TC10: extra read rejected, rd_empty = 1", rd_empty, 1);
		repeat (6) @(negedge wr_clk);
	end
endtask

task run_test;
	begin
		rb_round = 0;
		reset_round(0);
		rb_round = 1;
		reset_round(1);
		for (rb_round = 2; rb_round < 5; rb_round = rb_round + 1)
			reset_round(2);
	end
endtask
