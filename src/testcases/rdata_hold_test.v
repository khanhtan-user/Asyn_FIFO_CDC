// TC24: rdata holds its value while no read is accepted  - Vplan item 3.5
task run_test;
	begin
		fifo_write(8'hE1);
		fifo_write(8'hE2);
		fifo_write(8'hE3);
		repeat (6) @(negedge rd_clk);
		fifo_read();
		checker("TC24: rdata = E1 after read", rdata, 8'hE1);
		// no read for 8 rd_clk cycles while writes continue
		fork
			begin
				fifo_write(8'hE4);
				fifo_write(8'hE5);
			end
			begin
				repeat (8) begin
					@(negedge rd_clk);
					checker("TC24: rdata holds E1 while rd_inc = 0", rdata, 8'hE1);
				end
			end
		join
		checker("TC24: rd_bin = 1", rd_bin, 1);
		fifo_read();
		checker("TC24: rdata = E2", rdata, 8'hE2);
		fifo_read();
		checker("TC24: rdata = E3", rdata, 8'hE3);
	end
endtask
