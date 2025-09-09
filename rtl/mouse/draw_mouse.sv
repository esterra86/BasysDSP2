module draw_mouse
(
    input  logic clk,rst,
    display_if.OUT out_time,
    display_if.IN in_time,
    rgb_if.OUT out_paint,
    rgb_if.IN in_paint,   
    input logic [11:0] xpos,ypos
);

logic [11:0] rgb_nxt;

delay_timing #(.N(1))u_d1
(
    .clk,
    .in(in_time),
    .out(out_time)
);

always_ff @(posedge clk) begin
    if (rst) begin
        out_paint.rgb  <= '0;
    end else begin
        out_paint.rgb  <=rgb_nxt;
    end
end

MouseDisplay u_mouse_display(
     .pixel_clk(clk),
     .xpos(xpos),
     .ypos(ypos),
     .blank(in_time.vblnk||in_time.hblnk),
     .rgb_in(in_paint.rgb),
     .rgb_out(rgb_nxt),
     .hcount(in_time.sx),
     .vcount(in_time.sy),
     .enable_mouse_display_out()
     );

endmodule