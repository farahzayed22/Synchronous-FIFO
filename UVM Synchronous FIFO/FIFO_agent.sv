package FIFO_agent_pkg;
    import FIFO_driver_pkg::*;
    import FIFO_monitor_pkg::*;
    import FIFO_sequencer_pkg::*;
    import FIFO_config_obj_pkg::*;
    import FIFO_seq_item_pkg::*;
    import uvm_pkg::*;
        `include "uvm_macros.svh"
    
    class FIFO_agent extends uvm_agent;
        `uvm_component_utils(FIFO_agent)

        FIFO_driver agt_dv;
        FIFO_monitor agt_mon;
        FIFO_sequencer agt_sqr;
        FIFO_config_obj agt_cnfg_ob;
        uvm_analysis_port #(FIFO_seq_item) agt_ap;

        function new(string name="FIFO_agent",uvm_component parent=null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt_dv=FIFO_driver::type_id::create("agt_dv",this);
            agt_mon=FIFO_monitor::type_id::create("agt_mon",this);
            agt_sqr=FIFO_sequencer::type_id::create("agt_sqr",this);
            agt_ap=new("agt_ap",this);

            if(!uvm_config_db#(FIFO_config_obj)::get(this,"","CFG",agt_cnfg_ob))
                `uvm_fatal("agent build_phase","unable to get configuration object")
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt_dv.FIFO_driver_vif= agt_cnfg_ob.FIFO_config_vif;
            agt_mon.FIFO_monitor_vif= agt_cnfg_ob.FIFO_config_vif;
            agt_dv.seq_item_port.connect(agt_sqr.seq_item_export);
            agt_mon.mon_ap.connect(agt_ap);
        endfunction
    endclass

endpackage