// TC11: rd_empty deassert latency (w2r synchronizer)  - Vplan item 4.1
// rd_empty must fall on the 3rd rd_clk rising edge after gray_wr_ptr changes,
// for several wr_clk / rd_clk phase relations.
integer el_i;
integer el_cnt;
reg [7:0] el_d;
task run_test;
	begin
		for (el_i = 0; el_i < 6; el_i = el_i + 1) begin
			el_d = 8'h50 + el_i;
			repeat (2*el_i + 1) @(negedge wr_clk);	// changes the phase seen by rd_clk
			checker("TC11: rd_empty = 1 before write", rd_empty, 1);
			@(negedge wr_clk);
			wr_inc = 1;
			wdata  = el_d;
			@(posedge wr_clk);	// write accepted, gray_wr_ptr changes here
			#1;
			wr_inc = 0;
			el_cnt = 0;
			while (rd_empty === 1'b1 && el_cnt < 10) begin
				@(posedge rd_clk);
				el_cnt = el_cnt + 1;
				#1;
			end
			checker("TC11: rd_empty falls on 3rd rd_clk edge", el_cnt, 3);
			checker("TC11: mem holds the word when rd_empty falls", dut.u_fifo_mem.mem[el_i], el_d);
			fifo_read();
			checker("TC11: rdata = word written", rdata, el_d);
			checker("TC11: rd_empty = 1 after the read", rd_empty, 1);
		end
	end
endtask
