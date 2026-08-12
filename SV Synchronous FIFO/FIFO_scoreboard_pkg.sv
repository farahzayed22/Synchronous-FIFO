package FIFO_scoreboard_pkg;
    import FIFO_transaction_pkg::*;
    import shared_pkg::*;

    class FIFO_scoreboard #(parameter FIFO_WIDTH = 16, parameter FIFO_DEPTH = 8);
        logic [FIFO_WIDTH-1:0] data_out_ref;
        logic wr_ack_ref, overflow_ref, underflow_ref;
        logic full_ref, empty_ref, almostfull_ref, almostempty_ref;
        logic [FIFO_WIDTH-1:0] FIFO_Q[$];
        int size;
        function void reference_model(FIFO_transaction F_txn);
        size=FIFO_Q.size();
            if (!F_txn.rst_n) begin
                FIFO_Q.delete();
                wr_ack_ref = 0; overflow_ref = 0; underflow_ref = 0;
                data_out_ref = 0;

            end else begin
                if (F_txn.wr_en && F_txn.rd_en) begin
                    if (FIFO_Q.size() == 0) begin // Empty: Only Write occurs
                        FIFO_Q.push_back(F_txn.data_in);
                        wr_ack_ref = 1; 
                        underflow_ref = 1; 
                        overflow_ref = 0;
                        
                    end else if (FIFO_Q.size() == FIFO_DEPTH) begin // Full: Only Read occurs
                        data_out_ref = FIFO_Q.pop_front();
                        wr_ack_ref = 0; 
                        overflow_ref = 1; 
                        underflow_ref = 0;
                    end else begin // Both occur: Size stays same
                        FIFO_Q.push_back(F_txn.data_in);
                        data_out_ref = FIFO_Q.pop_front();
                        wr_ack_ref = 1; overflow_ref = 0; underflow_ref = 0;
                    end
                end 
                // write operation
                else if (F_txn.wr_en) begin
                    if (FIFO_Q.size() < FIFO_DEPTH) begin
                        FIFO_Q.push_back(F_txn.data_in);
                        wr_ack_ref = 1; overflow_ref = 0;
                    end else begin
                        wr_ack_ref = 0; overflow_ref = 1;
                    end
                    underflow_ref = 0;
                end
                // read operation
                else if (F_txn.rd_en) begin
                    if (FIFO_Q.size() > 0) begin
                        data_out_ref = FIFO_Q.pop_front();
                        underflow_ref = 0;
                    end else begin
                        underflow_ref = 1;
                    end
                    wr_ack_ref = 0; overflow_ref = 0;
                end
                else begin
                    wr_ack_ref = 0; overflow_ref = 0; underflow_ref = 0;
                end
            end
            
            full_ref = (FIFO_Q.size() == FIFO_DEPTH);
            empty_ref = (FIFO_Q.size() == 0);
            almostfull_ref= (FIFO_Q.size() == FIFO_DEPTH-1);
            almostempty_ref= (FIFO_Q.size() == 1);
        endfunction

        function void check_data(FIFO_transaction F_txn);
            reference_model(F_txn);
            if((F_txn.data_out !=data_out_ref) || (F_txn.overflow!= overflow_ref) ||
                (F_txn.underflow!= underflow_ref) || (F_txn.full !=full_ref) || (F_txn.empty != empty_ref)||
                (F_txn.wr_ack != wr_ack_ref) || (F_txn.almostfull !=almostfull_ref) || (F_txn.almostempty!= almostempty_ref))
                begin
                    error_count++;

                    $display("ERROR: Time=%t | Mismatch! data_out_ref: %0h, data_out_actual: %0h, overflow_ref: %0b, overflow_actual: %0h , underflow_ref: %0b, \
                              underflow_actual: %0h,full_ref: %0b , full_actual: %0b , empty_ref: %0b , empty_actual: %0b ,wr_ack_ref: %0b , wr_ack_actual: %0b ,\
                               almostfull_ref: %0b , almostfull_actul: %0b ,almostempty_ref: %0b , almostempty_actual: %0b",$time, data_out_ref, F_txn.data_out , overflow_ref,
                               F_txn.overflow, underflow_ref , F_txn.underflow ,full_ref ,F_txn.full , empty_ref ,F_txn.empty , wr_ack_ref , F_txn.wr_ack ,
                               almostfull_ref, F_txn.almostfull, almostempty_ref, F_txn.almostempty );
                end
            else correct_count++;
        endfunction
        function new();
            data_out_ref = 0;
            wr_ack_ref = 0;
            overflow_ref = 0;
            underflow_ref = 0;
            full_ref = 0;
            empty_ref = 1;
            almostfull_ref = 0;
            almostempty_ref = 0;
        endfunction
    endclass
endpackage

