module keyboard_wrapper
#(
    parameter INIT_FILE = "../../rtl/data/keyboard.mem" ,
    parameter POSY = 1,
    parameter POSX=10,
    parameter CIDX=4,
    parameter COLOR_FILE=  "../../rtl/data/color/grey16_4b.mem",
    parameter SCALE =2
) (
    input logic clk_sys, clk_display, rst,
    input logic [8:0] buttons,
    input logic pressed,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint

);
localparam KEYBOARD_W = 48;
localparam KEYBOARD_H = 48;
logic x_in_range, y_in_range, sys_hsync;
logic [CIDX-1:0] cidx;
logic [11:0] paint_rom;

time_cntl #(.W(KEYBOARD_W), .H(KEYBOARD_H), .POSX(POSX), .POSY(POSY), .SCALE(SCALE)) u_t1
(.clk_sys, .in_time, .sys_hsync, .x_in_range, .y_in_range);


keyboard_rom #(.INIT_FILE(INIT_FILE), .SCALE(SCALE), .CIDX(CIDX), .H(KEYBOARD_H), .W(KEYBOARD_W)) u_krom
(
    .rst, .clk_sys, .clk_display,.sys_hsync, .x_in_range, .y_in_range , .btn_pressed(pressed), .buttons,  .cidx
);

rom #(.WIDTH(12), .DEPTH(2**CIDX), .INIT_FILE(COLOR_FILE)) u_colr
 (.clk(clk_display), .rst, .addr(cidx), .dout(paint_rom));


always_ff @( posedge clk_display ) begin
    if(y_in_range && x_in_range)
        out_paint.rgb <= paint_rom;
    else out_paint.rgb <= in_paint.rgb;
end

delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule