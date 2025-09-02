module key_pos_to_btn #(
    parameter XPOS = 1+2,
    parameter YPOS = 10,
    parameter YW = 10,
    parameter XW = 10,
    parameter KMAP_FILE="../../rtl/data/key_map.mem"
)(
    input logic clk,
    input logic [XW-1:0] x,
    input logic [YW-1:0] y,
    output logic active,
    output logic [3:0] btn
);

import keybox_param::*;
logic [2:0] row;
logic [3:0] col, col2;
logic [11:0] kmap_dout;

always_comb begin :btny
    if(y >= YPOS + OFFSET_Y && y < YPOS + OFFSET_Y+ BTN_H )              
        row = 3'd0;
    else if(y >=YPOS + OFFSET_Y+SPACEY+ BTN_H  && y < YPOS + OFFSET_Y+SPACEY+ (2*BTN_H) ) 
        row = 3'd1;
    else if(y >= YPOS + OFFSET_Y+2*SPACEY+ + (2*BTN_H)  && y < YPOS + OFFSET_Y+2*SPACEY+ + (3*BTN_H) )  
        row = 3'd2;
    else if(y >= YPOS + OFFSET_Y+3*SPACEY+ + (3*BTN_H)  && y < YPOS + OFFSET_Y+3*SPACEY+ + (4*BTN_H) )  
        row = 3'd3;
    else 
        row = 3'd4;
end

always_comb begin :btnx
        if(x >= XPOS + OFFSET_X && x < XPOS+OFFSET_X + BTN_W )              
            col = 4'd2;
        else if(x >= XPOS + OFFSET_X + SPACEX + BTN_W && x < (XPOS + OFFSET_X + SPACEX + 2*BTN_W))    
            col = 4'd1;
        else if(x >= (XPOS + OFFSET_X + 2*SPACEX + 2*BTN_W) && x < (XPOS + OFFSET_X + 2*SPACEX+ 3*BTN_W) ) 
            col = 4'd0;
        else 
            col =4'd4;
    end


rom #(.WIDTH(12), .DEPTH(4), .INIT_FILE(KMAP_FILE)) u_kmap
 (.clk, .addr(row[1:0]), .dout(kmap_dout));

always_ff @( posedge clk ) begin
    col2 <= col<<2;
    active <= col!=4 && row !=4;
end
always_comb begin
    if(active)
        btn  = kmap_dout[col2 +: 4];
    else 
        btn = NULL;
end

endmodule