task run_test;
	integer i;
	integer expected_output;
	begin
	// TC01: Independent async reset of each domain
	// (structural check: each reset pin clears only the registers of its own domain)

	// Make every pointer non-zero: 4 writes, 2 reads
	fifo_write(8'hA0);
	fifo_write(8'hA1);
	fifo_write(8'hA2);
	fifo_write(8'hA3);
	fifo_read();
	fifo_read();
	@(negedge rd_clk);
	checker("TC01: Before reset (wr_bin)", wr_bin, 4);
	checker("TC01: Before reset (rd_bin)", rd_bin, 2);

	// ---- reset write domain only ----
	wr_rst_n = 0;
	rd_rst_n = 1;
	#1;	// no clock edge needed: reset is asynchronous
	checker("TC01: Reset on write domain, async (wr_bin)", wr_bin, 0);
	checker("TC01: Reset on write domain, async (wr_ptr)", wr_ptr, 0);
	checker("TC01: Reset on write domain, async (wr_full)", wr_full, 0);
	checker("TC01: Write reset leaves read domain (rd_bin)", rd_bin, 2);
	checker("TC01: Write reset leaves read domain (rd_ptr)", rd_ptr, 4'b0011);
	checker("TC01: Write reset leaves read domain (rd_empty)", rd_empty, 0);
	@(posedge wr_clk);
	#1;
	checker("TC01: Reset on write domain (wr_bin)", wr_bin, 0);
	checker("TC01: Reset on write domain (wr_ptr)", wr_ptr, 0);
	checker("TC01: Reset on write domain (wr_full)", wr_full, 0);

	// ---- reset read domain only ----
	wr_rst_n = 1;
	@(negedge wr_clk);
	fifo_write(8'hB0);
	fifo_write(8'hB1);
	fifo_write(8'hB2);	// wr_bin = 3, wr_ptr = 0010
	rd_rst_n = 0;
	#1;
	checker("TC01: Reset on read domain (rd_bin)", rd_bin, 0);
	checker("TC01: Reset on read domain (rd_ptr)", rd_ptr, 0);
	checker("TC01: Reset on read domain (rd_empty)", rd_empty, 1);
	checker("TC01: Read reset leaves write domain (wr_bin)", wr_bin, 3);
	checker("TC01: Read reset leaves write domain (wr_ptr)", wr_ptr, 4'b0010);
	checker("TC01: Read reset leaves write domain (wr_full)", wr_full, 0);

	wr_rst_n = 0;
	rd_rst_n = 0;
	end
endtask
