read_libs /home/install/FOUNDRY/digital/90nm/dig/lib/slow.lib
read_hdl csa.v
elaborate 
read_sdc HC.sdc
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium
syn_generic
syn_map
syn_opt
report_timing > csa_timing.rep
report_area > csa_area.rep
report_power > csa_power.rep
write_hdl > csa_netlist.v
write_sdc > csa_sdc.sdc

