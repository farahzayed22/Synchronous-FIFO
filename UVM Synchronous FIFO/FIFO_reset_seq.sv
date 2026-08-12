package FIFO_reset_seq_pkg;

    import uvm_pkg::*;
        `include "uvm_macros.svh"
    import FIFO_seq_item_pkg::*;
 
    class FIFO_reset_seq extends uvm_sequence #(FIFO_seq_item);
        `uvm_object_utils(FIFO_reset_seq)

        FIFO_seq_item reset_seq_item;

        function new(string name="FIFO_reset_seq");
            super.new(name);
        endfunction

        task body;
            reset_seq_item=FIFO_seq_item::type_id::create("reset_seq_item");
                start_item(reset_seq_item);
                    reset_seq_item.rst_n = 0;
                    reset_seq_item.data_in = 0;
                    reset_seq_item.wr_en = 0;
                    reset_seq_item.rd_en = 0;
                    
                finish_item(reset_seq_item);
            
        endtask
    endclass
endpackage