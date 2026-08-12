module top;
    bit clk;
    always #5 clk=~clk;

    FIFO_interface #(.FIFO_WIDTH (16),.FIFO_DEPTH(8)) FIFO_if(clk);
    FIFO #(.FIFO_WIDTH (16),.FIFO_DEPTH(8))DUT(FIFO_if);
    FIFO_tb TEST (FIFO_if);
    monitor MONITOR (FIFO_if);

    always_comb begin
        if (!FIFO_if.rst_n) begin
            a_reset_async: assert final (FIFO_if.empty && !FIFO_if.full && !FIFO_if.wr_ack && !FIFO_if.overflow &&
                                         !FIFO_if.almostfull && !FIFO_if.almostempty && !FIFO_if.underflow && !FIFO_if.data_out)
                else $error("Asynchronous reset failed to initialize FIFO flags in top!");
    
        end

    end
endmodule

