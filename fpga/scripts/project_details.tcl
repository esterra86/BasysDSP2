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
    ../rtl/timing/display_param.sv \
    ../rtl/keyboard/keybox_param.sv \
    ../rtl/timing/display_if.sv \
    ../rtl/timing/rgb_if.sv \
    ../rtl/timing/delay_timing.sv \
    ../rtl/timing/delay.sv \
    ../rtl/timing/timing_display_signals.sv \
    ../rtl/logo/hitomezashi.sv \
    ../rtl/logo/draw_bg.sv \
    ../rtl/logo/logo.sv \
    ../rtl/timing/posedge_detector.sv \
    ../rtl/timing/in_range.sv \
    ../rtl/mouse/draw_mouse.sv \
    ../rtl/bram/rom.sv \
    ../rtl/bram/rom_bin.sv \
    ../rtl/bram/simple_reg.sv \
    ../rtl/keyboard/key_display.sv \
    ../rtl/keyboard/key_cntl.sv \
    ../rtl/keyboard/keyboard.sv \
    ../rtl/keyboard/key_pos_to_btn.sv \
    ../rtl/keyboard/box_cntl.sv \
    ../rtl/keyboard/box_display.sv \
    ../rtl/keyboard/text_box.sv \
    ../rtl/lock.sv \
    ../rtl/cnt_with_scale.sv \
    ../rtl/top.sv \
    rtl/basys3.sv
}

# Specify Verilog design files location         -- EDIT
set verilog_files {
    rtl/clk_100_40.v
    rtl/clk_100_40_clk_wiz.v
}

# Specify VHDL design files location            -- EDIT
set vhdl_files {
    ../rtl/mouse/MouseCtl.vhd 
    ../rtl/mouse/Ps2Interface.vhd 
    ../rtl/mouse/MouseDisplay.vhd 
}

# Specify files for a memory initialization     -- EDIT
 set mem_files {
    ../rtl/data/color/k5_100x132_pal.mem
    ../rtl/data/k5_100x132.mem
}
