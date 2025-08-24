module box_display #(
    parameter DIGITS_FILE = "../../rtl/data/digites.mem",
    parameter XPOS= 10,
    parameter YPOS = 2,
    parameter N_CHAR =3,
    parameter CHAR_W =8
) (
    input logic clk_display, clk_sys, rst,
    rgb_if.IN in_paint,
    input logic [3:0] text [N_CHAR-1:0],
    display_if.IN in_time,
    display_if.OUT out_time,
    input logic sys_hsync, sys_vsync,
    rgb_if.OUT out_paint
);

import keybox_param::*;
logic [CHAR_W-1:0] rom_dout;
logic [TEXT_W-1:0] linebuffer;
logic [$clog2(CHAR_H)-1:0] addr_rom1;
logic [$clog2(11*CHAR_H)-1:0] addr_rom2;
logic [$clog2(TEXT_W)-1:0] addr_lb_rd;
logic [$clog2(N_CHAR-1):0] char_cnt;
logic [11:0] paint_nxt;
logic we_lb, we_lb2, y_in_range_text;
logic text_area, display_text, box_area1, box_area2;

always_comb begin 
   addr_rom2 = {text[char_cnt], addr_rom1};
   display_text = linebuffer[TEXT_W - addr_lb_rd];

   case ({box_area1,box_area2, text_area})
    3'b100: paint_nxt = 12'h777;
    3'b110: paint_nxt = 12'hfff;
    3'b111: paint_nxt = display_text ? 12'h000 : 12'hfff; 
    default: paint_nxt = in_paint.rgb;
   endcase
end

in_range #(.XPOS(XPOS), .YPOS(YPOS), .W( BOX_W), .H(BOX_H), .SCALE(2)) u_range1
(.x(in_time.sx), .y(in_time.sy), .y_in_range(), .x_in_range(), .active(box_area1));

in_range #(.XPOS(XPOS+BORDER), .YPOS(YPOS+BORDER), .W(BOX_W-BORDER), .H(BOX_H-BORDER), .SCALE(2)) u_range2
(.x(in_time.sx), .y(in_time.sy), .y_in_range(), .x_in_range(), .active(box_area2));

in_range #(.XPOS(XPOS+TEXT_X), .YPOS(YPOS+TEXT_Y), .W(TEXT_W), .H(CHAR_H), .SCALE(2)) u_range3
(.x(in_time.sx), .y(in_time.sy), .y_in_range(y_in_range_text), .x_in_range(), .active(text_area));

rom_bin #(.WIDTH(CHAR_W), .DEPTH(11*CHAR_H), .INIT_FILE(DIGITS_FILE)) u_rom
 (.clk(clk_sys), .addr(addr_rom2), .dout(rom_dout));

lock #( .N(N_CHAR))
 u_lock (.rst, .clk(clk_sys),.sig_to_lock(we_lb),.out(we_lb2) );

cnt_with_scale 
#( .SCALE(2), .MAX_VAL(CHAR_H) ) u_cnt1
(.clk(clk_sys), .rst,.en(y_in_range_text && sys_hsync),.out(addr_rom1),.done() );

//read
cnt_with_scale 
#( .SCALE(2), .MAX_VAL(TEXT_W) ) u_cnt2 
(.clk(clk_display), .rst,.en(text_area),.out(addr_lb_rd),.done() );

always_ff @( posedge clk_sys ) begin
    if(rst) char_cnt <=0;
    else if(we_lb) char_cnt <= char_cnt+1;
    else char_cnt <=0;
end

always_ff @( posedge clk_sys ) begin
    if(rst) we_lb <=0;
    else if(y_in_range_text && sys_hsync) we_lb <= 1;
    else if(char_cnt == N_CHAR-1) we_lb <= 0;
end


always_ff @( posedge clk_sys ) begin
    if(rst) linebuffer <= '0;
    else if(we_lb2) linebuffer <= {linebuffer[(N_CHAR-1)*CHAR_W-1:0], rom_dout};
end

always_ff @( posedge clk_display ) begin
    out_paint.rgb <=paint_nxt;
end

 delay_timing #(.N(1)) u_delay
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule