package FIFO_coverage_pkg;
    import FIFO_transaction_pkg::*;
        class FIFO_coverage;
            FIFO_transaction F_cvg_txn;

            covergroup FIFO_cvg_gp;

                wr_en_cp: coverpoint F_cvg_txn.wr_en{
                    bins high={1};
                    bins low={0};
                }    
                
                rd_en_cp: coverpoint F_cvg_txn.rd_en{
                    bins high={1};
                    bins low={0};
                }

                wr_ack_cp: coverpoint F_cvg_txn.wr_ack{ bins H_L[]={0,1}; }
                full_cp: coverpoint F_cvg_txn.full{ 
                    bins full_to_not_full = (1 => 0);
                    // The Conflict: In count logic, if the FIFO is full and i perform a read-write operation (wr_en=1, rd_en=1),
                    // the count decrements. If i only perform a read, the count also decrements.
                    // so at the moment i assert the rd_en and the full flag was high ,it automatically makes a transition from low to high
                    //in the same clock cycle depending on my sampling edge.
                    
                }
                empty_cp: coverpoint F_cvg_txn.empty{ 
                    bins H_L[]={0,1}; 
                    }
                almostfull_cp: coverpoint F_cvg_txn.almostfull{ bins H_L[]={0,1}; }
                almostempty_cp: coverpoint F_cvg_txn.almostempty{ bins H_L[]={0,1}; }
                overflow_cp: coverpoint F_cvg_txn.overflow{ bins H_L[]={0,1}; }
                underflow_cp: coverpoint F_cvg_txn.underflow{ bins H_L[]={0,1}; }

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

            function new();
                FIFO_cvg_gp=new();
            endfunction

            function void sample_data(FIFO_transaction F_txn);
                F_cvg_txn=F_txn;
                FIFO_cvg_gp.sample();
            endfunction
        endclass
endpackage
