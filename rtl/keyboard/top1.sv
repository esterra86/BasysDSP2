`timescale 1ns / 1ps

module top #(parameter CORDW=10) ( 
    input  logic clk40,clk100,             
    input  logic rst,             
    output logic hsync,
    output logic vsync,
    output logic [3:0] r,
    output logic [3:0] g,
    output logic [3:0] b,
    inout  logic ps2_clk, ps2_data
    );

    localparam KEYBOARD_POSX = 10, KEYBOARD_POSY = 1;
    localparam BTN_H = 16, BTN_W=8;
    rgb_if p1(), p2(), p3();
    display_if t0(), t1(), t2(), t3();
    logic [11:0] m_xpos;
    logic [11:0] m_ypos;
    wire pressed, m_left;
    logic [8:0] buttons;

    logic sys_hsync, sys_vsync;

    timing_display_signals u_timing(
        .clk(clk40),
        .rst(rst),
        .out(t0)
    );

    posedge_detector u_det_vsync ( .clk(clk100), .rst, .sig_in(t1.vsync), .out(sys_vsync));
    posedge_detector u_det_hsync ( .clk(clk100), .rst, .sig_in(t1.hsync), .out(sys_hsync));

    // DRAWING LOGIC and RGB

    draw_bg u_bg
    (  .clk(clk40), .rst, .out_timing(t1), .in_timing(t0), .out_paint(p1) );

    
    MouseCtl  u_mouse_ctl(
	.clk(clk100),
	.rst,
	.xpos(m_xpos),
	.ypos(m_ypos),
    .zpos(),
	.setmax_x(1'b0),
	.setmax_y(1'b0),
	.ps2_clk, 
	.ps2_data,
    .left(m_left),
    .right()
	);

    close_open_keyboard u_k1(
    .clk(clk100), .rst,
    .m_right,
    .in_time(t1),
    .open_btn,
    .close_btn
);


    keyboard_cntl #(.XPOS(KEYBOARD_POSX), .YPOS(KEYBOARD_POSY), .N_LOCK(3)) u_k2 
    (
        .clk(clk100), 
        .rst, 
        .m_x(m_xpos),
        .m_y(m_ypos),
        .m_left(m_left),
        .sys_vsync,
        .open_btn,
        .close_btn,
        .pressed,
        .buttons,
        .is_key_on
    );

    keyboard_wrapper #(.XPOS(KEYBOARD_POSX), .YPOS(KEYBOARD_POSY))u_k3
    (
        .clk_display(clk40),
        .clk_sys(clk100),
        .rst,
        .sys_hsync,
        .sys_vsync,
        .in_time(t1), 
        .out_time(t2),
        .in_paint(p1), 
        .out_paint(p2),
        .pressed, 
        .buttons
    );

    draw_mouse  u_draw_mouse(
            .clk(clk40),
            .rst,
            .in_time(t2),
            .in_paint(p2),
            .out_time(t3),
            .out_paint(p3),
            .xpos(m_xpos),
            .ypos(m_ypos)
    );

    always_comb begin
        hsync = t3.hsync;
        vsync <= t3.vsync;

        {r,g,b}  = p3.rgb;  
    end


endmodule