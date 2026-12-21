// TC15: simultaneous write and read when the FIFO is empty  - Vplan item 4.5
task run_test;
	begin
		checker("TC15: rd_empty = 1 initially", rd_empty, 1);
		fifo_write_read(8'h77);
		checker("TC15: read rejected (rd_bin)", rd_bin, 0);
		checker("TC15: read rejected (rd_ptr)", rd_ptr, 0);
		checker("TC15: write accepted (wr_bin)", wr_bin, 1);
		checker("TC15: write accepted (wr_ptr)", wr_ptr, 4'b0001);

		repeat (6) @(negedge rd_clk);
		checker("TC15: rd_empty falls after the write", rd_empty, 0);
		fifo_read();
		checker("TC15: rdata = 77 (word not lost)", rdata, 8'h77);
		checker("TC15: rd_bin = 1 (word not duplicated)", rd_bin, 1);
		checker("TC15: rd_empty = 1 after the read", rd_empty, 1);
	end
endtask
