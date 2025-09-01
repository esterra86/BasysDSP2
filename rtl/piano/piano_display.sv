module piano_display
#(
    parameter YPOS = 1,
    parameter XPOS=10,
    parameter CIDX=4
) (
    input logic clk_sys, clk_display, rst,
    input logic sys_hsync,sys_vsync,
    input logic [4:0] btn,
    input logic pressed, 
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint

);
import keypiano_param::*;
localparam K_W = KEYBOARD_W;
localparam K_H = KEYBOARD_H;
localparam KROM_DEPTH = K_H*K_W;
localparam KROM_W = CIDX;

logic [$clog2(KROM_DEPTH)-1:0] addr_krom;
logic [$clog2(K_W)-1:0] addr_lb_wr, addr_lb_rd;
logic display,display2, y_in_range, we_lb, we_lb2, reverse;
logic [CIDX-1:0] lb_dout, krom_dout, cidx;
logic [4:0] pos_to_btn;
logic [11:0] paint;

in_range #(.XPOS(XPOS), .YPOS(YPOS), .W(K_W), .H(K_H)) u_range
(.x(in_time.sx), .y(in_time.sy), .y_in_range,.x_in_range(), .active(display));


piano_pos_to_btn #(.XPOS(XPOS), .YPOS(YPOS), .YW(11), .XW(11)) u_btnpos 
(.clk(clk_display), .y(in_time.sy), .x(in_time.sx), .active(), .btn(pos_to_btn));

rom #(.WIDTH(KROM_W), .DEPTH(KROM_DEPTH), .INIT_FILE(K_FILE)) u_krom
 (.clk(clk_sys), .addr(addr_krom), .dout(krom_dout));


simple_reg  #( .W(CIDX), .D(K_W)) u_lb
(. clk_wr(clk_sys), .clk_rd(clk_display), .we(we_lb2), .addr_rd(addr_lb_rd), .addr_wr(addr_lb_wr), .din(krom_dout), .dout(lb_dout));
    
rom #(.WIDTH(12), .DEPTH(2**CIDX), .INIT_FILE(COLOR_FILE)) u_colr
 (.clk(clk_display), .addr(cidx), .dout(paint));


always_comb begin : blockName
    reverse = (btn==pos_to_btn) && pressed;
    cidx = reverse ? ~lb_dout : lb_dout;
end

always_ff @( posedge clk_sys ) begin
    addr_lb_rd <= in_time.sx - XPOS;
end


always_ff @( posedge clk_sys ) begin
    if(rst) we_lb <=0;
    else if(y_in_range && sys_hsync) we_lb<=1;
    else if(addr_lb_wr == K_W-2) we_lb <= 1'b0;
    we_lb2 <= we_lb;
end

always_ff @( posedge clk_sys ) begin
    if(rst ||sys_vsync) addr_krom <= 0;
    else if(we_lb) addr_krom <= addr_krom +1;
end


always_ff @( posedge clk_sys ) begin
    if(rst ||(y_in_range && sys_hsync)) addr_lb_wr <= 0;
    else if(we_lb2) addr_lb_wr <= addr_lb_wr+1;
end


delay #(.W(1),.N(2)) u_d2 (.clk(clk_display),.sig_in(display),.sig_out(display2));

always_ff @( posedge clk_display ) begin
    if(display2)
        out_paint.rgb <= paint;
    else out_paint.rgb <= in_paint.rgb;
end

delay_timing #(.N(3))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule