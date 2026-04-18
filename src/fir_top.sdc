
# =========================
# CLOCK DEFINITION
# =========================
create_clock -name clk -period 20 [get_ports clk]

# Add clock uncertainty (jitter + skew margin)
set_clock_uncertainty 0.5 [get_clocks clk]

# =========================
# INPUT DELAYS
# =========================
set_input_delay 2 -clock clk [get_ports x_in]
set_input_delay 2 -clock clk [get_ports mode]

# =========================
# OUTPUT DELAYS
# =========================
set_output_delay 2 -clock clk [get_ports y_out]

# =========================
# RESET (ASYNC)
# =========================
set_false_path -from [get_ports rst]

# =========================
# ELECTRICAL CONSTRAINTS
# =========================

# Max fanout (as requested)
set_max_fanout 30 [current_design]

# Transition limit (slew)
set_max_transition 0.5 [current_design]

# Output load (approximate)
set_load 0.05 [get_ports y_out]

# Input driving cells (adjust if needed)
set_driving_cell -lib_cell INVX1 [get_ports x_in]
set_driving_cell -lib_cell INVX1 [get_ports mode]

