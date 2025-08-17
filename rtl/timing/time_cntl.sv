module time_cntl 
#(
    parameter POSY = 1,
    parameter POSX=10,
    parameter W= 16,
    parameter H=16,
    parameter SCALE =2
)(
    input logic clk_sys, rst, 
    display_if.IN in_time,
    output logic sys_hsync, x_in_range,y_in_range
);

posedge_detector u_det_hsync ( .clk(clk_sys), .rst, .sig_in(in_time.hsync), .out(sys_hsync));


always_comb begin
    x_in_range = (in_time.sx >= POSX && in_time.sx < POSX+W*SCALE); 
    y_in_range = (in_time.sy >= POSY && in_time.sy < (POSY + H*SCALE)) ;
end
endmodule