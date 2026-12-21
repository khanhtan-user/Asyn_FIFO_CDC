task run_test;
	integer i;
	begin
	// TC02:Single_Write
	
	wr_rst_n = 0;
	rd_rst_n = 0;
	@(negedge wr_clk);
        wr_rst_n = 1;
	fifo_write(8'hA1);
        @(posedge wr_clk);
	checker("TC02:Single_Write:Check(Write_data)", dut.u_fifo_mem.mem[0],8'hA1);
        checker("TC02:Single_Write:Check(Write_full)", wr_full, 0);
	checker("TC02:Single_Write:Check(Write_bin)", wr_bin, 1);
	checker("TC02:Single_Write:Check(Write_ptr)", wr_ptr, 4'b0001);
	@(negedge wr_clk);
	// TC03:Write untill full
	
	wr_rst_n = 0;
	@(negedge wr_clk);
	wr_rst_n = 1;
	
	@(negedge wr_clk);

	fifo_write(8'hA1);
	fifo_write(8'hA2);
	fifo_write(8'hA3);
	fifo_write(8'hA4);
	fifo_write(8'hA5);
	fifo_write(8'hA6);
	fifo_write(8'hA7);
	fifo_write(8'hA8);
	@(negedge wr_clk);
	checker("TC03:Write until full:Check(Write_full)", wr_full, 1);
	checker("TC03:Write until full:Check(Write_ptr)", wr_ptr, 4'b1100);
	checker("TC03:Write until full:Check(Write_bin)", wr_bin,4'b1000);

	
	// TC04:Write when full(Overflow_protection)
	@(negedge wr_clk);
	checker("TC04:The status of write:Check(Write_full)", wr_full,1);

	fifo_write(8'hA5);
	fifo_write(8'hB1);
	checker("TC04:Write when full:Check(Write_full)",wr_full,1);
	checker("TC04:Write when full:Check(Write_accept)",write_accept,0);
       	checker("TC04:Write when full:Check(Write_ptr)", wr_ptr,4'b1100);
	checker("TC04:Write when full:Check(Write_bin)", wr_bin,4'b1000);
	checker("TC04:Write when full:Check(mem[0] not overwritten)",dut.u_fifo_mem.mem[0],8'hA1);
	checker("TC04:Write when full:Check(mem[7])",dut.u_fifo_mem.mem[7],8'hA8);	
	@(negedge wr_clk);
	
	wr_rst_n=0;
	//TC05: Write wrap around
	@(negedge wr_clk);
	wr_rst_n=1;
	rd_rst_n=1;
	@(negedge wr_clk);
	
	 // ---- round 1: write 8 words ----
        fifo_write(8'hB1);
        checker("TC05: wr_ptr after write 1", wr_ptr, 4'b0001);
        fifo_write(8'hB2);
        checker("TC05: wr_ptr after write 2", wr_ptr, 4'b0011);
        fifo_write(8'hB3);
        checker("TC05: wr_ptr after write 3", wr_ptr, 4'b0010);
        fifo_write(8'hB4);
        checker("TC05: wr_ptr after write 4", wr_ptr, 4'b0110);
        fifo_write(8'hB5);
        checker("TC05: wr_ptr after write 5", wr_ptr, 4'b0111);
        fifo_write(8'hB6);
        checker("TC05: wr_ptr after write 6", wr_ptr, 4'b0101);
        fifo_write(8'hB7);
        checker("TC05: wr_ptr after write 7", wr_ptr, 4'b0100);
        fifo_write(8'hB8);
        checker("TC05: wr_ptr after write 8", wr_ptr, 4'b1100);
        checker("TC05: wr_full", wr_full, 1);
        checker("TC05: wr_bin", wr_bin, 4'b1000);

        // ---- round 1: read 8 words ----
        fifo_read();
        checker("TC05: rdata = B1", rdata, 8'hB1);
        fifo_read();
        checker("TC05: rdata = B2", rdata, 8'hB2);
        fifo_read();
        checker("TC05: rdata = B3", rdata, 8'hB3);
        fifo_read();
        checker("TC05: rdata = B4", rdata, 8'hB4);
        fifo_read();
        checker("TC05: rdata = B5", rdata, 8'hB5);
        fifo_read();
        checker("TC05: rdata = B6", rdata, 8'hB6);
        fifo_read();
        checker("TC05: rdata = B7", rdata, 8'hB7);
        fifo_read();
        checker("TC05: rdata = B8", rdata, 8'hB8);

        // ---- round 2: write 8 words ----
        fifo_write(8'hB9);
        checker("TC05: wr_ptr after write 9", wr_ptr, 4'b1101);
        fifo_write(8'hBA);
        checker("TC05: wr_ptr after write 10", wr_ptr, 4'b1111);
        fifo_write(8'hBB);
        checker("TC05: wr_ptr after write 11", wr_ptr, 4'b1110);
        fifo_write(8'hBC);
        checker("TC05: wr_ptr after write 12", wr_ptr, 4'b1010);
        fifo_write(8'hBD);
        checker("TC05: wr_ptr after write 13", wr_ptr, 4'b1011);
        fifo_write(8'hBE);
        checker("TC05: wr_ptr after write 14", wr_ptr, 4'b1001);
        fifo_write(8'hBF);
        checker("TC05: wr_ptr after write 15", wr_ptr, 4'b1000);
        fifo_write(8'hC0);
        checker("TC05: wr_ptr after write 16", wr_ptr, 4'b0000);
        checker("TC05: wr_full", wr_full, 1);
        checker("TC05: wr_bin", wr_bin, 4'b0000);

        // ---- round 2: read 8 words ----
        fifo_read();
        checker("TC05: rdata = B9", rdata, 8'hB9);
        fifo_read();
        checker("TC05: rdata = BA", rdata, 8'hBA);
        fifo_read();
        checker("TC05: rdata = BB", rdata, 8'hBB);
        fifo_read();
        checker("TC05: rdata = BC", rdata, 8'hBC);
        fifo_read();
        checker("TC05: rdata = BD", rdata, 8'hBD);
        fifo_read();
        checker("TC05: rdata = BE", rdata, 8'hBE);
        fifo_read();
        checker("TC05: rdata = BF", rdata, 8'hBF);
        fifo_read();
        checker("TC05: rdata = C0", rdata, 8'hC0);

        checker("TC05: wr_bin wrap to 0", wr_bin, 0);
        checker("TC05: wr_ptr wrap to 0", wr_ptr, 0);


end
endtask
