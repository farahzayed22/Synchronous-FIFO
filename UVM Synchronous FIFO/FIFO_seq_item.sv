package FIFO_seq_item_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class FIFO_seq_item extends uvm_sequence_item;
    `uvm_object_utils(FIFO_seq_item)
        
        parameter FIFO_WIDTH = 16;
        parameter FIFO_DEPTH = 8;
        
        rand logic [FIFO_WIDTH-1:0] data_in;
        rand logic rst_n, wr_en, rd_en;
        //outputs
        logic [FIFO_WIDTH-1:0] data_out;
        logic wr_ack, overflow;
        logic full, empty, almostfull, almostempty, underflow;

        int RD_EN_ON_DIST;
        int WR_EN_ON_DIST;

        function new(string name="FIFO_seq_item", int rd_dist = 30, int wr_dist = 70);
            super.new(name);
            this.RD_EN_ON_DIST = rd_dist;
            this.WR_EN_ON_DIST = wr_dist;
        endfunction

        function string convert2string();
            return $sformatf("%s data_in: %0h,rst_n: %0b, wr_en: %0b, rd_en: %0b, wr_ack: %0b, overflow: %0b, full: %0b, empty: %0b,almostfull: %0b, almostempty: %0b, underflow: %0b,  data_out: %0h",
                          super.convert2string(),data_in, rst_n,wr_en, rd_en, wr_ack, overflow, full, empty,almostfull, almostempty,  underflow, data_out);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("data_in: %0b, rst_n: %0b, wr_en: %0b, rd_en: %0b",data_in, rst_n, wr_en, rd_en);
        endfunction
        //constraints
        //1. Assert reset less often
        constraint reset_assertion { rst_n dist {0:/5 , 1:/95}; }

        //2. Constraint the write enable 
        constraint write_enable_with_dist{
            wr_en dist{1:=WR_EN_ON_DIST , 0:=(100-WR_EN_ON_DIST)};
        }
        //3. Constraint the read enable 
        constraint read_enable_with_dist{
            rd_en dist{1:=RD_EN_ON_DIST , 0:=(100-RD_EN_ON_DIST)};
        }
    endclass

endpackage