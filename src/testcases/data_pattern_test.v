// TC23: data patterns across all cells  - Vplan item 7.1
// 9 pattern sets x 8 words: 00, FF, 55, AA, walking 1, walking 0, address,
integer ds;
integer di;
reg [W-1:0] dp_v;

function [W-1:0] dp;
	input integer s;
	input integer i;
	begin
		case (s)
			0: dp = 8'h00;
			1: dp = 8'hFF;
			2: dp = 8'h55;
			3: dp = 8'hAA;
			4: dp = 8'h01 << i;		// walking 1
			5: dp = ~(8'h01 << i);		// walking 0
			6: dp = i;			// address as data
			7: dp = ~i;			// inverted address
			default: dp = (i % 2) ? 8'hAA : 8'h55;
		endcase
	end
endfunction

task run_test;
	begin
		for (ds = 0; ds < 9; ds = ds + 1) begin
			for (di = 0; di < 8; di = di + 1)
				fifo_write(dp(ds, di));
			repeat (6) @(negedge rd_clk);
			for (di = 0; di < 8; di = di + 1) begin
				fifo_read();
				checker("TC23: word read back", rdata, dp(ds, di));
			end
			checker("TC23: rd_empty = 1 after the set", rd_empty, 1);
			repeat (6) @(negedge wr_clk);
		end
		checker("TC23: wr_bin after 72 writes (mod 16)", wr_bin, 72 % 16);
		checker("TC23: rd_bin after 72 reads (mod 16)", rd_bin, 72 % 16);
	end
endtask
