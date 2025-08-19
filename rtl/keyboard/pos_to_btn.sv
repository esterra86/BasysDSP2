module pos_to_btn #(
    parameter XPOS = 1+2,
    parameter YPOS = 10,
    parameter YW = 10,
    parameter XW = 10
)(
    input logic [XW-1:0] x,
    input logic [YW-1:0] y,
    output logic active,
    output logic [4:0] btns
);

import keyboard_param::*;
logic [1:0] col; //3cols
logic [11:0] row; //4rows
logic [11:0] indx;

always_comb begin :btny
    if(y >= YPOS + OFFSET_Y && y < YPOS + OFFSET_Y+ BTN_H )              
        row = 12'o1;
    else if(y >=YPOS + OFFSET_Y+SPACEY+ BTN_H  && y < YPOS + OFFSET_Y+SPACEY+ (2*BTN_H) ) 
        row = 12'o10;
    else if(y >= YPOS + OFFSET_Y+2*SPACEY+ + (2*BTN_H)  && y < YPOS + OFFSET_Y+2*SPACEY+ + (3*BTN_H) )  
        row = 12'o100;
    else if(y >= YPOS + OFFSET_Y+3*SPACEY+ + (3*BTN_H)  && y < YPOS + OFFSET_Y+3*SPACEY+ + (4*BTN_H) )  
        row = 12'h1000;
    else 
        row = '0;
end

always_comb begin :btnx
        if(x >= XPOS + OFFSET_X && x < XPOS+OFFSET_X + BTN_W )              
            col = 2'd0;
        else if(x >= XPOS + OFFSET_X + SPACEX + BTN_W && x < (XPOS + OFFSET_X + SPACEX + 2*BTN_W))    
            col = 2'd1;
        else if(x >= (XPOS + OFFSET_X + 2*SPACEX + 2*BTN_W) && x < (XPOS + OFFSET_X + 2*SPACEX+ 3*BTN_W) ) 
            col = 2'd2;
        else 
            col =2'd3;
    end


assign    active = row != 0 && col !=3;
assign indx = row<<col;

always_comb begin : blockName
    case (indx)
        12'o0001: btns = 1;
        12'o0002: btns = 2;
        12'o0004: btns = 3;
        12'o0010: btns = 4;
        12'o0020: btns = 5;
        12'o0040: btns = 6;
        12'o0100: btns = 7;
        12'o0200: btns = 8;
        12'o0400: btns = 9;
        12'o1000: btns = DEL;
        12'o1000: btns = 0;
        default: btns = NULL;
    endcase
end


endmodule