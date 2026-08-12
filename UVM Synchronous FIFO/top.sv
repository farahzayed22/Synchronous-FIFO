import FIFO_test_pkg::*;
import shared_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh"

module top;
  bit clk;
  always #5 clk=~clk;
  
  FIFO_if  FIFOif(clk);
  FIFO  DUT (
     .data_in(FIFOif.data_in),
     .wr_en(FIFOif.wr_en),
     .rd_en(FIFOif.rd_en),
     .clk(FIFOif.clk),
     .rst_n(FIFOif.rst_n),
     .full(FIFOif.full),
     .empty(FIFOif.empty),
     .almostfull(FIFOif.almostfull),
     .almostempty(FIFOif.almostempty),
     .wr_ack(FIFOif.wr_ack),
     .overflow(FIFOif.overflow),
     .underflow(FIFOif.underflow),
     .data_out(FIFOif.data_out)
  );
  
  bind FIFO FIFO_sva FIFO_assert_inst (
    .data_in(FIFOif.data_in),
     .wr_en(FIFOif.wr_en),
     .rd_en(FIFOif.rd_en),
     .clk(FIFOif.clk),
     .rst_n(FIFOif.rst_n),
     .full(FIFOif.full),
     .empty(FIFOif.empty),
     .almostfull(FIFOif.almostfull),
     .almostempty(FIFOif.almostempty),
     .wr_ack(FIFOif.wr_ack),
     .overflow(FIFOif.overflow),
     .underflow(FIFOif.underflow),
     .data_out(FIFOif.data_out),
     .wr_ptr(wr_ptr), 
     .rd_ptr(rd_ptr),
     .count(count)
     );
  always_comb begin
        if (!FIFOif.rst_n) begin
            a_reset_async: assert final (FIFOif.empty && !FIFOif.full && !FIFOif.wr_ack && !FIFOif.overflow &&
                                         !FIFOif.almostfull && !FIFOif.almostempty && !FIFOif.underflow && !FIFOif.data_out)
                else $error("Asynchronous reset failed to initialize FIFO flags in top!");
    
        end

    end
  initial begin
    uvm_config_db #(virtual FIFO_if)::set(null,"uvm_test_top","FIFOif",FIFOif);
    run_test("FIFO_test");
  end
endmodule 

