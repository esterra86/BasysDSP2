`timescale 1ns / 1ps

module top #(parameter CORDW=10) ( 
    input  logic clk40,clk100,             
    input  logic rst,             
    output logic hsync,
    output logic vsync,
    output logic [3:0] r,
    output logic [3:0] g,
    output logic [3:0] b
    );

  
    rgb_if p1(), p2();
    display_if t0(), t1(), t2();

    timing_display_signals u_timing(
        .clk(clk40),
        .rst(rst),
        .out(t0)
    );

    // DRAWING LOGIC and RGB

    draw_bg u_bg
    (
        .clk(clk40),
        .rst,
        .out_timing(t1),
        .in_timing(t0),
        .out_paint(p1)
    );

    keyboard_wrapper u_draw
    (
        .clk_display(clk40),
        .clk_sys(clk100),
        .rst,
        .in_time(t1),
        .out_time(t2),
        .in_paint(p1),
        .out_paint(p2)
    );

    always_comb begin
        hsync = t2.hsync;
        vsync <= t2.vsync;

        {r,g,b}  = p2.rgb;  
    end


endmodule