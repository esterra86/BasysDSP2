module text_box #(
    parameter INIT_FILE="../../rtl/data/digites.mem"
    parameter XPOS= 100,
    parameter YPOS = 5,
) (
    input logic rst,clk_sys,clk_display,
    input logic [1:0] close_btn,
    input logic [3:0] btns,
    input logic pressed,
    output logic [3:0] value_out;

);
import keyboard_param::*;
logic char_cnt;
logic box_temp, box_out, box_old, box_nxt, value_out;
posedge_detector u_det_vsync ( .clk(clk100), .rst, .sig_in(pressed), .out(sys_pressed));

//memory part
always_ff @( posedge clk sys) begin
    if(rst) begin
        char_cnt <= 0;
        text_box <= '0
        value_out <=0;
    end else if(pressed) begin
        if(close_btn == ACCEPT) value_out <= text_box;
        else if ((btns !=0) && char_cnt<N_CHAR) begin
            char_cnt <= char_cnt +1
            text_box[char_cnt] <= btns;
        end else if (btns == DEL && char_cnt > 0) begin
            char_cnt <= char_cnt-1;
            text_box[char_cnt] <=0; //erase
        end
    end
end

//display part
endmodule