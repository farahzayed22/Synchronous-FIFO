package FIFO_write_only_seq_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import FIFO_seq_item_pkg::*;

    class FIFO_write_only_seq extends uvm_sequence #(FIFO_seq_item);
        `uvm_object_utils(FIFO_write_only_seq) 
        
        function new(string name = "FIFO_write_only_seq"); 
            super.new(name);
        endfunction

    task body();
        repeat (1000) begin 
            req = FIFO_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {wr_en dist {1:=80, 0:=20}; rd_en == 0;});
            finish_item(req);
        end
    endtask
    endclass
endpackage