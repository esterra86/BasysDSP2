module keyboard
#(
    parameter INIT_FILE = "../../rtl/data/one.mem" ,
    parameter POSY = 1,
    parameter POSX=10,
    parameter W= 24,
    parameter H=48,
    parameter SCALE =2
) (
    input logic clk_sys, clk_display, rst,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint

);
logic x_in_range, y_in_range, sys_hsync;
logic [2:0] cnt_lb;
logic [3*W-1:0] lb, lb_nxt;
logic [$clog2(160)-1:0] addr_rom;
logic [$clog2(H)-1:0] ycnt;
logic [$clog2(W)-1:0] xcnt;
logic [7:0] dout;

posedge_detector u_det_hsync ( .clk(clk_sys), .rst, .sig_in(in_time.hsync), .out(sys_hsync));

cnt_with_scale 
#(.SCALE(2), .MAX_VAL(H)) u_Ycnt( .clk(clk_sys),  .rst, .en( sys_hsync && y_in_range), 
.out(ycnt), .done() );

cnt_with_scale 
#(.SCALE(2),.MAX_VAL(W) ) u_Xcnt( .clk(clk_display),  .rst, .en(x_in_range && y_in_range), 
.out(xcnt), .done() );

rom #(.WIDTH(8), .DEPTH(160)) u_rom (.clk(clk_sys), .rst, .addr(addr_rom), .dout);



always_comb begin
    x_in_range = (in_time.sx >= POSX && in_time.sx < POSX+W*SCALE); 
    y_in_range = (in_time.sy >= POSY && in_time.sy < (POSY + H*SCALE)) ;
end

always_comb begin
    lb_nxt = lb<<8 | {16'b0, dout};
end

always_ff @( posedge clk_sys ) begin : blockName
    if( sys_hsync && y_in_range) begin
        addr_rom <= ycnt;
        cnt_lb <=0;
    end else if (cnt_lb<3) begin
        addr_rom <= addr_rom + 16;
        lb <= lb_nxt;
    end
end

always_ff @( posedge clk_display ) begin
    if(y_in_range && x_in_range)
        out_paint.rgb <= lb[xcnt] ? 12'h000: 12'h777;
    else out_paint.rgb <= in_paint.rgb;
end

delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule