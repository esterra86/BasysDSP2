module control_lb
    #(
        parameter H = 120,
        parameter W = 160,
        parameter DATAW = 4,
        parameter DEPTH= 19200,
        parameter SCALE =3,
        parameter ADDRW_FB = $clog2(DEPTH),
        parameter ADDRW_LB = $clog2(W)
    )
    (
        input logic clk_sys,clk_display,rst,
        timing2_if.IN in_time,
        output logic [ADDRW_LB-1:0] addr_wr_lb,addr_rd_lb,
        output logic [ADDRW_FB-1:0] addr_rd_fb,
        output logic we, display

    );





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

endmodule