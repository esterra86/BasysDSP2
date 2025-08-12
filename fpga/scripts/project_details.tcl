# Copyright (C) 2023  AGH University of Science and Technology
# MTM UEC2
# Author: Piotr Kaczmarczyk
#
# Description:
# Project detiles required for generate_bitstream.tcl
# Make sure that project_name, top_module and target are correct.
# Provide paths to all the files required for synthesis and implementation.
# Depending on the file type, it should be added in the corresponding section.
# If the project does not use files of some type, leave the corresponding section commented out.

#-----------------------------------------------------#
#                   Project details                   #
#-----------------------------------------------------#
# Project name                                  -- EDIT
set project_name BasysDSP

# Top module name                               -- EDIT
set top_module basys3

# FPGA device
set target xc7a35tcpg236-1

#-----------------------------------------------------#
#                    Design sources                   #
#-----------------------------------------------------#
# Specify .xdc files location                   -- EDIT
set xdc_files {
    constraints/basys3.xdc
    constraints/clk_100_40.xdc
    constraints/clk_100_40_late.xdc
}

# Specify SystemVerilog design files location   -- EDIT
set sv_files {
    ../rtl/timing/display_param.sv 
    ../rtl/timing/display_if.sv 
    ../rtl/timing/rgb_if.sv 
    ../rtl/timing/delay_timing.sv 
    ../rtl/timing/delay.sv 
    ../rtl/timing/timing_display_signals.sv 
    ../rtl/timing/draw_bg.sv 
    ../rtl/timing/posedge_detector.sv 
    ../rtl/bram/bram1.sv 
    ../rtl/bram/bram2.sv 
    ../rtl/lb/read_lb.sv 
    ../rtl/sint8_to_uint8.sv 
    ../rtl/cordic_write.sv 
    ../rtl/cordic_display.sv 
    ../rtl/top.sv 
    rtl/basys3.sv
}

# Specify Verilog design files location         -- EDIT
set verilog_files {
    rtl/clk_100_40.v
    rtl/clk_100_40_clk_wiz.v
}

# Specify VHDL design files location            -- EDIT
set vhdl_files {
    ../rtl/cordic/cordic_1.vhd
    ../rtl/cordic/Controlled_Phase_Generator.vhd
}

# Specify files for a memory initialization     -- EDIT
# set mem_files {
#    path/to/file.data
# }
