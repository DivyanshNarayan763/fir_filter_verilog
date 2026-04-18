read_libs /home/install/FOUNDRY/digital/90nm/dig/lib/slow.lib
read_hdl black_gray_cells.v
read_hdl han_carlson_40.v
read_hdl booth_mult.v
read_hdl csa.v
read_hdl fir_top.v
elaborate fir_filter_31tap_sym
read_sdc fir_top.sdc
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium
syn_generic
syn_map
syn_opt
report_timing > FIR_timing.rep
report_area > FIR_area.rep
report_power > FIR_power.rep
write_hdl > FIR_netlist.v
write_sdc > FIR_sdc.sdc
gui_show

