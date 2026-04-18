read_libs /home/install/FOUNDRY/digital/90nm/dig/lib/slow.lib
read_hdl black_gray_cells.v
read_hdl csa.v
read_hdl han_carlson_40.v
elaborate han_carlson_40
read_sdc HC.sdc
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium
syn_generic
syn_map
syn_opt
report_timing > HC_timing.rep
report_area > HC_area.rep
report_power > HC_power.rep
write_hdl > HC_netlist.v
write_sdc > HC_sdc.sdc

