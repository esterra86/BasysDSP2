module sine_display3 #(
    parameter YPOS = 0,
    parameter XPOS=0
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
logic [7:0] sine_out;
logic active_frame, gen_sine, display;

//generate and write sine data
sinelut_acc #( .PHASE_W(20), .PH_STEP(20'd6158)
) u_sine(  .clk(clk_display),  .rst(rst),  .run(gen_sine),  .sine_out(sine_out) );

cnt # (.N(2))
   u_framecnt(.clk(clk_sys), .rst(rst), .en(sys_vsync), .out(), .done(active_frame) );


in_range #(.XPOS(XPOS), .YPOS(YPOS), .W(GRID_W), .H(GRID_H)) u_range
(.x(in_time.sx), .y(in_time.sy), .y_in_range(), .x_in_range(), .active(display));


assign gen_sine = active_frame && display;

logic active;
assign active = sine_out == in_time.sy[7:0];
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
