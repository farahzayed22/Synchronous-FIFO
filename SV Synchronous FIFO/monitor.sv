import FIFO_coverage_pkg::*;
import FIFO_scoreboard_pkg::*;
import FIFO_transaction_pkg::*;
import shared_pkg::*;
module monitor(FIFO_interface.MONITOR FIFO_if);
    
    FIFO_coverage fifo_cvg;
    FIFO_scoreboard fifo_sb;
    FIFO_transaction F_txn;
    
    initial begin
        fifo_cvg=new;
        fifo_sb=new;
        F_txn=new;

        forever begin
            @(sampling_event)
            F_txn.data_in = FIFO_if.data_in;
            F_txn.wr_en = FIFO_if.wr_en;
            F_txn.rd_en = FIFO_if.rd_en;
            F_txn.rst_n = FIFO_if.rst_n;
            F_txn.data_out = FIFO_if.data_out;
            F_txn.wr_ack = FIFO_if.wr_ack;
            F_txn.overflow = FIFO_if.overflow;
            F_txn.full = FIFO_if.full;
            F_txn.empty = FIFO_if.empty;
            F_txn.almostfull = FIFO_if.almostfull;
            F_txn.almostempty = FIFO_if.almostempty;
            F_txn.underflow = FIFO_if.underflow;
            
            fork
                begin
                    fifo_cvg.sample_data(F_txn);
                end
                begin
                    fifo_sb.check_data(F_txn);
                end
            join

            if (test_finished) begin
                $display("SIMULATION FINISHED");
                $display("Final Correct Count: %0d", correct_count);
                $display("Final Error Count:   %0d", error_count);
                $finish;
            end
        end
    end
endmodule
