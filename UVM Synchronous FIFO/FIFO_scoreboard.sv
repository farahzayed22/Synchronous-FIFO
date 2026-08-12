package FIFO_scoreboard_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import FIFO_seq_item_pkg::*;
    import shared_pkg::*;
    class FIFO_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(FIFO_scoreboard)
       
        uvm_analysis_export #(FIFO_seq_item) sb_export;
        uvm_tlm_analysis_fifo #(FIFO_seq_item) sb_fifo;
        FIFO_seq_item seq_item_sb;
        
        parameter FIFO_WIDTH = 16;
        parameter FIFO_DEPTH = 8;
        logic [FIFO_WIDTH-1:0] data_out_ref;
        logic wr_ack_ref, overflow_ref, underflow_ref;
        logic full_ref, empty_ref, almostfull_ref, almostempty_ref;
        logic [FIFO_WIDTH-1:0] FIFO_Q[$];
        int size;
        
        
        function new(string name = "FIFO_scoreboard", uvm_component parent = null);
            super.new(name, parent);
            data_out_ref = 0;
            wr_ack_ref = 0;
            overflow_ref = 0;
            underflow_ref = 0;
            full_ref = 0;
            empty_ref = 1;
            almostfull_ref = 0;
            almostempty_ref = 0;
        endfunction
        
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            sb_export = new("sb_export", this);
            sb_fifo = new("sb_fifo", this);
        endfunction
        
        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            sb_export.connect(sb_fifo.analysis_export);
        endfunction
        
        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                sb_fifo.get(seq_item_sb);
                check_data(seq_item_sb);
                
            end
        endtask

        function void reference_model(FIFO_seq_item item);
        size=FIFO_Q.size();
            if (!item.rst_n) begin
                FIFO_Q.delete();
                wr_ack_ref = 0; overflow_ref = 0; underflow_ref = 0;
                data_out_ref = 0;

            end else begin
                if (item.wr_en && item.rd_en) begin
                    if (FIFO_Q.size() == 0) begin // Empty: Only Write occurs
                        FIFO_Q.push_back(item.data_in);
                        wr_ack_ref = 1; 
                        underflow_ref = 1; 
                        overflow_ref = 0;
                        
                    end else if (FIFO_Q.size() == FIFO_DEPTH) begin // Full: Only Read occurs
                        data_out_ref = FIFO_Q.pop_front();
                        wr_ack_ref = 0; 
                        overflow_ref = 1; 
                        underflow_ref = 0;
                    end else begin // Both occur: Size stays same
                        FIFO_Q.push_back(item.data_in);
                        data_out_ref = FIFO_Q.pop_front();
                        wr_ack_ref = 1; overflow_ref = 0; underflow_ref = 0;
                    end
                end 
                // write operation
                else if (item.wr_en) begin
                    if (FIFO_Q.size() < FIFO_DEPTH) begin
                        FIFO_Q.push_back(item.data_in);
                        wr_ack_ref = 1; overflow_ref = 0;
                    end else begin
                        wr_ack_ref = 0; overflow_ref = 1;
                    end
                    underflow_ref = 0;
                end
                // read operation
                else if (item.rd_en) begin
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

        
        function void check_data(FIFO_seq_item item);
            reference_model(item);
            if((item.data_out !=data_out_ref) || (item.overflow!= overflow_ref) ||
                (item.underflow!= underflow_ref) || (item.full !=full_ref) || (item.empty != empty_ref)||
                (item.wr_ack != wr_ack_ref) || (item.almostfull !=almostfull_ref) || (item.almostempty!= almostempty_ref))
                begin
                    error_count++;

                    $display("ERROR: Time=%t | Mismatch! data_out_ref: %0h, data_out_actual: %0h, overflow_ref: %0b, overflow_actual: %0h , underflow_ref: %0b, \
                              underflow_actual: %0h,full_ref: %0b , full_actual: %0b , empty_ref: %0b , empty_actual: %0b ,wr_ack_ref: %0b , wr_ack_actual: %0b ,\
                               almostfull_ref: %0b , almostfull_actul: %0b ,almostempty_ref: %0b , almostempty_actual: %0b",$time, data_out_ref, item.data_out , overflow_ref,
                               item.overflow, underflow_ref , item.underflow ,full_ref ,item.full , empty_ref ,item.empty , wr_ack_ref , item.wr_ack ,
                               almostfull_ref, item.almostfull, almostempty_ref, item.almostempty );
                end
            else correct_count++;
        endfunction
        
        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("report_phase", $sformatf("total_success %0d", correct_count), UVM_LOW);
            `uvm_info("report_phase", $sformatf("total_fail %0d", error_count), UVM_LOW);
        endfunction
    endclass
endpackage