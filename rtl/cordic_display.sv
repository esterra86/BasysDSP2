module cordic_display
(
    input logic clk_sys,
    input logic clk_display,
    input logic rst,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint
);
localparam COORDW = 10;
localparam DATAW = 8;
localparam DEPTH = 512;

logic [DATAW-1:0] b1_dout [0:DEPTH-1];
logic [8-1:0] b2_din [0:DEPTH-1];
logic b2_we;

logic [DATAW-1:0] b2_dout;
logic display;
logic [$clog2(DATAW)-1:0] addr_lb;
logic [$clog2(DEPTH)-1:0] addr2;



cordic_write #(.FCW(16'h001), .DEPTH(DEPTH) , .DATAW(8)) 
u_c1
(
    .rst,
    .clk(clk_sys),
    .write(sys_vsync),
    .dout_ready(b2_we),
    .dout(b1_dout)
);
genvar i;
generate
    for (i = 0 ;i<DEPTH ; i=i+1) begin
        sint8_to_uint8 u_convert( .din(b1_dout[i]), .dout(b2_din[i]));
    end
endgenerate

bram2 #(.WIDTH(8), .DEPTH(DEPTH)) u_b2
(
    .clk(clk_sys),
    .rst,
    .we(b2_we),
    .addr_rd(addr2),
    .data_in(b2_din),
    .data_out(b2_dout)
);

posedge_detector u_det_hsync ( .clk(clk_sys), .rst, .sig_in(in_time.hsync), .out(sys_hsync));
posedge_detector u_det_vsync (  .clk(clk_sys), .rst, .sig_in(in_time.vsync), .out(sys_vsync));

assign display = (in_time.sx >= 0 && in_time.sx < DEPTH) && (in_time.sy >= 1 && in_time.sy < (1 +255));
always_ff @( posedge clk_display ) begin : blockName
    if(rst || sys_hsync) addr2 <=0;
    else if(display) addr2 <= addr2+1;
    else addr2 <= addr2;
end


logic active;
assign active = b2_dout == in_time.sy[7:0];
always_ff @(posedge clk_display) begin
    if (display && active) begin
        out_paint.rgb <= 12'h777;
    end else
        out_paint.rgb <= in_paint.rgb;
end


delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );

endmodule