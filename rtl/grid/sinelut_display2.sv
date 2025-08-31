module sine_display2 #(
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
import grid_param::*;
logic [7:0] sine_out, dout_ram1;
logic [$clog2(DEPTH)-1:0] addra, addrb;
logic start_gen, gen_sine, wea;

//generate and write sine data
sinelut_acc #( .PHASE_W(22), .PH_STEP(22'd15328)
) u_sine(  .clk(clk_sys),  .rst(rst),  .run(gen_sine),  .sine_out(sine_out) );

cnt # (.N(2))
   u_framecnt(.clk(clk_sys), .rst(rst), .en(sys_vsync), .out(), .done(start_gen) );

always_ff @( posedge clk_sys ) begin
    if(rst) begin 
        wea <=0;
        gen_sine <=0;
    end else if(start_gen) gen_sine <=1;
    else if (addra == DEPTH-1) gen_sine <=0;
    wea<=gen_sine;
end

always_ff @( posedge clk_sys ) begin
    if(rst) addra <=0;
    else addra <= wea ? addra+1 : 0;
end

ram_8x256 u_ram1
(
    .clka(clk_sys),
    .wea,
    .addra,
    .dina(sine_out),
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
