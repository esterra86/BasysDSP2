module box_cntl #(
    parameter MAX_VAL=99,
    parameter XPOS= 100,
    parameter YPOS = 5,
    parameter N_CHAR =2
) (
    input logic rst,clk,
    input logic  m_left,
    input logic [11:0] m_x, m_y,
    input logic [3:0] btn,
    input logic pressed,
    output logic [3:0] text [N_CHAR-1:0],
    output logic [$clog2(MAX_VAL)-1:0] value_out, //$clog2(99) =7
    output logic start_key,
    output logic new_val
);
import keybox_param::*;
integer i;
logic [$clog2(N_CHAR)-1:0] char_cnt;
logic [$clog2(MAX_VAL)-1:0] value_nxt;
logic box_active, modify;
logic new_val_nxt;

posedge_detector u_det ( .clk, .rst, .sig_in(pressed), .out(sys_pressed));

in_range #(.XPOS(XPOS), .YPOS(YPOS), .W(BOX_W), .H(BOX_H), .SCALE(2), .COORDW(12)) u_range
(.x(m_x), .y(m_y), .active(box_active), .x_in_range(), .y_in_range());

always_ff @( posedge clk ) begin
    if(rst) start_key <=0;
    else if(m_left && box_active) start_key<=1;
    else start_key <=0;
end

always_ff @( posedge clk ) begin
    if(rst) modify<=0;
    else if (m_left && box_active) modify<=1;
    else if(btn == OK ) modify <=0;
end
//memory part
always_ff @( posedge clk) begin
    if(rst) begin
        char_cnt <= 0;
        for (i =0 ; i<N_CHAR ; i=i+1 ) begin
            text[i] <= NULL;
        end
    end else if(modify && sys_pressed) begin
        if(btn == DEL && char_cnt > 0)  begin
            char_cnt <= char_cnt-1;
            text[char_cnt-1] <=NULL; //erase
        end else if (btn<=10 && char_cnt<N_CHAR) begin
            char_cnt <= char_cnt +1;
            text[char_cnt] <= btn;
        end
    end
end

//VALUE
logic [6:0] val1;
logic [6:0] val2;
always_ff @( posedge clk ) begin : blockName
    if(rst) value_out <=0;
    else value_out <= value_nxt;
end
always_comb begin
    val1 = {3'b0, text[0]};
    val2 = {1'b0, text[0]};
    if(btn == OK && modify && sys_pressed) 
        value_nxt = val1<<3 + val2<<1 + text[1]; //(tenths * 8) + (tenths * 2) + units
    else   
        value_nxt = value_out;

    new_val_nxt = btn == OK && modify && sys_pressed;
end

always_ff @( posedge clk ) begin : blockName
        new_val <= new_val_nxt;
    end

endmodule