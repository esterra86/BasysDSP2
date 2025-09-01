module piano_pos_to_btn #(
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
    output logic [4:0] btn
);

import keypiano_param::*;
logic [4:0] btn_black, btn_white;

//BLACK
always_comb begin
    if(y >= YPOS && y < YPOS + BLACK_H ) begin
         
       if(x> BLACK1X && x < BLACK1X + BLACK_W) begin
           btn_black = 5'd2;
       end
       else if(x >= XPOS + BLACK2X && x < XPOS + BLACK2X + BLACK_W) begin
           btn_black = 5'd4;
       end
       else if(x >= XPOS + BLACK3X && x < XPOS +BLACK3X + BLACK_W) begin
            btn_black = 5'd7;
       end
       else if(x >= XPOS + BLACK4X && x < XPOS +BLACK4X + BLACK_W) begin
            btn_black = 5'd9;
       end
       else if(x >= XPOS + BLACK5X && x < XPOS +BLACK5X + BLACK_W) begin
            btn_black = 5'd12;
       end
       else if(x >= XPOS + BLACK6X && x < XPOS +BLACK6X + BLACK_W) begin
            btn_black = 5'd14;
       end
       else if(x >= XPOS + BLACK7X && x < XPOS +BLACK7X + BLACK_W) begin
            btn_black = 5'd16;
       end
       else begin
           btn_black = 5'd0;
       end
    end else begin
        btn_black = 5'd0;
    end
end

//WHITE
always_comb begin
        if(y >= YPOS && y < YPOS + WHITE_H && btn_black==5'd0) begin
        if(x>= XPOS + WHITE1X && x < WHITE1X + WHITE_W)
            btn_white = 5'd1;
        else if(x >= XPOS + WHITE2X && x < XPOS +WHITE2X + WHITE_W)
            btn_white = 5'd3;
        else if(x >= XPOS + WHITE3X && x < XPOS +WHITE3X + WHITE_W)
            btn_white = 5'd5;
        else if(x >= XPOS + WHITE4X && x < XPOS +WHITE4X + WHITE_W)
            btn_white = 5'd6;
        else if(x >= XPOS + WHITE5X && x < XPOS +WHITE5X + WHITE_W)
            btn_white = 5'd8;
        else if(x >= XPOS + WHITE6X && x < XPOS +WHITE6X + WHITE_W)
            btn_white = 5'd10;
        else if(x >= XPOS + WHITE7X && x < XPOS +WHITE7X + WHITE_W)
            btn_white = 5'd11;
        else if(x >= XPOS + WHITE8X && x < XPOS +WHITE8X + WHITE_W)
            btn_white = 5'd13;
        else if(x >= XPOS + WHITE9X && x < XPOS +WHITE9X + WHITE_W)
            btn_white = 5'd15;
        else if(x >= XPOS + WHITE10X && x < XPOS +WHITE10X + WHITE_W)
            btn_white = 5'd17;
        else btn_white = 5'd0;
    end else btn_white = 5'd0;
end


always_comb begin
    active = (btn_black != 5'd0 || btn_white != 5'd0);
    btn = (btn_black != 5'd0) ? btn_black : btn_white;
end

endmodule