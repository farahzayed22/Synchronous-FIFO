package FIFO_driver_pkg;
  import FIFO_seq_item_pkg::*;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  class FIFO_driver extends uvm_driver #(FIFO_seq_item);
  `uvm_component_utils(FIFO_driver)

  virtual FIFO_if FIFO_driver_vif;
  FIFO_seq_item dv_seq_item;
  function new(string name="FIFO_driver",uvm_component parent=null);
    super.new(name,parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    dv_seq_item=FIFO_seq_item::type_id::create("dv_seq_item");
  endfunction
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
          FIFO_driver_vif.data_in=0;
          FIFO_driver_vif.rst_n=0;
          FIFO_driver_vif.wr_en=0;
          FIFO_driver_vif.rd_en=0;
      forever begin
        @(negedge FIFO_driver_vif.clk) ;
          seq_item_port.get_next_item(dv_seq_item);    
          FIFO_driver_vif.data_in=dv_seq_item.data_in;
          FIFO_driver_vif.rst_n=dv_seq_item.rst_n;
          FIFO_driver_vif.wr_en=dv_seq_item.wr_en;
          FIFO_driver_vif.rd_en=dv_seq_item.rd_en;
          seq_item_port.item_done();
          `uvm_info("driver run_phase",dv_seq_item.convert2string_stimulus(),UVM_HIGH) 
      end
  endtask
  endclass
endpackage
