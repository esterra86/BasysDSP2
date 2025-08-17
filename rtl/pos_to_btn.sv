module pos_to_btn #(
    parameter XPOS = 1+2,
    parameter YPOS = 10,
    parameter BTN_W = 8,
    parameter BTN_H = 16,
    parameter YW = 10,
    parameter XW = 10
)(
    input logic [XW-1:0] x,
    input logic [YW-1:0] y,
    output logic active,
    output logic [8:0] buttons
);
logic [1:0] btn_x;
logic [8:0] btn_y;

always_comb begin :btny
    if(y >= YPOS && y < YPOS+ BTN_H )              
        btn_y = 9'o001;
    else if(y >= YPOS+ BTN_H  && y < YPOS + (2*BTN_H) ) 
        btn_y = 9'o010;
    else if(y >= YPOS + (2*BTN_H)  && y < YPOS + (3*BTN_H) )  
        btn_y = 9'o100;
    else 
        btn_y = 9'o000;
end

always_comb begin :btnx
        if(x >= XPOS && x < XPOS + BTN_W )              
            btn_x = 2'd0;
        else if(x >= XPOS + BTN_W && x < (XPOS + 2*BTN_W))    
            btn_x = 2'd1;
        else if(x >= XPOS + (2*BTN_W) && x < (XPOS + 3*BTN_W) ) 
            btn_x = 2'd2;
        else btn_x = 2'd3;
    end

always_comb begin
    active = btn_x !=3 && btn_y !=0;
    buttons = btn_y << btn_x;
end
endmodule