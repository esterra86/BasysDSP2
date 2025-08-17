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
    rgb_if p1(), p2();
    display_if t0(), t1(), t2();
    logic [11:0] m_xpos;
    logic [11:0] m_ypos;
    wire pressed, m_left;
    logic [8:0] buttons;

    timing_display_signals u_timing(
        .clk(clk40),
        .rst(rst),
        .out(t0)
    );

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

    keyboard_cntl #(.XPOS(KEYBOARD_POSX), .YPOS(KEYBOARD_POSY), .BTN_H(BTN_H*2), .BTN_W(BTN_W*2)) u_k1 
    (
        .clk(clk100), 
        .rst, 
        .m_x(m_xpos),
        .m_y(m_ypos),
        .m_left(m_left),
        .vsync(t1.vsync),
        .pressed,
        .buttons 
    );

    keyboard_wrapper u_k2
    (
        .clk_display(clk40),
        .clk_sys(clk100),
        .rst,
        .in_time(t1), 
        .out_time(t2),
        .in_paint(p1), 
        .out_paint(p2),
        .pressed, 
        .buttons
    );

    always_comb begin
        hsync = t2.hsync;
        vsync <= t2.vsync;

        {r,g,b}  = p2.rgb;  
    end


endmodule