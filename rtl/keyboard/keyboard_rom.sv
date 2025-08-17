module keyboard_rom
#(
    parameter INIT_FILE = "../../rtl/data/one3.mem" ,
    parameter SCALE =2,
    parameter CIDX=4,
    parameter W= 16,
    parameter H=16
) (
    input logic clk_sys, clk_display, rst,
    input logic btn_pressed,
    input logic [8:0] buttons,
    input logic x_in_range, y_in_range, sys_hsync, 
    output logic [CIDX-1:0] cidx

);


logic we, display;
logic [CIDX*W-1:0] lb1, img_to_lb1;
logic [CIDX-1:0] lb2 [W-1:0];
logic [$clog2(H)-1:0] ycnt;
logic [$clog2(W)-1:0] xcnt, addr_lb2;
logic [CIDX-1:0] lb2col;
logic [8:0] pos_to_btn;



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

cnt_with_scale #(.SCALE(SCALE), .MAX_VAL(H)) u_Ycnt
( .clk(clk_sys),  .rst, .en( sys_hsync && y_in_range), .out(ycnt), .done() );

cnt_with_scale #(.SCALE(SCALE),.MAX_VAL(W) ) u_Xcnt
( .clk(clk_display),  .rst, .en(x_in_range && y_in_range), .out(xcnt), .done() );

rom #(.WIDTH(W*CIDX), .DEPTH(H), .INIT_FILE(INIT_FILE)) u_img
 (.clk(clk_sys), .rst, .addr(ycnt), .dout(img_to_lb1));

pos_to_btn #(.XPOS(3), .YPOS(1), .BTN_W(10), .BTN_H(16), .YW($clog2(H)), .XW($clog2(W))) 
u_btnpos 
(.y(ycnt), .x(xcnt), .active(), .buttons(pos_to_btn));

always_comb begin
    if(btn_pressed && buttons==pos_to_btn)
        cidx = ~lb2[xcnt] ;
    else
        cidx = lb2[xcnt] ;
end

endmodule