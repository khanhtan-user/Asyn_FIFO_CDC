// TC26: parameter configurations with random traffic  - Vplan items 8.1 to 8.3, 8.4 and 9.2
//
// The FIFO parameters are fixed at compile time, so this test builds one extra
// DUT per configuration inside the testbench (generate loop) and runs all of
// them in the same simulation, sharing the testbench clocks and resets:
//   - indexes 0..4 : the 5 valid configurations of the design spec (Table 6):
//                    DATA_WIDTH x FIFO_DEPTH = 8x8, 8x16, 16x16, 32x32, 32x64
//   - indexes 5..7 : 3 random (ADDR_WIDTH, DATA_WIDTH) pairs, drawn once with
//                    ADDR_WIDTH in 2..6 and DATA_WIDTH in 1..32.
// To try other pairs, edit the two functions cfg_aw / cfg_dw (and NCFG).
//
// Each configuration runs, with its own reference model:
//   1. directed: fill to FIFO_DEPTH (full only on the last word), 2 overflow
//      attempts (rejected), drain (empty only on the last word), pointer checks
//   2. 4000 random words in 4 traffic phases (writer faster, reader faster,
//      both fast, balanced)
// ADDR_WIDTH = 1 is not a valid configuration (not in Table 6); the RTL rejects
// it at elaboration (part select wq2_rdptr[-1:0]).

localparam NCFG   = 8;
localparam TARGET = 4000;

function integer cfg_aw;
	input integer i;
	begin
		case (i)
			0: cfg_aw = 3;
			1: cfg_aw = 4;
			2: cfg_aw = 4;
			3: cfg_aw = 5;
			4: cfg_aw = 6;
			5: cfg_aw = 2;
			6: cfg_aw = 5;
			7: cfg_aw = 3;
			default: cfg_aw = 0;
		endcase
	end
endfunction

function integer cfg_dw;
	input integer i;
	begin
		case (i)
			0: cfg_dw = 8;
			1: cfg_dw = 8;
			2: cfg_dw = 16;
			3: cfg_dw = 32;
			4: cfg_dw = 32;
			5: cfg_dw = 5;
			6: cfg_dw = 5;
			7: cfg_dw = 16;
			default: cfg_dw = 0;
		endcase
	end
endfunction

reg     pc_go    = 0;
reg     pc_force = 0;
integer pc_ndone = 0;
integer pc_aw      [0:NCFG-1];
integer pc_dw      [0:NCFG-1];
integer pc_words   [0:NCFG-1];
integer pc_expect  [0:NCFG-1];
integer pc_dir_err [0:NCFG-1];
integer pc_mism    [0:NCFG-1];
integer pc_over    [0:NCFG-1];
integer pc_under   [0:NCFG-1];
integer pc_fullerr [0:NCFG-1];
integer pc_emptyerr[0:NCFG-1];
integer pc_gray_err[0:NCFG-1];
integer pc_missed  [0:NCFG-1];

genvar gi;
generate
for (gi = 0; gi < NCFG; gi = gi + 1) begin : cfg
	localparam AW    = cfg_aw(gi);
	localparam DW    = cfg_dw(gi);
	localparam DEPTH = 1 << AW;

	reg              c_wr_inc = 0;
	reg              c_rd_inc = 0;
	reg  [DW-1:0]    c_wdata  = 0;
	wire             c_full;
	wire             c_empty;
	wire [DW-1:0]    c_rdata;

	async_fifo_top #(.ADDR_WIDTH(AW), .DATA_WIDTH(DW)) u (
		.wr_clk   (wr_clk),   .wr_rst_n (wr_rst_n), .wr_inc (c_wr_inc),
		.wdata    (c_wdata),  .wr_full  (c_full),
		.rd_clk   (rd_clk),   .rd_rst_n (rd_rst_n), .rd_inc (c_rd_inc),
		.rdata    (c_rdata),  .rd_empty (c_empty)
	);

	wire c_wacc = c_wr_inc && !c_full;
	wire c_racc = c_rd_inc && !c_empty;

	// ---- reference model (circular buffer) ----
	reg              m_en = 0;
	reg  [DW-1:0]    m [0:255];
	reg  [DW-1:0]    m_exp = 0;
	reg              m_pend = 0;
	integer          wcnt = 0, rcnt = 0;
	integer          mism = 0, over = 0, under = 0, fullerr = 0, emptyerr = 0;
	integer          dir_err = 0, gray_err = 0;
	integer          hist [0:DEPTH];
	integer          occ;

	always @(posedge wr_clk) begin
		if (m_en && c_wacc) begin
			m[wcnt % 256] = c_wdata;
			wcnt = wcnt + 1;
			if ((wcnt - rcnt) > DEPTH) over = over + 1;
		end
	end

	always @(posedge rd_clk) begin
		if (m_en) begin
			if (m_pend && (c_rdata !== m_exp)) mism = mism + 1;
			m_pend = c_racc;
			if (c_racc) begin
				if (rcnt >= wcnt) under = under + 1;
				m_exp = m[rcnt % 256];
				rcnt  = rcnt + 1;
			end
		end
	end

	always @(negedge wr_clk) begin
		if (m_en) begin
			occ = wcnt - rcnt;
			if (occ == DEPTH && !c_full) fullerr = fullerr + 1;
			if (occ >= 0 && occ <= DEPTH) hist[occ] = hist[occ] + 1;
		end
	end

	always @(negedge rd_clk) begin
		if (m_en) begin
			if ((wcnt - rcnt) == 0 && !c_empty) emptyerr = emptyerr + 1;
		end
	end

	// ---- gray pointers must change one bit at a time ----
	reg [AW:0] gw_prev = 0, gr_prev = 0, gdiff;
	always @(u.gray_wr_ptr) begin
		gdiff = u.gray_wr_ptr ^ gw_prev;
		if (m_en && (gdiff & (gdiff - 1)) != 0) gray_err = gray_err + 1;
		gw_prev = u.gray_wr_ptr;
	end
	always @(u.gray_rd_ptr) begin
		gdiff = u.gray_rd_ptr ^ gr_prev;
		if (m_en && (gdiff & (gdiff - 1)) != 0) gray_err = gray_err + 1;
		gr_prev = u.gray_rd_ptr;
	end

	// ---- random traffic, only while c_rand = 1 ----
	reg      c_rand = 0;
	integer  seed   = 32'h0C0FFEE + 7919*gi;
	integer  pw, pr;

	always @(negedge wr_clk) begin
		if (c_rand) begin
			if (wcnt < TARGET + DEPTH) begin
				case (((wcnt - DEPTH) * 4) / TARGET)
					0: pw = 90;
					1: pw = 30;
					2: pw = 95;
					default: pw = 50;
				endcase
				c_wdata  = $random(seed);
				c_wr_inc = (({$random(seed)} % 100) < pw);
			end
			else c_wr_inc = 0;
		end
	end

	always @(negedge rd_clk) begin
		if (c_rand) begin
			if (rcnt < TARGET + DEPTH) begin
				case (((rcnt - DEPTH) * 4) / TARGET)
					0: pr = 30;
					1: pr = 90;
					2: pr = 95;
					default: pr = 50;
				endcase
				c_rd_inc = (({$random(seed)} % 100) < pr);
			end
			else c_rd_inc = 0;
		end
	end

	// ---- directed part, then random part, then export the results ----
	integer k;
	reg [DW-1:0] dpat;
	initial begin
		for (k = 0; k <= DEPTH; k = k + 1) hist[k] = 0;
		wait (pc_go);
		m_en = 1;
		if (c_full !== 1'b0 || c_empty !== 1'b1 || u.wr_bin !== 0 || u.rd_bin !== 0)
			dir_err = dir_err + 1;

		// fill: wr_inc held, full only after the DEPTH-th word
		@(negedge wr_clk);
		for (k = 1; k <= DEPTH; k = k + 1) begin
			dpat     = $random(seed);
			c_wdata  = dpat;
			c_wr_inc = 1;
			@(negedge wr_clk);
			if (k <  DEPTH && c_full !== 1'b0) dir_err = dir_err + 1;
			if (k == DEPTH && c_full !== 1'b1) dir_err = dir_err + 1;
		end
		// 2 overflow attempts, must be rejected
		c_wdata = ~c_wdata;
		@(negedge wr_clk);
		@(negedge wr_clk);
		c_wr_inc = 0;
		if (u.wr_bin !== DEPTH) dir_err = dir_err + 1;
		if (wcnt !== DEPTH)     dir_err = dir_err + 1;

		// drain: rd_inc held, empty only after the DEPTH-th word
		repeat (6) @(negedge rd_clk);
		@(negedge rd_clk);
		for (k = 1; k <= DEPTH; k = k + 1) begin
			c_rd_inc = 1;
			@(negedge rd_clk);
			if (k <  DEPTH && c_empty !== 1'b0) dir_err = dir_err + 1;
			if (k == DEPTH && c_empty !== 1'b1) dir_err = dir_err + 1;
		end
		c_rd_inc = 0;
		if (u.rd_bin !== DEPTH) dir_err = dir_err + 1;
		repeat (6) @(negedge wr_clk);

		// random part
		c_rand = 1;
		wait ((wcnt >= TARGET + DEPTH && rcnt >= TARGET + DEPTH) || pc_force);
		c_rand   = 0;
		c_wr_inc = 0;
		c_rd_inc = 0;
		repeat (4) @(posedge rd_clk);
		#1;

		pc_aw[gi]       = AW;
		pc_dw[gi]       = DW;
		pc_words[gi]    = rcnt;
		pc_expect[gi]   = TARGET + DEPTH;
		pc_dir_err[gi]  = dir_err;
		pc_mism[gi]     = mism;
		pc_over[gi]     = over;
		pc_under[gi]    = under;
		pc_fullerr[gi]  = fullerr;
		pc_emptyerr[gi] = emptyerr;
		pc_gray_err[gi] = gray_err;
		pc_missed[gi]   = 0;
		for (k = 0; k <= DEPTH; k = k + 1)
			if (hist[k] == 0) pc_missed[gi] = pc_missed[gi] + 1;
		pc_ndone = pc_ndone + 1;
	end
end
endgenerate

// watchdog: a broken configuration must not hang the regression
initial begin
	wait (pc_go);
	#1000000;	// 1 ms, about 7 times the normal run time (about 140 us)
	if (pc_ndone != NCFG) begin
		$display("FAIL param_random_test WATCHDOG: only %0d of %0d configurations finished, Time = %0t", pc_ndone, NCFG, $time);
		error_count = error_count + 1;
		pc_force = 1;
	end
end

integer pt_i;
task run_test;
	begin
		pc_go = 1;
		wait (pc_ndone == NCFG || pc_force);
		#10;
		for (pt_i = 0; pt_i < NCFG; pt_i = pt_i + 1) begin
			$display("INFO configuration %0d: ADDR_WIDTH = %0d (FIFO_DEPTH = %0d), DATA_WIDTH = %0d",
			         pt_i, pc_aw[pt_i], 1 << pc_aw[pt_i], pc_dw[pt_i]);
			checker("TC26: directed fill / overflow / drain checks", pc_dir_err[pt_i], 0);
			checker("TC26: words read", pc_words[pt_i], pc_expect[pt_i]);
			checker("TC26: rdata mismatches vs written data", pc_mism[pt_i], 0);
			checker("TC26: overflow events", pc_over[pt_i], 0);
			checker("TC26: underflow events", pc_under[pt_i], 0);
			checker("TC26: wr_full = 0 while full", pc_fullerr[pt_i], 0);
			checker("TC26: rd_empty = 0 while empty", pc_emptyerr[pt_i], 0);
			checker("TC26: gray pointer multi-bit changes", pc_gray_err[pt_i], 0);
			checker("TC26: occupancy values never visited", pc_missed[pt_i], 0);
		end
	end
endtask
