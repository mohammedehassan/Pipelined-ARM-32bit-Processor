# Full-processor simulation (run from this folder: vsim -do run.do)
vlib work
vlog -sv +incdir+../rtl ../rtl/imem.sv ../rtl/adder.sv ../rtl/mux2.sv ../rtl/if_id_reg.sv ../tb/Grand_exam.sv
vsim work.Alpha_test
do wave.do
run 700
