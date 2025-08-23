module text_box #(
    parameters
) (
     input logic clk_sys, clk_display, rst,
    input logic sys_hsync,sys_vsync,
    input logic [3:0] btn,
    input logic pressed, m_left,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint,
    output logic [?-1:0] value_out,
    output logic start_key
);
    
    text_box_cntl #(.XPOS ,.YPOS ) u_cntl 
    (
    .rst,clk_sys,clk_display,
    .m_left,
    .x(in_time.x),
    .y(in_time.y),
    .btn,
    .pressed,
    .text
    .value_out,
    .start_key
);

    box_display #(.XPOS , .YPOS ) u_display
    (
    .clk_display, .clk_sys, .rst,
    .in_paint, 
    .x(in_time.x),
    .y(in_time.y),
    .sys_hsync, 
    .sys_vsync,
    .out_paint
);

delay_timing #(.N(1)) u_delay
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule