package FIFO_read_write_seq_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import FIFO_seq_item_pkg::*;

    class FIFO_read_write_seq extends uvm_sequence #(FIFO_seq_item);
        `uvm_object_utils(FIFO_read_write_seq)
        
        function new(string name = "FIFO_read_write_seq"); 
            super.new(name); 
        endfunction

        task body();
            repeat (1000) begin
                req = FIFO_seq_item::type_id::create("req");
                start_item(req);
                
                assert(req.randomize() with {
                    wr_en dist {1:=50, 0:=50}; 
                    rd_en dist {1:=50, 0:=50};
                });
                finish_item(req);
            end
        endtask
    endclass
endpackage