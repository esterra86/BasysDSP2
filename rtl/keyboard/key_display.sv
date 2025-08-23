module key_display
#(
    parameter YPOS = 1,
    parameter XPOS=10,
    parameter CIDX=4
) (
    input logic clk_sys, clk_display, rst,
    input logic sys_hsync,sys_vsync,
    input logic [3:0] btn,
    input logic pressed,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint

);
import keyboard_param::*;
localparam K_W = KEYBOARD_W;
localparam K_H = KEYBOARD_H;
localparam KROM_DEPTH = K_H*K_W;
localparam KROM_W = CIDX;

logic [$clog2(KROM_DEPTH)-1:0] addr_krom;
logic [$clog2(K_W)-1:0] addr_lb_rd, addr_lb_wr;
logic display,display2, y_in_range, we_lb, we_lb2;
logic [CIDX-1:0] lb_dout, krom_dout, cidx;
logic [3:0] pos_to_btn;
logic [11:0] paint;

in_range #(.XPOS(XPOS), .YPOS(YPOS), .W(K_W), .H(K_H)) u_range
(.x(in_time.sx), .y(in_time.sy), .y_in_range, .active(display));


pos_to_btn #(.XPOS(0), .YPOS(0), .COORDW(11)) u_btnpos 
(.y(in_time.sy-YPOS), .x(in_time.sx-XPOS), .active(), .btn(pos_to_btn));

rom #(.WIDTH(KROM_W), .DEPTH(KROM_DEPTH), .INIT_FILE(K_FILE)) u_krom
 (.clk(clk_sys), .rst, .addr(addr_krom), .dout(krom_dout));


simple_reg  #( .W(CIDX), .D(K_W)) u_lb
(. clk_wr(clk_sys), .clk_rd(clk_display), .we(we_lb2), .addr_rd(addr_lb_rd), .addr_wr(addr_lb_wr), .din(krom_dout), .dout(lb_dout));
    
rom #(.WIDTH(12), .DEPTH(2**CIDX), .INIT_FILE(COLOR_FILE)) u_colr
 (.clk(clk_display), .rst, .addr(cidx), .dout(paint));



assign cidx = (btn==pos_to_btn) ? ~lb_dout : lb_dout;

always_ff @( posedge clk_sys ) begin
    if(rst) we_lb <=0;
    else if(y_in_range && sys_hsync) we_lb<=1;
    else if(addr_lb_wr == K_W-2) we_lb <= 1'b0;
    we_lb2 <= we_lb;
end


linebuffer_cntl #( .ROM_W(KROM_DEPTH), .LB_W(K_W)) u_lbcntl
(
    .rst, .clk_rd(clk_display), .clk_wr(clk_sys),
    .en_rom(we_lb), .en_wr(we_lb2), .en_rd(display),
    .rst_wr(y_in_range && sys_hsync),
    .rst_rd(in_time.hsync),
    .rst_rom(sys_vsync),
    .addr_rom(addr_krom),
    .addr_rd(addr_lb_rd), 
    .addr_wr(addr_lb_wr)
);

delay #(.W(1),.N(2)) u_d2 (.clk(clk_display),.sig_in(display),.sig_out(display2));

always_ff @( posedge clk_display ) begin
    if(display2)
        out_paint.rgb <= paint;
    else out_paint.rgb <= in_paint.rgb;
end

delay_timing #(.N(2))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule