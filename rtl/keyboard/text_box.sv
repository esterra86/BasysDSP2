module text_box #(
    parameter MAX_VAL=99,
    parameter XPOS=10,
    parameter YPOS=1
) (
    input logic clk_sys, clk_display, rst,
    input logic sys_hsync,sys_vsync,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint,
    input logic [3:0] btn,
    input logic [11:0] m_x, m_y,
    input logic pressed, m_left,
    output logic [$clog2(MAX_VAL)-1:0] value_out,
    output logic start_key
);
    import keybox_param::*;
    logic [3:0] text [N_CHAR-1:0];

    box_cntl #(.YPOS(YPOS),.XPOS(XPOS), .N_CHAR(N_CHAR) ) u_cntl 
    (
    .clk(clk_sys), .rst,
    .m_left,
    .m_x,
    .m_y,
    .btn,
    .pressed,
    .text,
    .value_out,
    .start_key
);

    box_display #(.YPOS(YPOS),.XPOS(XPOS), .N_CHAR(N_CHAR) ) u_display
    (
    .clk_display, .clk_sys, .rst,
    .sys_hsync, .sys_vsync,
    .in_time,
    .out_time,
    .in_paint,
    .out_paint,
    .text
);

endmodule