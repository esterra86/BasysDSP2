module keyboard_wrapper
#(
    parameter YPOS = 1,
    parameter XPOS=10,
    parameter CIDX=4,
    parameter COLOR_FILE=  "../../rtl/data/color/k5_100x132_pal.mem"
) (
    input logic clk_sys, clk_display, rst,
    input logic sys_hsync,sys_vsync,
    input logic [8:0] buttons,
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
logic x_in_range, y_in_range, we_lb, we_lb2;
logic [CIDX-1:0] lb_dout, krom_dout, cidx;
logic [8:0] pos_to_btn;
logic [11:0] paint;

in_range #(.XPOS(XPOS), .YPOS(YPOS), .W(K_W), .H(K_H), .SCALE(1)) u_range
(.x(in_time.sx), .y(in_time.sy), .x_in_range, .y_in_range);

delay #( .N(1), .W(1) ) u_d2 (.clk(clk_sys),.sig_in(we_lb),.sig_out(we_lb2) );

pos_to_btn #(.XPOS(0), .YPOS(0), .YW($clog2(K_H)), .XW($clog2(K_W)))
u_btnpos 
(.y(in_time.sy-YPOS), .x(addr_lb_rd), .active(), .buttons(pos_to_btn));

rom #(.WIDTH(KROM_W), .DEPTH(KROM_DEPTH), .INIT_FILE(K_FILE)) u_krom
 (.clk(clk_sys), .rst, .addr(addr_krom), .dout(krom_dout));


simple_reg  #( .W(CIDX), .D(K_W)) u_lb
(. clk_wr(clk_sys), .clk_rd(clk_display), .we(we_lb2), .addr_rd(addr_lb_rd), .addr_wr(addr_lb_wr), .din(krom_dout), .dout(lb_dout));
    
rom #(.WIDTH(12), .DEPTH(2**CIDX), .INIT_FILE(COLOR_FILE)) u_colr
 (.clk(clk_display), .rst, .addr(cidx), .dout(paint));



assign cidx = (pressed && buttons==pos_to_btn) ? ~lb_dout : lb_dout;

//make linebuffer unit

always_ff @( posedge clk_sys ) begin
    if(rst ||sys_vsync) addr_krom <= 0;
    else if(we_lb) addr_krom <= addr_krom +1;
end

always_ff @( posedge clk_sys ) begin
    if(rst) we_lb <=0;
    else if(y_in_range && sys_hsync) we_lb<=1;
    else if(addr_lb_wr == K_W-2) we_lb <= 1'b0;
end


always_ff @( posedge clk_sys ) begin
    if(rst) addr_lb_wr <= 0;
    else if (y_in_range && sys_hsync) addr_lb_wr <= 0;
    else if(we_lb2) addr_lb_wr <= addr_lb_wr+1;
end


always_ff @( posedge clk_display ) begin
    if(rst||in_time.hsync) addr_lb_rd <='0;
    else if(y_in_range && x_in_range) addr_lb_rd <= addr_lb_rd+1;
end

always_ff @( posedge clk_display ) begin
    if(y_in_range && x_in_range)
        out_paint.rgb <= paint;
    else out_paint.rgb <= in_paint.rgb;
end

delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule