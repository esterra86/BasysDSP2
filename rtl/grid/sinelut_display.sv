module sine_display #(
    parameter YPOS = 1,
    parameter XPOS=10
)(
    input logic clk_sys,
    input logic clk_display,
    input logic rst,
    input logic sys_hsync,sys_vsync,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint
);
localparam DEPTH =256;
localparam CNT_STEP = 19;
import grid_param::*;
logic [7:0] dina, dout_ram1;
logic [$clog2(DEPTH)-1:0] addr_sinerom, addra, addrb;
logic start_gen, wea;
logic done_line, drawing, start_line;

logic [SINE_DATAW-1:0] sine_lut [0:DEPTH-1];
initial $readmemh(SINE_FILE, sine_lut);

//generate and write sine data
cnt # (.N(2))
   u_framecnt(.clk(clk_sys), .rst, .en(sys_vsync), .out(), .done(start_gen) );

drawLine #(.COORDW(SINE_DATAW)) u_line
    (
        .clk(clk_sys),
        .rst(rst),
        .start(start_line),
        .y0(sine_lut[addr_sinerom]),
        .x0(addr_sinerom),
        .y1(sine_lut[addr_sinerom+1]),
        .x1(addr_sinerom+CNT_STEP),
        .y(dina),
        .x(addra),
        .done(done_line),
        .drawing
    );

always_ff @( posedge clk_sys ) begin
    if(rst) wea <=0;
    else wea <= drawing;
end

always_ff @( posedge clk_sys ) begin
    if(rst) addr_sinerom <=0;
    else addr_sinerom <= done_line ? addr_sinerom+1 : 0;
end

always_ff @( posedge clk_sys ) begin
    if(rst) start_line <=0;
    else if(start_gen) start_line <= 1;
    else if(done_line && addra<(DEPTH-1)) start_line <= 1;
    else start_line <=0;
end

ram_8x256 u_ram1
(
    .clka(clk_sys),
    .wea,
    .addra,
    .dina,
    .clkb(clk_display),
    .addrb,
    .enb(display),
    .doutb(dout_ram1)
);

in_range #(.XPOS(XPOS), .YPOS(YPOS), .W(GRID_W), .H(GRID_H)) u_range
(.x(in_time.sx), .y(in_time.sy), .y_in_range(), .x_in_range(), .active(display));

always_ff @( posedge clk_display ) begin
    if(rst||sys_hsync) addrb <=0;
    else if(display) addrb <= addrb+1;
end


logic active;
assign active = dout_ram1 == in_time.sy[7:0];
always_ff @(posedge clk_display) begin
    if (display) begin
        out_paint.rgb <= active ? 12'h000 : 12'h777;
    end else
        out_paint.rgb <= in_paint.rgb;
end


delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule
