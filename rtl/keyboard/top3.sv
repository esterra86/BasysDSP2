`timescale 1ns / 1ps

module top #(parameter CORDW=10) ( 
    input  logic clk40,clk100,             
    input  logic rst,             
    output logic hsync,
    output logic vsync,
    output logic [3:0] r,
    output logic [3:0] g,
    output logic [3:0] b, 
    input logic [3:0] btn,
    input logic pressed
    );

    rgb_if p1(), p2(), p3();
    display_if t0(), t1(), t2(), t3();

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



keyboard #(.YPOS(YPOS) ,.XPOS(XPOS)) u_key 
(
    .clk_sys(clk100), .clk_display(clk40), .rst,
    .sys_hsync, .sys_vsync,
    .in_time(t1),
    .out_time(t2),
    .in_paint(p1),
    .out_paint(p2)
    .m_x, .m_y,
    .m_left, .start_key,
    .btn,
);

    always_comb begin
        hsync = t2.hsync;
        vsync <= t2.vsync;

        {r,g,b}  = p2.rgb;  
    end


endmodule