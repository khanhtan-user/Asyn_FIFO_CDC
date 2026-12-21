task run_test;
	integer i;
	begin
		//TC06: Single Read
		rd_rst_n=1;
		wr_rst_n=1;
		@(negedge rd_clk);
		fifo_write(8'hFA);
		@(negedge rd_clk);
		@(negedge rd_clk);
		@(negedge rd_clk);
		@(negedge rd_clk);
		fifo_read();
		@(negedge rd_clk);
		checker("TC06:Single Read:Check(rd_data)",rdata,8'hFA);
		checker("TC06:Single Read:Check(rd_bin)", rd_bin,1);
		checker("TC06:Single Read:Check(rd_ptr)", rd_ptr,4'b0001);
		checker("TC06:Single Read:Check(rd_empty)", rd_empty,1);
		
		@(negedge rd_clk);
		wr_rst_n=0;
		rd_rst_n=0;
		//TC07: Read from full untill empty
		@(negedge rd_clk);
		wr_rst_n=1;
		rd_rst_n=1;
		@(negedge rd_clk);
		
		@(negedge wr_clk);
        	fifo_write(8'hB1);
        	fifo_write(8'hB2);
        	fifo_write(8'hB3);
        	fifo_write(8'hB4);
        	fifo_write(8'hB5);
        	fifo_write(8'hB6);
        	fifo_write(8'hB7);
        	fifo_write(8'hB8);
		
		checker("TC07:Read from full untill empty:write full", wr_full,1);

        	fifo_read();
        	fifo_read();
        	fifo_read();
        	fifo_read();
        	fifo_read();
        	fifo_read();
        	fifo_read();
		fifo_read();	
		checker("TC07:Read from full untill empty:Check(rd_empty)", rd_empty,1);
		checker("TC07:Read from full untill empty:Check(rd_ptr)", rd_ptr, 4'b1100);
		checker("TC07:Read from full untill empty:Check(rd_bin)", rd_bin, 4'b1000);


	@(negedge rd_clk);
	wr_rst_n=0;
	rd_rst_n=0;

	//TC08: Read wrap around
	@(negedge rd_clk);	
	wr_rst_n=1;
	rd_rst_n=1;

	 // ---- round 1: write 8 words ----
        fifo_write(8'hB1);
        checker("TC08: wr_ptr after write 1", wr_ptr, 4'b0001);
        fifo_write(8'hB2);
        checker("TC08: wr_ptr after write 2", wr_ptr, 4'b0011);
        fifo_write(8'hB3);
        checker("TC08: wr_ptr after write 3", wr_ptr, 4'b0010);
        fifo_write(8'hB4);
        checker("TC08: wr_ptr after write 4", wr_ptr, 4'b0110);
        fifo_write(8'hB5);
        checker("TC08: wr_ptr after write 5", wr_ptr, 4'b0111);
        fifo_write(8'hB6);
        checker("TC08: wr_ptr after write 6", wr_ptr, 4'b0101);
        fifo_write(8'hB7);
        checker("TC08: wr_ptr after write 7", wr_ptr, 4'b0100);
        fifo_write(8'hB8);
        checker("TC08: wr_ptr after write 8", wr_ptr, 4'b1100);
        checker("TC08: wr_full", wr_full, 1);
        checker("TC08: wr_bin", wr_bin, 4'b1000);

        // ---- round 1: read 8 words ----
        fifo_read();
	checker("TC08: rd_ptr after read 1", rd_ptr, 4'b0001);
        checker("TC08: rdata = B1", rdata, 8'hB1);

        fifo_read();
        checker("TC08: rd_ptr after read 2", rd_ptr, 4'b0011);
        checker("TC08: rdata = B2", rdata, 8'hB2);

        fifo_read();
        checker("TC08: rd_ptr after read 3", rd_ptr, 4'b0010);
        checker("TC08: rdata = B3", rdata, 8'hB3);

        fifo_read();
        checker("TC08: rd_ptr after read 4", rd_ptr, 4'b0110);
        checker("TC08: rdata = B4", rdata, 8'hB4);

        fifo_read();
        checker("TC08: rd_ptr after read 5", rd_ptr, 4'b0111);
        checker("TC08: rdata = B5", rdata, 8'hB5);

        fifo_read();
        checker("TC08: rd_ptr after read 6", rd_ptr, 4'b0101);
        checker("TC08: rdata = B6", rdata, 8'hB6);

        fifo_read();
	 checker("TC08: rd_ptr after read 7", rd_ptr, 4'b0100);
        checker("TC08: rdata = B7", rdata, 8'hB7);

        fifo_read();
	 checker("TC08: rd_ptr after read 8", rd_ptr, 4'b1100);
        checker("TC08: rdata = B8", rdata, 8'hB8);

        // ---- round 2: write 8 words ----
        fifo_write(8'hB9);
        checker("TC08: wr_ptr after write 9", wr_ptr, 4'b1101);
        fifo_write(8'hBA);
        checker("TC08: wr_ptr after write 10", wr_ptr, 4'b1111);
        fifo_write(8'hBB);
        checker("TC08: wr_ptr after write 11", wr_ptr, 4'b1110);
        fifo_write(8'hBC);
        checker("TC08: wr_ptr after write 12", wr_ptr, 4'b1010);
        fifo_write(8'hBD);
        checker("TC08: wr_ptr after write 13", wr_ptr, 4'b1011);
        fifo_write(8'hBE);
        checker("TC08: wr_ptr after write 14", wr_ptr, 4'b1001);
        fifo_write(8'hBF);
        checker("TC08: wr_ptr after write 15", wr_ptr, 4'b1000);
        fifo_write(8'hC0);
        checker("TC08: wr_ptr after write 16", wr_ptr, 4'b0000);
        checker("TC08: wr_full", wr_full, 1);
        checker("TC08: wr_bin", wr_bin, 4'b0000);

        // ---- round 2: read 8 words ----
        fifo_read();
	checker("TC08: rd_ptr after read 9", rd_ptr, 4'b1101);
        checker("TC08: rdata = B9", rdata, 8'hB9);

        fifo_read();
	checker("TC08: rd_ptr after read 10", rd_ptr, 4'b1111);
        checker("TC08: rdata = BA", rdata, 8'hBA);

        fifo_read();
	checker("TC08: rd_ptr after read 11", rd_ptr, 4'b1110);
        checker("TC08: rdata = BB", rdata, 8'hBB);

        fifo_read();
	checker("TC08: rd_ptr after read 12", rd_ptr, 4'b1010);
        checker("TC08: rdata = BC", rdata, 8'hBC);

        fifo_read();
	checker("TC08: rd_ptr after read 13", rd_ptr, 4'b1011);
        checker("TC08: rdata = BD", rdata, 8'hBD);

        fifo_read();
	checker("TC08: rd_ptr after read 14", rd_ptr, 4'b1001);
        checker("TC08: rdata = BE", rdata, 8'hBE);

        fifo_read();
	checker("TC08: rd_ptr after read 15", rd_ptr, 4'b1000);
        checker("TC08: rdata = BF", rdata, 8'hBF);

        fifo_read();
	checker("TC08: rd_ptr after read 16", rd_ptr, 4'b0000);
        checker("TC08: rdata = C0", rdata, 8'hC0);

	checker("TC08: rd_bin after 16 read ", rd_bin,4'b0000);
	checker("TC08: rd_empty after 16 read", rd_empty,1);
        checker("TC08: wr_bin wrap to 0", wr_bin, 0);
        checker("TC08: wr_ptr wrap to 0", wr_ptr, 0);

	
	wr_rst_n=0;
	rd_rst_n=0;

	end

endtask
