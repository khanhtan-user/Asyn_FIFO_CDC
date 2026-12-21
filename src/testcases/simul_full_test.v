// TC14: simultaneous write and read when the FIFO is full  - Vplan item 4.4
integer sf_i;
task run_test;
	begin
		for (sf_i = 1; sf_i <= 8; sf_i = sf_i + 1)
			fifo_write(sf_i);
		checker("TC14: wr_full = 1", wr_full, 1);
		repeat (6) @(negedge rd_clk);

		fifo_write_read(8'h99);
		checker("TC14: write rejected (wr_bin)", wr_bin, 4'b1000);
		checker("TC14: write rejected (wr_ptr)", wr_ptr, 4'b1100);
		checker("TC14: read accepted (rd_bin)", rd_bin, 1);
		checker("TC14: read returns the oldest word", rdata, 8'h01);
		checker("TC14: mem[0] not overwritten", dut.u_fifo_mem.mem[0], 8'h01);

		repeat (6) @(negedge wr_clk);
		checker("TC14: wr_full falls after the read", wr_full, 0);

		for (sf_i = 2; sf_i <= 8; sf_i = sf_i + 1) begin
			fifo_read();
			checker("TC14: remaining words in order", rdata, sf_i);
		end
		checker("TC14: rd_empty = 1 (99 never stored)", rd_empty, 1);
		checker("TC14: rd_bin = 8", rd_bin, 8);
	end
endtask
