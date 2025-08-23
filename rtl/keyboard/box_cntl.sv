module box_cntl #(
    parameter XPOS= 100,
    parameter YPOS = 5,
) (
    input logic rst,clk_sys,clk_display,
    input logic  m_left,
    input logic [10:0] x,y,
    input logic [3:0] btn,
    output logic [3:0] text [N_CHAR-1:0],
    input logic pressed,
    output logic [3:0] value_out,
    output logic start_key

);
import keyboard_param::*;
logic char_cnt;
in_range #(.XPOS(XPOS), .YPOS(YPOS), .W(BOX_W), .H(BOX_H)) u_range
(.x(in_time.sx), .y(in_time.sy), .y_in_range, .active(box_active));

always_ff @( clk_sys ) begin
    if(rst) start_key <=0;
    else if(m_left && box_active) start_key<=1;
    else start_key <=0;
end

always_ff @( posedge clk_sys ) begin
    if(rst) modify<=0;
    else if (m_left && box_active) modify<=1;
    else if(btn == OK ) modify <=0;
end
//memory part
always_ff @( posedge clk sys) begin
    if(rst) begin
        char_cnt <= 0;
        text_box <= '0
        value_out <=0;
    end else if(modify && pressed) begin
        if(btn == OK) value_out <= text_box;
        else if(btn == DEL && char_cnt > 0)  begin
            char_cnt <= char_cnt-1;
            text_box[char_cnt] <=NULL; //erase
        end else if (btn<=10 && char_cnt<N_CHAR) begin
            char_cnt <= char_cnt +1
            text_box[char_cnt] <= btns
        end
    end
end


endmodule