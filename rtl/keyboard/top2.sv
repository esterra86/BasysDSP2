`timescale 1ns / 1ps

module top #(parameter CORDW=10) ( 
    input  logic clk40,clk100,             
    input  logic rst,             
    output logic hsync,
    output logic vsync,
    output logic [3:0] r,
    output logic [3:0] g,
    output logic [3:0] b,
    input  logic [3:0] text [2:0]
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


    box_display u_box(
         .clk_display(clk40),
        .clk_sys(clk100),
        .rst,
        .in_paint(p1),
        .text,
        .in_time(t1),
        .out_time(t2),
        .sys_hsync, 
        .sys_vsync,
        .out_paint(p2)
);

    always_comb begin
        hsync = t2.hsync;
        vsync <= t2.vsync;

        {r,g,b}  = p2.rgb;  
    end


endmodule