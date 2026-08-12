package FIFO_test_pkg;
    import FIFO_config_obj_pkg::*;
    import FIFO_env_pkg::*;
    import FIFO_write_only_seq_pkg::*;
    import FIFO_read_write_seq_pkg::*;
    import FIFO_read_only_seq_pkg::*;
    import FIFO_reset_seq_pkg::*;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    class FIFO_test extends uvm_test;
      `uvm_component_utils(FIFO_test)

      FIFO_env env;
      FIFO_config_obj FIFO_config_obj_test;
      virtual FIFO_if FIFO_vif;
      FIFO_write_only_seq write_seq;
      FIFO_read_only_seq read_seq;
      FIFO_read_write_seq read_write_seq;
      FIFO_reset_seq reset_seq;

      function new(string name="FIFO_test", uvm_component parent =null);
        super.new(name,parent);
      endfunction

      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env=FIFO_env::type_id::create("env",this);
        FIFO_config_obj_test=FIFO_config_obj::type_id::create("FIFO_config_obj_test");
        write_seq=FIFO_write_only_seq::type_id::create("write_seq");
        read_seq=FIFO_read_only_seq::type_id::create("read_seq");
        read_write_seq=FIFO_read_write_seq::type_id::create("read_write_seq");
        reset_seq=FIFO_reset_seq::type_id::create("reset_seq");

        if(!uvm_config_db#(virtual FIFO_if)::get(this,"","FIFOif",FIFO_config_obj_test.FIFO_config_vif))
        `uvm_fatal("build phase","Test : unable to get virtual interface");

        uvm_config_db#(FIFO_config_obj)::set(this,"*","CFG",FIFO_config_obj_test);
      endfunction

      task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);

       `uvm_info("run_phase","Reset asserted", UVM_LOW);
       reset_seq.start(env.agent.agt_sqr); 
        `uvm_info("run_phase","Stimulus generation started", UVM_LOW);
       write_seq.start(env.agent.agt_sqr);
        `uvm_info("run_phase","Stimulus generation ended", UVM_LOW);
       read_seq.start(env.agent.agt_sqr);
        `uvm_info("run_phase","Stimulus generation ended", UVM_LOW);
       read_write_seq.start(env.agent.agt_sqr);
        `uvm_info("run_phase","Stimulus generation ended", UVM_LOW);
        phase.drop_objection(this);
      endtask
    endclass

endpackage 
