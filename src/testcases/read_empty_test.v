// TC09: Read when the FIFO is empty (underflow protection)  - Vplan item 3.4
task run_test;
	begin
		// (a) right after reset
		checker("TC09a: rd_empty = 1 after reset", rd_empty, 1);
		@(negedge rd_clk);
		rd_inc = 1;
		#1;
		checker("TC09a: read_accept = 0 while empty", read_accept, 0);
		repeat (4) @(negedge rd_clk);
		#1;
		checker("TC09a: rd_bin unchanged", rd_bin, 0);
		checker("TC09a: rd_ptr unchanged", rd_ptr, 0);
		checker("TC09a: rd_empty stays 1", rd_empty, 1);
		rd_inc = 0;

		// (b) after the FIFO has been drained
		fifo_write(8'hC1);
		fifo_write(8'hC2);
		fifo_write(8'hC3);
		repeat (6) @(negedge rd_clk);
		fifo_read();
		fifo_read();
		fifo_read();
		checker("TC09b: rdata = C3 after 3 reads", rdata, 8'hC3);
		checker("TC09b: rd_bin = 3", rd_bin, 3);
		checker("TC09b: rd_empty = 1", rd_empty, 1);
		@(negedge rd_clk);
		rd_inc = 1;
		#1;
		checker("TC09b: read_accept = 0 while empty", read_accept, 0);
		repeat (4) @(negedge rd_clk);
		#1;
		checker("TC09b: rd_bin unchanged", rd_bin, 3);
		checker("TC09b: rd_ptr unchanged", rd_ptr, 4'b0010);
		checker("TC09b: rd_empty stays 1", rd_empty, 1);
		checker("TC09b: rdata holds C3", rdata, 8'hC3);
		rd_inc = 0;

		// (c) a word written afterwards must not be skipped or duplicated
		fifo_write(8'hD1);
		repeat (6) @(negedge rd_clk);
		checker("TC09c: rd_empty falls after write", rd_empty, 0);
		fifo_read();
		checker("TC09c: rdata = D1", rdata, 8'hD1);
		checker("TC09c: rd_bin = 4", rd_bin, 4);
		checker("TC09c: rd_ptr = 0110", rd_ptr, 4'b0110);
		checker("TC09c: rd_empty = 1", rd_empty, 1);
	end
endtask
