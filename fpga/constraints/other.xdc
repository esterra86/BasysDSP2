create_generated_clock -name bclk \
    -source [get_pins u_clk20/inst/mmcm_adv_inst/CLKOUT0] \
    -divide_by 20 \
    [get_pins u_bclk/clk_out_reg/Q]
