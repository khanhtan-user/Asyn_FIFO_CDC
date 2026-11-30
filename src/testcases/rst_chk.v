task run_test;
	integer i;
	integer expected_output;
	begin
	// TC01:Independent asyn_reset
	fifo_write(8'hA0);
	fifo_write(8'hA1);
	fifo_write(8'hA2);
	fifo_write(8'hA3);

	wr_rst_n = 0;
	rd_rst_n = 1;
	#1;
	@(posedge wr_clk);
	checker("TC01: Reset on write domain (wr_bin)",wr_bin,0);
       checker("TC01: Reset on write domain (wr_ptr)",wr_ptr,0);       
       checker("TC01: Reset on write domain (wr_full)",wr_full,0);

       wr_rst_n = 1;
       rd_rst_n = 0;
       #1;
      
       checker("TC01: Reset on read domain (rd_bin)",rd_bin,0);
       checker("TC01: Reset on read domain (rd_ptr)",rd_ptr,0);       
       checker("TC01: Reset on read domain (rd_empty)",rd_empty,1);
       
       wr_rst_n = 0;
       rd_rst_n = 0;
       end
       endtask
