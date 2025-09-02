module box_cntl #(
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
    output logic [9:0] value_out,
    output logic start_key,
    output logic new_val
);
import keybox_param::*;
integer i;
logic [$clog2(N_CHAR)-1:0] char_cnt;
logic [9:0] value_nxt;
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
            text <= {text[1:0], NULL}; //erase
            text[2] <= text[1];
            text[1] <= text[0];
            text[0] <= NULL;
        end else if (btn<=10 && char_cnt<N_CHAR) begin
            char_cnt <= char_cnt +1;
            text[0] <= text[1];
            text[1] <= text[2];
            text[2] <= btn;
        end
    end
end

//VALUE
logic [7:0] hundreds;
logic [7:0] tens;
logic [7:0] units;

always_ff @( posedge clk ) begin
    if(rst) begin 
        value_out <=0;
        new_val <= 0;
    end else begin
        value_out <= value_nxt;
        new_val <= btn == OK && modify && sys_pressed;
    end
end

always_comb begin
    if(rst) begin
        value_nxt =0;
        hundreds=0;
        tens=0;
        units=0;
    end 
    else if (btn == OK && modify && sys_pressed) begin

        hundreds = text[0] != NULL ? {4'b0, text[0]} : 0;
        tens     = text[1] != NULL ? {4'b0, text[1]} : 0;
        units    = text[2] != NULL ? {4'b0, text[2]} : 0;

        value_nxt = ((hundreds << 6) + (hundreds << 5) + (hundreds << 2)) // *100
                  + ((tens << 3) + (tens << 1))                           // *10
                  + units;                                               // *1
    end
end


endmodule