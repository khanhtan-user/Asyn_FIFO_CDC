// TC13: boundary L-1 / L words and 1 / 0 words  - Vplan item 4.3
// 3 rounds of: fill to 7, 8th word, 1 read, 1 write, drain to 0, 1 word in / 1 word out.
integer wn;
integer rn;
integer bn_c;
integer bn_i;

task wr1;
	begin
		fifo_write(wn);
		wn = wn + 1;
	end
endtask

task rd1(input [511:0] nm);
	begin
		fifo_read();
		checker(nm, rdata, rn);
		rn = rn + 1;
	end
endtask

task wait_wr(input integer n);
	begin
		repeat (n) @(negedge wr_clk);
	end
endtask

task wait_rd(input integer n);
	begin
		repeat (n) @(negedge rd_clk);
	end
endtask

task run_test;
	begin
		wn = 1;
		rn = 1;
		for (bn_c = 0; bn_c < 3; bn_c = bn_c + 1) begin
			// fill to L-1, then the L-th word
			for (bn_i = 0; bn_i < 7; bn_i = bn_i + 1)
				wr1;
			wait_wr(2);
			checker("TC13: wr_full = 0 at 7 words", wr_full, 0);
			wr1;
			checker("TC13: wr_full = 1 at 8 words", wr_full, 1);
			wait_rd(6);

			// one read from the full FIFO, wr_full falls after the sync latency
			rd1("TC13: rdata, first read from full FIFO");
			wait_wr(6);
			checker("TC13: wr_full = 0 at 7 words after read", wr_full, 0);
			wr1;
			checker("TC13: wr_full = 1 again at 8 words", wr_full, 1);

			// drain: rd_empty only at 0 words
			wait_rd(6);
			for (bn_i = 0; bn_i < 7; bn_i = bn_i + 1) begin
				rd1("TC13: rdata in order");
				checker("TC13: rd_empty = 0 while words remain", rd_empty, 0);
			end
			rd1("TC13: rdata, last word");
			checker("TC13: rd_empty = 1 at 0 words", rd_empty, 1);
			wait_wr(6);
			checker("TC13: wr_full = 0 at 0 words", wr_full, 0);

			// one word in, one word out
			wr1;
			wait_rd(6);
			checker("TC13: rd_empty = 0 at 1 word", rd_empty, 0);
			rd1("TC13: rdata, single word");
			checker("TC13: rd_empty = 1 after the last read", rd_empty, 1);
		end
	end
endtask
