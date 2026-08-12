package FIFO_monitor_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import FIFO_seq_item_pkg::*;
  class FIFO_monitor extends uvm_monitor ;
  `uvm_component_utils(FIFO_monitor)

  virtual FIFO_if FIFO_monitor_vif;
  FIFO_seq_item mn_seq_item;

  uvm_analysis_port #(FIFO_seq_item) mon_ap;
  function new(string name="FIFO_driver",uvm_component parent=null);
    super.new(name,parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon_ap=new("mon_ap",this);
    mn_seq_item=FIFO_seq_item::type_id::create("mn_seq_item");
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
      forever begin   
          @(negedge FIFO_monitor_vif.clk) ;
          mn_seq_item.data_in=FIFO_monitor_vif.data_in;
          mn_seq_item.rst_n=FIFO_monitor_vif.rst_n;
          mn_seq_item.wr_en=FIFO_monitor_vif.wr_en;
          mn_seq_item.rd_en=FIFO_monitor_vif.rd_en;
          mn_seq_item.wr_ack=FIFO_monitor_vif.wr_ack;
          mn_seq_item.overflow=FIFO_monitor_vif.overflow;
          mn_seq_item.underflow=FIFO_monitor_vif.underflow;
          mn_seq_item.full=FIFO_monitor_vif.full;
          mn_seq_item.empty=FIFO_monitor_vif.empty;
          mn_seq_item.almostfull=FIFO_monitor_vif.almostfull;
          mn_seq_item.almostempty=FIFO_monitor_vif.almostempty;
          mn_seq_item.data_out = FIFO_monitor_vif.data_out;
          mon_ap.write(mn_seq_item);
          `uvm_info("monitor run_phase",mn_seq_item.convert2string_stimulus(),UVM_HIGH) 
      end
  endtask
  endclass
endpackage
