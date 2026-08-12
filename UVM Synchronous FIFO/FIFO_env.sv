package FIFO_env_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import FIFO_agent_pkg::*;
    import FIFO_scoreboard_pkg::*;
    import FIFO_coverage_collector_pkg::*;

    class FIFO_env extends uvm_env;
    `uvm_component_utils(FIFO_env)
      FIFO_agent agent;
      FIFO_scoreboard sb;
      FIFO_coverage_collector cov;

    function new(string name="FIFO_env", uvm_component parent=null);
      super.new(name,parent);
    endfunction
      
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agent =FIFO_agent::type_id::create("agent",this);
      sb=FIFO_scoreboard::type_id::create("sb",this);
      cov=FIFO_coverage_collector::type_id::create("cov",this);
    endfunction
    
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      agent.agt_ap.connect(sb.sb_export);
      agent.agt_ap.connect(cov.cov_export);
    endfunction
    endclass
endpackage 

