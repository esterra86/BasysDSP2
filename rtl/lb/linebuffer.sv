module linebuffer
    #(
        parameter H = 120,
        parameter W = 160,
        parameter DATAW = 4,
        parameter DEPTH= 19200,
        parameter INIT_FILE ="../../rtl/david_test.mem",
        parameter SCALE =3
    )
    (
        input logic clk_sys,clk_display,rst,
        timing2_if.IN in_time,
        timing2_if.OUT out_time,
        rgb_if.IN in_paint,
        rgb_if.OUT out_paint
    );

localparam ADDRW_FB = $clog2(DEPTH);
localparam ADDRW_LB = $clog2(W);;

logic [ADDRW_LB-1:0] addr_wr_lb,addr_rd_lb;
logic [ADDRW_FB-1:0] addr_rd_fb;
logic we;
logic display;

write_lb
#( .ADDRW_WR(ADDRW_LB),
  .ADDRW_RD(ADDRW_FB),
  .ADDR_MAX(W-1),
  .SCALE(SCALE),
  .H(H),
  .W(W)
) u_wr_lb
(
    .rst,
    .clk(clk_sys),
    .in_time,
    .addr_wr(addr_wr_lb),
    .addr_rd(addr_rd_fb),
    .we
);



read_lb
#( .ADDRW(ADDRW_LB),
  .ADDR_MAX(W-1),
  .SCALE(SCALE),
  .H(H),
  .W(W)
) u_rd_lb
(
    .rst,
    .clk_display,
    .in_time,
    .addr_rd(addr_rd_lb),
    .display
);

//-----------------------------------------
logic [DATAW-1:0] fb2lb,rgb_lb;

bram #(
    .WIDTH(DATAW),
    .DEPTH(W)
    ) u_lb (
    .clk_write(clk_sys),
    .clk_read(clk_display),
    .we,
    .addr_write(addr_wr_lb),
    .addr_read(addr_rd_lb),
    .data_in(fb2lb),
    .data_out(rgb_lb)
);

bram #( //LAT =1
    .WIDTH(DATAW),
    .DEPTH(DEPTH),
    .INIT_F(INIT_FILE)
    ) u_fb (
    .clk_write(),
    .clk_read(clk_sys),
    .we(),
    .addr_write(),
    .addr_read(addr_rd_fb),
    .data_in(),
    .data_out(fb2lb)
    );

    
always_ff @(posedge clk_display) begin
    if (display) begin
        out_paint.rgb <= {3{rgb_lb}};
    end else
        out_paint.rgb <= in_paint.rgb;
end



//-------------------------------
delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );
endmodule