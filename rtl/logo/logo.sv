module logo 
#(parameter INIT_XPOS=100,
  parameter INIT_YPOS=100
)
(
    input logic clk_display, clk_sys, rst,
    input logic sys_hsync, sys_vsync,
    input logic [10:0] pos_val,
    input logic new_val,
    rgb_if.IN in_paint,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.OUT out_paint
);
localparam LOGO_FILE = "../../rtl/logo/mtm_1.mem";
localparam COLOR_FILE = "../../rtl/logo/mtm_1_palette.mem";
localparam SCALE =1;
localparam LOGO_W = 100;
localparam LOGO_H =45;
localparam LOGO_DEPTH = LOGO_H*LOGO_W;
localparam CIDX = 4;

logic [$clog2(LOGO_DEPTH)-1:0] addr_bmap;
logic [$clog2(LOGO_W)-1:0] addr_lb_wr, addr_lb_rd;
logic display,display2, y_in_range, x_in_range, we_lb, we_lb2;
logic [CIDX-1:0] bmap_dout, cidx;
logic [11:0] paint;
logic [10:0] xpos, ypos, xpos_nxt, ypos_nxt;

always_comb begin
    ypos_nxt = pos_val < 600 - LOGO_H ? pos_val : 600 - LOGO_H;
    xpos_nxt = ypos_nxt+50;
end

always_ff @( posedge clk_sys ) begin : blockName
    if (rst) begin
        xpos <= INIT_XPOS;
        ypos <= INIT_YPOS;
    end else if(new_val) begin
        xpos <= pos_val_2;
        ypos <= in_time.sy;
    end
end
always_comb begin
    x_in_range = (in_time.sx >= xpos && in_time.sx < xpos+LOGO_W*SCALE); 
    y_in_range = (in_time.sy >= ypos && in_time.sy < (ypos + LOGO_H*SCALE)) ;
    display = x_in_range && y_in_range;
end

rom #(.WIDTH(LOGO_W), .DEPTH(LOGO_DEPTH), .INIT_FILE(LOGO_FILE)) u_bmap
 (.clk(clk_sys), .addr(addr_bmap), .dout(bmap_dout));


simple_reg  #( .W(CIDX), .D(LOGO_W)) u_lb
(. clk_wr(clk_sys), .clk_rd(clk_display), .we(we_lb2), .addr_rd(addr_lb_rd), .addr_wr(addr_lb_wr), .din(bmap_dout), .dout(cidx));

rom #(.WIDTH(12), .DEPTH(2**CIDX), .INIT_FILE(COLOR_FILE)) u_colr
 (.clk(clk_display), .addr(cidx), .dout(paint));

always_ff @( posedge clk_sys ) begin
    addr_lb_rd <= in_time.sx - xpos;
end


always_ff @( posedge clk_sys ) begin
    if(rst) we_lb <=0;
    else if(y_in_range && sys_hsync) we_lb<=1;
    else if(addr_lb_wr == LOGO_W-2) we_lb <= 1'b0;
    we_lb2 <= we_lb;
end

always_ff @( posedge clk_sys ) begin
    if(rst ||sys_vsync) addr_bmap <= 0;
    else if(we_lb) addr_bmap <= addr_bmap +1;
end


always_ff @( posedge clk_sys ) begin
    if(rst ||(y_in_range && sys_hsync)) addr_lb_wr <= 0;
    else if(we_lb2) addr_lb_wr <= addr_lb_wr+1;
end

delay #(.W(1),.N(2)) u_d2 (.clk(clk_display),.sig_in(display),.sig_out(display2));

always_ff @( posedge clk_display ) begin
    if(display2)
        out_paint.rgb <= paint;
    else out_paint.rgb <= in_paint.rgb;
end

delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );

endmodule