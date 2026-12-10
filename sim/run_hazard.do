# Hazard unit self-check against the 50,000 vectors in vectors.tv
vlib work
vlog -sv ../rtl/Hazard_Unit.sv
vsim -c work.tesrbench_hazard_unit
run -all
