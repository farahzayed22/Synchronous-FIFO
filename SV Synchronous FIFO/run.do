vlib work
vlog *v +define+SIM +cover
vsim -voptargs=+acc top -cover -sv_seed random -l sim.log
run 0
add wave top/MONITOR/fifo_sb.size
add wave top/MONITOR/fifo_sb.wr_ack_ref
add wave top/MONITOR/F_txn.wr_ack
add wave top/MONITOR/fifo_sb.overflow_ref
add wave top/MONITOR/F_txn.overflow
add wave top/MONITOR/fifo_sb.underflow_ref
add wave top/MONITOR/F_txn.underflow
add wave top/MONITOR/fifo_sb.full_ref
add wave top/MONITOR/F_txn.full
add wave top/MONITOR/fifo_sb.empty_ref
add wave top/MONITOR/F_txn.empty
add wave top/MONITOR/fifo_sb.almostfull_ref
add wave top/MONITOR/F_txn.almostfull
add wave top/MONITOR/fifo_sb.almostempty_ref
add wave top/MONITOR/F_txn.almostempty
add wave top/MONITOR/F_txn.RD_EN_ON_DIST
add wave top/MONITOR/F_txn.WR_EN_ON_DIST
add wave -position insertpoint  \
sim:@FIFO_transaction__1@2.wr_en
add wave -position insertpoint  \
sim:@FIFO_transaction__1@2.rd_en
add wave -position insertpoint  \
sim:@FIFO_scoreboard__1@1.data_out_ref
add wave -position insertpoint  \
sim:@FIFO_transaction__1@2.data_out
coverage save -du FIFO top.ucdb -onexit
run -all




