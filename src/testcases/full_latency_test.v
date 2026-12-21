// TC12: wr_full deassert latency (r2w synchronizer)  - Vplan item 4.2
// wr_full must fall on the 3rd wr_clk rising edge after gray_rd_ptr changes.
// A write attempted while wr_full = 1 is rejected even though a slot is already free.
integer fl_i;
integer fl_cnt;
task run_test;
	begin
		for (fl_i = 1; fl_i <= 8; fl_i = fl_i + 1)
			fifo_write(fl_i);
		checker("TC12: wr_full = 1 after 8 writes", wr_full, 1);
		repeat (6) @(negedge rd_clk);	// read side has seen the data

		// one read, then keep wr_inc = 1 while counting wr_clk edges
		@(negedge rd_clk);
		rd_inc = 1;
		@(posedge rd_clk);	// read accepted, gray_rd_ptr changes here
		#1;
		rd_inc = 0;
		checker("TC12: rdata = 01 after read", rdata, 8'h01);
		checker("TC12: rd_bin = 1", rd_bin, 1);
		wdata  = 8'hF8;
		wr_inc = 1;
		fl_cnt = 0;
		while (wr_full === 1'b1 && fl_cnt < 10) begin
			@(posedge wr_clk);
			fl_cnt = fl_cnt + 1;
			#1;
		end
		wr_inc = 0;
		checker("TC12: wr_full falls on 3rd wr_clk edge", fl_cnt, 3);
		checker("TC12: write rejected while wr_full = 1 (wr_bin)", wr_bin, 4'b1000);
		checker("TC12: write rejected while wr_full = 1 (wr_ptr)", wr_ptr, 4'b1100);

		// after the fall a write is accepted
		fifo_write(8'hF9);
		checker("TC12: write accepted after wr_full fell (wr_bin)", wr_bin, 4'b1001);
		checker("TC12: write accepted after wr_full fell (wr_ptr)", wr_ptr, 4'b1101);
		checker("TC12: wr_full = 1 again (8 words)", wr_full, 1);
		checker("TC12: freed cell mem[0] holds F9", dut.u_fifo_mem.mem[0], 8'hF9);

		// all data in order: 02..08 then F9 (F8 was never stored)
		for (fl_i = 2; fl_i <= 8; fl_i = fl_i + 1) begin
			fifo_read();
			checker("TC12: rdata in order", rdata, fl_i);
		end
		fifo_read();
		checker("TC12: rdata = F9", rdata, 8'hF9);
		checker("TC12: rd_empty = 1", rd_empty, 1);
		checker("TC12: rd_bin = 9", rd_bin, 9);
	end
endtask
