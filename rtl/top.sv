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

    rgb_if p1(), p2(), p3(), p4(), p5();
    display_if t0(), t1(), t2(), t3(), t4(), t5();

    logic sys_hsync, sys_vsync;
    logic [3:0] btn;
    logic [9:0] box_val;
    logic [11:0] mx_sys, my_sys;
    logic [11:0] mx_dis, my_dis;
    wire start_key, pressed, new_box_val;

    timing_display_signals u_timing(
        .clk(clk40),
        .rst(rst),
        .out(t0)
    );

    posedge_detector u_det_vsync ( .clk(clk100), .rst, .sig_in(t1.vsync), .out(sys_vsync));
    posedge_detector u_det_hsync ( .clk(clk100), .rst, .sig_in(t1.hsync), .out(sys_hsync));

        
    MouseCtl  u_mouse_ctl(
	.clk(clk100),
	.rst,
	.xpos(mx_sys),
	.ypos(my_sys),
    .zpos(),
	.setmax_x(1'b0),
	.setmax_y(1'b0),
    .new_event(),
    .setx(),
    .sety(),
	.ps2_clk, 
	.ps2_data,
    .left(m_left),
    .right(),
    .middle(),
    .value()
	);

    // DRAWING LOGIC and RGB

    draw_bg u_bg
    (  .clk(clk40), .rst, .out_timing(t1), .in_timing(t0), .out_paint(p1) );

    text_box #(.YPOS(1) ,.XPOS(10)) u_box
    (
    .clk_sys(clk100), .clk_display(clk40), .rst,
    .sys_hsync,
    .in_time(t1),
    .out_time(t2),
    .in_paint(p1),
    .out_paint(p2),
    .m_x(mx_sys), .m_y(my_sys),
    .btn,
    .pressed, 
    .m_left,
    .value_out(box_val),
    .new_val(new_box_val),
    .start_key
);
    

    keyboard #(.YPOS(1) ,.XPOS(100)) u_key 
    (
        .clk_sys(clk100), .clk_display(clk40), .rst,
        .sys_hsync, .sys_vsync,
        .in_time(t2),
        .out_time(t3),
        .in_paint(p2),
        .out_paint(p3),
        .m_x(mx_sys), .m_y(my_sys),
        .m_left,
        .start_key,
        .btn,
        .pressed
    );
    
    logo u_logo(
        .clk_display(clk40),
        .clk_sys(clk100),
        .rst(rst),
        .sys_hsync,
        .sys_vsync,
        .new_val(new_box_val),
        .pos_val(box_val),
        .in_time(t3),
        .in_paint(p3),
        .out_time(t4),
        .out_paint(p4)
    );

    logic load_mpos;
    posedge_detector u_load_mpos ( .clk(clk40), .rst(rst), .sig_in(t4.vsync), .out(load_mpos));
    always_ff @(posedge clk40) begin
        if(rst) begin
            mx_dis <= 0;
            my_dis <= 0;
        end else if(load_mpos) begin
            mx_dis <= mx_sys;
            my_dis <= my_sys;
        end
    end
    
    draw_mouse  u_draw_mouse(
            .clk(clk40),
            .rst,
            .in_time(t4),
            .in_paint(p4),
            .out_time(t5),
            .out_paint(p5),
            .xpos(mx_dis),
            .ypos(my_dis)
    );

    always_comb begin
        hsync = t5.hsync;
        vsync <= t5.vsync;

        {r,g,b}  = p5.rgb;  
    end


endmodule
