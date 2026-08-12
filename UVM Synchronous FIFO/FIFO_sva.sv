module FIFO_sva #(parameter FIFO_WIDTH = 16,parameter FIFO_DEPTH = 8)
(
    input [FIFO_WIDTH-1:0] data_in,
    input clk,
    input rst_n, wr_en, rd_en,
    input [FIFO_WIDTH-1:0] data_out,
    input wr_ack, overflow, underflow,
    input full, empty, almostfull, almostempty,
    input [$clog2(FIFO_DEPTH)-1:0] wr_ptr, rd_ptr,
	input [$clog2(FIFO_DEPTH):0] count
);

		always_comb begin
			if (!rst_n) begin
				
				a_reset_count: assert final (count == 0)
					else $error("Assertion Failed: count is %0d instead of 0 during reset", count);
					
				a_reset_flags: assert final (empty == 1 && full == 0)
					else $error("Assertion Failed: Flags not initialized during reset");
					
				a_reset_ptrs: assert final (wr_ptr == 0 && rd_ptr == 0)
					else $error("Assertion Failed: Pointers not cleared during reset");
			end
		end

        property p_wr_ack;
            @(posedge clk) disable iff(!rst_n)
            (wr_en && !full) |=> wr_ack;
        endproperty
        assert_wr_ack: assert property(p_wr_ack);
        cover_wr_ack: cover property(p_wr_ack);
      
        property p_overflow;
            @(posedge clk) disable iff(!rst_n)
            (full && wr_en) |=> overflow;
        endproperty
        assert_overflow: assert property(p_overflow);
        cover_overflow: cover property(p_overflow);
        
        property p_underflow;
            @(posedge clk) disable iff(!rst_n)
            (empty && rd_en) |=> underflow;
        endproperty
        assert_underflow: assert property(p_underflow);
        cover_underflow: cover property(p_underflow);
        
		property p_full;
			@(posedge clk) disable iff(!rst_n) 
			(count == FIFO_DEPTH) |-> full;
		endproperty
        assert_full:  assert property (p_full);
		cover_full: cover property (p_full);

		property p_empty;
		    @(posedge clk) disable iff(!rst_n)
            (count == 0) |-> empty;
		endproperty
        assert_empty: assert property (p_empty);
        cover_empty: cover property(p_empty);
        
        property p_almostfull;
			@(posedge clk) disable iff(!rst_n)
			(count == FIFO_DEPTH - 1) |-> (almostfull);
		endproperty
        assert_almostfull: assert property(p_almostfull);
		cover_almostfull: cover property(p_almostfull);

		property p_almostempty;
		     @(posedge clk) disable iff(!rst_n)
			 (count==1)|->(almostempty);
		endproperty
		assert_almostempty: assert property(p_almostempty);
		cover_almostempty:cover property(p_almostempty);
        
		property p_wr_ptr_wrap;
			@(posedge clk) disable iff(!rst_n)
			(wr_en && count < FIFO_DEPTH) |=> (wr_ptr == ($past(wr_ptr)+1)%FIFO_DEPTH);
		endproperty
		assert_wr_ptr_wrap: assert property(p_wr_ptr_wrap);
		cover_wr_ptr_wrap:  cover property(p_wr_ptr_wrap);

		property p_rd_ptr_wrap;
			@(posedge clk) disable iff(!rst_n)
			(rd_en && count > 0) |=> (rd_ptr == ($past(rd_ptr)+1)%FIFO_DEPTH);
		endproperty
		assert_rd_ptr_wrap: assert property(p_rd_ptr_wrap);
		cover_rd_ptr_wrap:  cover property(p_rd_ptr_wrap);
        
		property p_wr_ptr_max;
		@(posedge clk) disable iff(!rst_n)
		wr_ptr < FIFO_DEPTH;
		endproperty
		assert_wr_ptr_max: assert property(p_wr_ptr_max);
		cover_wr_ptr_max:  cover property(p_wr_ptr_max);

		property p_rd_ptr_max;
			@(posedge clk) disable iff(!rst_n)
			rd_ptr < FIFO_DEPTH;
		endproperty
		assert_rd_ptr_max: assert property(p_rd_ptr_max);
		cover_rd_ptr_max:  cover property(p_rd_ptr_max);

		property p_count_max;
			@(posedge clk) disable iff(!rst_n)
			count <= FIFO_DEPTH; // Count can be equal to DEPTH when full
		endproperty
		assert_count_max: assert property(p_count_max);
		cover_count_max:  cover property(p_count_max);
endmodule