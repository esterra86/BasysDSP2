module btn1
#(
    parameter INIT_FILE = "../../rtl/data/one3.mem" ,
    parameter POSY = 1,
    parameter POSX=10,
    parameter W= 16,
    parameter H=16,
    parameter CIDX=4,
    parameter COLOR_FILE=  "../../rtl/color/grey16_4b.mem",
    parameter SCALE =2
) (
    input logic clk_sys, clk_display, rst,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint

);
logic x_in_range, y_in_range, sys_hsync, we, display;
logic [CIDX*W-1:0] lb1, img_to_lb1;
logic [CIDX-1:0] lb2 [W-1:0];
logic [$clog2(H)-1:0] ycnt;
logic [$clog2(W)-1:0] xcnt, addr_lb2;
logic [CIDX-1:0] lb2col;
logic [11:0] colr_out;

always_comb begin
    x_in_range = (in_time.sx >= POSX && in_time.sx < POSX+W*SCALE); 
    y_in_range = (in_time.sy >= POSY && in_time.sy < (POSY + H*SCALE)) ;
end

always_ff @( posedge clk_sys ) begin
    if(rst) we<=0;
    else we <= sys_hsync && y_in_range; 
end

always_ff @( posedge clk_sys ) begin
    if(we) lb1 <= img_to_lb1;
end

always_ff @( posedge clk_sys ) begin
    if(rst) addr_lb2<=0;
    else if(we) addr_lb2 <= W-1;
    else if(addr_lb2 !=0) addr_lb2 <= addr_lb2 -1;
end

always_ff @( posedge clk_sys ) begin
    if(addr_lb2 != 0) begin
        lb1 <= lb1 >>4;
        lb2[addr_lb2] <= lb1[3:0];
    end
end
always_ff @( posedge clk_display ) begin
    if(rst) display<=0;
    else display <= y_in_range && x_in_range; 
end


always_ff @( posedge clk_display ) begin
    if(display)
        out_paint.rgb <= colr_out;
    else out_paint.rgb <= in_paint.rgb;
end


posedge_detector u_det_hsync ( .clk(clk_sys), .rst, .sig_in(in_time.hsync), .out(sys_hsync));

cnt_with_scale #(.SCALE(SCALE), .MAX_VAL(H)) u_Ycnt
( .clk(clk_sys),  .rst, .en( sys_hsync && y_in_range), .out(ycnt), .done() );

cnt_with_scale #(.SCALE(SCALE),.MAX_VAL(W) ) u_Xcnt
( .clk(clk_display),  .rst, .en(x_in_range && y_in_range), .out(xcnt), .done() );

rom #(.WIDTH(W*CIDX), .DEPTH(H), .INIT_FILE(INIT_FILE)) u_img
 (.clk(clk_sys), .rst, .addr(ycnt), .dout(img_to_lb1));

rom #(.WIDTH(12), .DEPTH(2**CIDX), .INIT_FILE(COLOR_FILE)) u_colr
 (.clk(clk_display), .rst, .addr(lb2[xcnt]), .dout(colr_out));


delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule