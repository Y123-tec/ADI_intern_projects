vlib work
vlog enum_pkg.sv interface.sv  ALU_16bit.sv transaction.sv generator.sv driver.sv monitor.sv scoreboard.sv enviroment.sv top.sv
vsim +define+SVA_ON -vopt -voptargs=+acc work.tb
add wave -position insertpoint  \
sim:/tb/tb_intf/clk \
sim:/tb/tb_intf/A \
sim:/tb/tb_intf/B \
sim:/tb/tb_intf/reset_n \
sim:/tb/tb_intf/ALU_fun \
sim:/tb/tb_intf/ALU_out \
sim:/tb/tb_intf/carry_flag \
sim:/tb/tb_intf/logic_flag \
sim:/tb/tb_intf/arith_flag \
sim:/tb/tb_intf/shift_flag \
sim:/tb/tb_intf/cmp_flag
run -all
