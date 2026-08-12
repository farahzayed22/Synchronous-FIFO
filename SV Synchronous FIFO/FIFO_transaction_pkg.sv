package FIFO_transaction_pkg;

    class FIFO_transaction #(parameter FIFO_WIDTH = 16,parameter FIFO_DEPTH = 8);
        //inputs
        rand logic [FIFO_WIDTH-1:0] data_in;
        rand logic rst_n, wr_en, rd_en;
        //outputs
        logic [FIFO_WIDTH-1:0] data_out;
        logic wr_ack, overflow;
        logic full, empty, almostfull, almostempty, underflow;

        int RD_EN_ON_DIST;
        int WR_EN_ON_DIST;

        function new(int rd_dist = 30, int wr_dist = 70);
            this.RD_EN_ON_DIST = rd_dist;
            this.WR_EN_ON_DIST = wr_dist;
        endfunction
        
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