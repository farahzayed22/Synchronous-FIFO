package FIFO_coverage_collector_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import FIFO_seq_item_pkg::*;

    class FIFO_coverage_collector extends uvm_component;
        `uvm_component_utils(FIFO_coverage_collector)

        uvm_analysis_export #(FIFO_seq_item) cov_export;
        uvm_tlm_analysis_fifo #(FIFO_seq_item) cov_fifo;
        FIFO_seq_item seq_item_cov;

        covergroup FIFO_cvg_gp;

                wr_en_cp: coverpoint seq_item_cov.wr_en{
                    bins high={1};
                    bins low={0};
                }    
                
                rd_en_cp: coverpoint seq_item_cov.rd_en{
                    bins high={1};
                    bins low={0};
                }

                wr_ack_cp: coverpoint seq_item_cov.wr_ack{ bins H_L[]={0,1}; }
                full_cp: coverpoint seq_item_cov.full{ 
                    bins full_to_not_full = (1 => 0);
                    
                }
                empty_cp: coverpoint seq_item_cov.empty{ 
                    bins H_L[]={0,1}; 
                    }
                almostfull_cp: coverpoint seq_item_cov.almostfull{ bins H_L[]={0,1}; }
                almostempty_cp: coverpoint seq_item_cov.almostempty{ bins H_L[]={0,1}; }
                overflow_cp: coverpoint seq_item_cov.overflow{ bins H_L[]={0,1}; }
                underflow_cp: coverpoint seq_item_cov.underflow{ bins H_L[]={0,1}; }
                //additional coverpoints 
                empty_full_transition:coverpoint seq_item_cov.full {
                    bins empty_to_full = (0 => 1); // Did we fill it up
                    bins full_to_empty = (1 => 0); // Did we clear it
                }
                // Check the pulsing of flags
                overflow_underflow_trans:coverpoint seq_item_cov.overflow {
                    bins overflow_pulse = (0 => 1 => 0);
                    bins underflow_pulse = (1 => 0 => 1);
                }
                //cross coverage
                wr_rd_ack_crs: cross wr_en_cp, rd_en_cp, wr_ack_cp{
                    //no acknowledgement without write operation
                    illegal_bins low_wr_high_ack=binsof(wr_en_cp) intersect{0} && binsof( wr_ack_cp)intersect{1};
                }
                wr_rd_full_crs:cross wr_en_cp, rd_en_cp, full_cp{
                    ignore_bins read_while_full = binsof(rd_en_cp.high) && binsof(full_cp) intersect{1};
                }
                wr_rd_empty_crs: cross wr_en_cp, rd_en_cp, empty_cp;
                wr_rd_almostfull_crs: cross wr_en_cp, rd_en_cp, almostfull_cp;
                wr_rd_almostempty_crs: cross wr_en_cp, rd_en_cp, almostempty_cp;

                wr_rd_overflow_crs: cross wr_en_cp, rd_en_cp, overflow_cp{
                    // for the overflow to be asserted the wr_en should be 1 && count= FIFO_DEPTH
                    illegal_bins low_wr_high_ov=binsof(wr_en_cp) intersect{0} && binsof(overflow_cp)intersect{1};
                }
                wr_rd_underflow_crs: cross wr_en_cp, rd_en_cp, underflow_cp{
                    // for the underflow to be asserted the rd_en should be 1 && count= 0
                    illegal_bins low_rd_high_udf=binsof(rd_en_cp) intersect{0} && binsof(underflow_cp)intersect{1};

                } 
                
            endgroup

        function new(string name = "FIFO_coverage_collector", uvm_component parent = null);
            super.new(name, parent);
             FIFO_cvg_gp=new();
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            cov_export = new("cov_export", this);
            cov_fifo = new("cov_fifo", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase); // Fixed: was super.build_phase
            cov_export.connect(cov_fifo.analysis_export);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                cov_fifo.get(seq_item_cov);
                FIFO_cvg_gp.sample();
            end
        endtask
    endclass
endpackage