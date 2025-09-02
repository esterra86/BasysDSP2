`timescale 1ns / 1ps

module top #(parameter CORDW=10) ( 
    input  logic clk40,clk100, clk20_48, clk10,          
    input  logic rst,             
    output logic hsync,
    output logic vsync,
    output logic [3:0] r,
    output logic [3:0] g,
    output logic [3:0] b,
    output logic bclk,
    output logic lrclk,
    output logic dout,
    inout  logic ps2_clk, ps2_data
    );

    rgb_if p1(), p2(), p3(), p4();
    display_if t0(), t1(), t2(), t3(), t4();

    logic sys_hsync, sys_vsync;
    logic [4:0] btn_note;
    logic [11:0] m_x, m_y;
    logic [7:0] data_to_spk;
    wire pressed_piano, tx_active, bclk1;

    freq_div_pos #(
        .N(10)
    ) u_bclk (
        .clk(clk20_48),
        .rst(rst),
        .clk_out(bclk1)
    );

    assign bclk = bclk1 && tx_active;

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
	.xpos(m_x),
	.ypos(m_y),
    .zpos(),
	.setmax_x(1'b0),
	.setmax_y(1'b0),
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


    piano #(.YPOS(1) ,.XPOS(10)) u_keypiano
    (
        .clk_sys(clk100), .clk_display(clk40), .rst,
        .sys_hsync, .sys_vsync,
        .in_time(t1),
        .out_time(t2),
        .in_paint(p1),
        .out_paint(p2),
        .m_x, .m_y,
        .m_left, 
        .btn(btn_note),
        .pressed(pressed_piano)
    );
    
 
    piano_gen_note u_gentxdata(
    .clk_gen(clk10),
    .rst(rst),
    .pressed(pressed_piano),
    .valid(tx_active),
    .btn(btn_note),
    .dout(data_to_spk)
);

    spk_tx u_tx ( 
        .bclk(bclk),
        .clk100(clk100),
        .rst(rst),
        .data_to_send(data_to_spk),
        .lrclk(lrclk),
        .dout(dout)
    );
    
    draw_mouse  u_draw_mouse(
            .clk(clk40),
            .rst,
            .in_time(t2),
            .in_paint(p2),
            .out_time(t3),
            .out_paint(p3),
            .xpos(m_x),
            .ypos(m_y)
    );

    always_comb begin
        hsync = t3.hsync;
        vsync <= t3.vsync;

        {r,g,b}  = p3.rgb;  
    end


endmodule