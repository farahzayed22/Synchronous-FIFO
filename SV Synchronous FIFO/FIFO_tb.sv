import FIFO_transaction_pkg::*;
import shared_pkg::*;
module FIFO_tb(FIFO_interface.TEST FIFO_if);
    FIFO_transaction F_txn;
    initial begin
        F_txn = new();
        FIFO_if.data_in=0;
        FIFO_if.wr_en=0;
        FIFO_if.rd_en=0;
        assert_reset;
        repeat (10000) begin 
            assert(F_txn.randomize());
            @(negedge FIFO_if.clk);
            FIFO_if.rst_n  = F_txn.rst_n;
            FIFO_if.wr_en  = F_txn.wr_en;
            FIFO_if.rd_en  = F_txn.rd_en;
            FIFO_if.data_in = F_txn.data_in;
            capture_sample;
        end
 
        test_finished = 1;

    end
    task assert_reset;
        FIFO_if.rst_n = 0;
         capture_sample;
        @(negedge FIFO_if.clk);
        FIFO_if.rst_n = 1; 
        capture_sample;
    endtask

    task capture_sample;
        @(posedge FIFO_if.clk);
        #1 ->sampling_event; 
    endtask
endmodule

