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

localparam DATAW = 8;
localparam DEPTH = 64;

logic [DATAW-1:0] b2_din [0:DEPTH-1];
logic b2_we;

logic [DATAW-1:0] lb;
logic display, y_in_range;
logic [$clog2(DATAW)-1:0] addr_lb;
logic [$clog2(DEPTH)-1:0] addr2;



cordic_write #(.FCW(16'h001), .DEPTH(64) , .DATAW(8)) 
u_c1
(
    .rst,
    .clk(clk_sys),
    .write(sys_vsync),
    .dout_ready(b2_we),
    .dout(b2_din)
);

bram2 #(.WIDTH(DATAW), .DEPTH(DEPTH)) u_b2
(
    .clk(clk_sys),
    .rst,
    .we(b2_we),
    .addr_rd(addr2),
    .data_in(b2_din),
    .data_out(lb)
);

posedge_detector u_det_hsync ( .clk(clk_sys), .rst, .sig_in(in_time.hsync), .out(sys_hsync));
posedge_detector u_det_vsync (  .clk(clk_sys), .rst, .sig_in(in_time.vsync), .out(sys_vsync));

read_lb  #(.ADDRW($clog2(DATAW)), .ADDR_MAX(DATAW), .SCALE(1), .H(DEPTH), .W(DATAW) )
    u_readlb ( .rst, .clk_display, .in_time, .addr_rd(addr_lb), .display, .y_in_range);


always_ff @( posedge clk_sys ) begin
    if(sys_vsync||rst) addr2 <=0;
    else if(sys_hsync && y_in_range ) addr2 <= addr2 + 1;
    else addr2 <= addr2;
end


    
always_ff @(posedge clk_display) begin
    if (display) begin
        out_paint.rgb <= {12{lb[addr_lb]}};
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