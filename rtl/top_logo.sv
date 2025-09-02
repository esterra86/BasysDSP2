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

    rgb_if p1(), p2();
    display_if t0(), t1(), t2();

    logic sys_hsync, sys_vsync;

    posedge_detector u_det_vsync ( .clk(clk100), .rst, .sig_in(t1.vsync), .out(sys_vsync));
    posedge_detector u_det_hsync ( .clk(clk100), .rst, .sig_in(t1.hsync), .out(sys_hsync));

    timing_display_signals u_timing(
        .clk(clk40),
        .rst(rst),
        .out(t0)
    );

    // DRAWING LOGIC and RGB

    draw_bg u_bg
    (  .clk(clk40), .rst, .out_timing(t1), .in_timing(t0), .out_paint(p1) );

    logo u_logo(
        .clk_display(clk40),
        .clk_sys(clk100),
        .rst(rst),
        .sys_hsync,
        .sys_vsync,
        .xpos(11'd10),
        .ypos(11'd10),
        .in_paint(p1),
        .in_time(t1),
        .out_time(t2),
        .out_paint(p2)
    );


    
    always_comb begin
        hsync = t2.hsync;
        vsync <= t2.vsync;

        {r,g,b}  = p2.rgb;  
    end


endmodule