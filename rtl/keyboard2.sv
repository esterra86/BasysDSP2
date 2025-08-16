module keyboard2
#(
    parameter INIT_FILE = "../../rtl/data/one.mem" ,
    parameter POSY = 1,
    parameter POSX=10,
    parameter W= 24,
    parameter H=50,
    parameter SCALE =4
) (
    input logic clk_sys, clk_display, rst,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint

);
logic x_in_range, y_in_range, sys_hsync, we, display;
logic [W-1:0] lb;
logic [$clog2(H)-1:0] ycnt;
logic [$clog2(W)-1:0] xcnt;
logic [W-1:0] dout_rom;

posedge_detector u_det_hsync ( .clk(clk_sys), .rst, .sig_in(in_time.hsync), .out(sys_hsync));

cnt_with_scale #(.SCALE(SCALE), .MAX_VAL(H)) u_Ycnt
( .clk(clk_sys),  .rst, .en( sys_hsync && y_in_range), .out(ycnt), .done() );

cnt_with_scale #(.SCALE(SCALE),.MAX_VAL(W) ) u_Xcnt
( .clk(clk_display),  .rst, .en(x_in_range && y_in_range), .out(xcnt), .done() );

rom #(.WIDTH(24), .DEPTH(50), .INIT_FILE("../../rtl/data/digits2.mem")) u_rom
 (.clk(clk_sys), .rst, .addr(ycnt), .dout(dout_rom));

always_comb begin
    x_in_range = (in_time.sx >= POSX && in_time.sx < POSX+W*SCALE); 
    y_in_range = (in_time.sy >= POSY && in_time.sy < (POSY + H*SCALE)) ;

    display = lb[xcnt];
end


always_ff @( posedge clk_sys ) begin
    if(rst) lb<=0;
    else if(we) lb <= dout_rom;
end

always_ff @( posedge clk_sys ) begin
    if(rst) we<=0;
    else we <= sys_hsync && y_in_range; 
end


always_ff @( posedge clk_display ) begin
    if(y_in_range && x_in_range)
        out_paint.rgb <= display ? 12'h000: 12'h777;
    else out_paint.rgb <= in_paint.rgb;
end

delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule