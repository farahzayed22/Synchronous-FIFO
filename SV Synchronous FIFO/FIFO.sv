module FIFO #(parameter FIFO_WIDTH = 16,parameter FIFO_DEPTH = 8)(FIFO_interface.DUT FIFO_if);

localparam max_fifo_addr = $clog2(FIFO_DEPTH);

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;
// write operation
always @(posedge FIFO_if.clk or negedge FIFO_if.rst_n) begin
	if (!FIFO_if.rst_n) begin
		wr_ptr <= 0;
		FIFO_if.overflow <= 0;
		FIFO_if.wr_ack <= 0;
	end
	else if (FIFO_if.wr_en && count < FIFO_DEPTH) begin
		mem[wr_ptr] <= FIFO_if.data_in;
		FIFO_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
		FIFO_if.overflow <= 0;
	end
	else begin 
		FIFO_if.wr_ack <= 0; 
		if (FIFO_if.full && FIFO_if.wr_en)
			FIFO_if.overflow <= 1;
		else
			FIFO_if.overflow <= 0;
	end
end
//read operation
always @(posedge FIFO_if.clk or negedge FIFO_if.rst_n) begin
    if (!FIFO_if.rst_n) begin
        rd_ptr <= 0;
        FIFO_if.data_out <= 0;
    end else if (FIFO_if.rd_en && !FIFO_if.empty) begin
        FIFO_if.data_out <= mem[rd_ptr];
        rd_ptr <= rd_ptr + 1;
    end
end

always @(posedge FIFO_if.clk or negedge FIFO_if.rst_n) begin
    if (!FIFO_if.rst_n) 
        FIFO_if.underflow <= 0;
    else 
        FIFO_if.underflow <= (FIFO_if.empty && FIFO_if.rd_en);
end
//update counter
always @(posedge FIFO_if.clk or negedge FIFO_if.rst_n) begin
	if (!FIFO_if.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({FIFO_if.wr_en, FIFO_if.rd_en} == 2'b10) && !FIFO_if.full) 
			count <= count + 1;
		else if ( ({FIFO_if.wr_en, FIFO_if.rd_en} == 2'b01) && !FIFO_if.empty)
			count <= count - 1;
        else if ({FIFO_if.wr_en, FIFO_if.rd_en} == 2'b11) begin
		if (FIFO_if.empty) 
			count <= count + 1; // Only write possible
		else if (FIFO_if.full) 
			count <= count - 1; // Only read possible
		else
			count <= count;     // Both happen, count stays same
	end
	end
end

assign FIFO_if.full = (count == FIFO_DEPTH)? 1 : 0;
assign FIFO_if.empty = (count == 0)? 1 : 0;
assign FIFO_if.almostfull = (count == FIFO_DEPTH-1)? 1 : 0; 
assign FIFO_if.almostempty = (count == 1)? 1 : 0;

// Assertions 
    `ifdef SIM
        
		always_comb begin
			if (!FIFO_if.rst_n) begin
				
				a_reset_count: assert final (count == 0)
					else $error("Assertion Failed: count is %0d instead of 0 during reset", count);
					
				a_reset_flags: assert final (FIFO_if.empty == 1 && FIFO_if.full == 0)
					else $error("Assertion Failed: Flags not initialized during reset");
					
				a_reset_ptrs: assert final (wr_ptr == 0 && rd_ptr == 0)
					else $error("Assertion Failed: Pointers not cleared during reset");
			end
		end
      
        property p_wr_ack;
            @(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
            (FIFO_if.wr_en && !FIFO_if.full) |=> FIFO_if.wr_ack;
        endproperty
        assert_wr_ack: assert property(p_wr_ack);
        cover_wr_ack: cover property(p_wr_ack);
      
        property p_overflow;
            @(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
            (FIFO_if.full && FIFO_if.wr_en) |=> FIFO_if.overflow;
        endproperty
        assert_overflow: assert property(p_overflow);
        cover_overflow: cover property(p_overflow);
        
        property p_underflow;
            @(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
            (FIFO_if.empty && FIFO_if.rd_en) |=> FIFO_if.underflow;
        endproperty
        assert_underflow: assert property(p_underflow);
        cover_underflow: cover property(p_underflow);
        
		property p_full;
			@(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n) 
			(count == FIFO_DEPTH) |-> FIFO_if.full;
		endproperty
        assert_full:  assert property (p_full);
		cover_full: cover property (p_full);

		property p_empty;
		    @(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
            (count == 0) |-> FIFO_if.empty;
		endproperty
        assert_empty: assert property (p_empty);
        cover_empty: cover property(p_empty);
        
        property p_almostfull;
			@(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
			(count == FIFO_DEPTH - 1) |-> (FIFO_if.almostfull);
		endproperty
        assert_almostfull: assert property(p_almostfull);
		cover_almostfull: cover property(p_almostfull);

		property p_almostempty;
		     @(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
			 (count==1)|->(FIFO_if.almostempty)
		endproperty
		assert_almostempty: assert property(p_almostempty);
		cover_almostempty:cover property(p_almostempty);
        
		property p_wr_ptr_wrap;
			@(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
			(FIFO_if.wr_en && count < FIFO_DEPTH) |=> (wr_ptr == ($past(wr_ptr)+1)%FIFO_DEPTH);
		endproperty
		assert_wr_ptr_wrap: assert property(p_wr_ptr_wrap);
		cover_wr_ptr_wrap:  cover property(p_wr_ptr_wrap);

		property p_rd_ptr_wrap;
			@(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
			(FIFO_if.rd_en && count > 0) |=> (rd_ptr == ($past(rd_ptr)+1)%FIFO_DEPTH);
		endproperty
		assert_rd_ptr_wrap: assert property(p_rd_ptr_wrap);
		cover_rd_ptr_wrap:  cover property(p_rd_ptr_wrap);
        
		property p_wr_ptr_max;
		@(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
		wr_ptr < FIFO_DEPTH;
		endproperty
		assert_wr_ptr_max: assert property(p_wr_ptr_max);
		cover_wr_ptr_max:  cover property(p_wr_ptr_max);

		property p_rd_ptr_max;
			@(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
			rd_ptr < FIFO_DEPTH;
		endproperty
		assert_rd_ptr_max: assert property(p_rd_ptr_max);
		cover_rd_ptr_max:  cover property(p_rd_ptr_max);

		property p_count_max;
			@(posedge FIFO_if.clk) disable iff(!FIFO_if.rst_n)
			count <= FIFO_DEPTH; // Count can be equal to DEPTH when full
		endproperty
		assert_count_max: assert property(p_count_max);
		cover_count_max:  cover property(p_count_max);
    `endif
endmodule