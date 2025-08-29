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
    constraints/clk20_48_late.xdc
    constraints/clk20_48.xdc
    constraints/clk_100_40_late.xdc
    constraints/clk_100_40.xdc
    constraints/other.xdc
}

# Specify SystemVerilog design files location   -- EDIT
#../rtl/timing/display_param.sv 
    #../rtl/timing/display_if.sv 
    #../rtl/timing/rgb_if.sv 
    #../rtl/timing/delay_timing.sv 
    #../rtl/timing/delay.sv 
    #../rtl/timing/timing_display_signals.sv 
    #../rtl/timing/draw_bg.sv 
    #../rtl/timing/posedge_detector.sv 
    #../rtl/cordic/cordic_wrapper.sv 
    #../rtl/cordic/cordic_display.sv 
    #../rtl/convert/sint8_to_uint8.sv 
    #../rtl/top.sv 
    # ../rtl/mic/freq_div.sv
set sv_files {
    ../rtl/serializer.sv \
    ../rtl/timing/posedge_detector.sv \
    ../rtl/mic/freq_div_neg.sv \
    ../rtl/mic/freq_div_pos.sv \
    ../rtl/cordic/cordic_wrapper_v2.sv \
    ../rtl/convert/q6_to_16pcm.sv \
    ../rtl/top.sv \
    rtl/basys3.sv
}

# Specify Verilog design files location         -- EDIT
set verilog_files {
    rtl/clk20_48_clk_wiz.v
    rtl/clk20_48.v
    rtl/clk_100_40_clk_wiz.v
    rtl/clk_100_40.v
}

# Specify VHDL design files location            -- EDIT
set vhdl_files {
    ../rtl/cordic/cordic_1.vhd
    ../rtl/cordic/Controlled_Phase_Generator.vhd
    ../rtl/bram/ram_8_256.vhd
}

# Specify files for a memory initialization     -- EDIT
# set mem_files {
#    path/to/file.data
# }
