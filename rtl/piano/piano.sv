module piano #(
    parameter YPOS = 1,
    parameter XPOS=10
) (
    input logic clk_sys, clk_display, rst,
    input logic sys_hsync,sys_vsync,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint,
    input logic [11:0] m_x, m_y,
    input logic m_left,
    output logic [4:0] btn,
    output logic pressed    

);
    

piano_display  #(.YPOS(YPOS),.XPOS(XPOS)) u_display (
    .clk_sys, .clk_display, .rst,
    .sys_hsync,.sys_vsync,
    .btn,
    .in_time,
    .out_time,
    .in_paint,
    .out_paint,
    .pressed

);

piano_cntl #( .XPOS(XPOS), .YPOS(YPOS)) u_cntl (
    .clk(clk_sys), .rst, 
    .sys_vsync,
    .m_x,
    .m_y,
    .m_left,
    .btn,
    .pressed
);

endmodule