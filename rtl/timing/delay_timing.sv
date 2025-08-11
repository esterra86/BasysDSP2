module delay_timing
    #(
        parameter N=1
    )
    (
        input logic clk,
        display_if.IN in,
        display_if.OUT out
    );

delay #(.W(4),.N(N))u_d_syncblnk(
    .clk(clk),
    .sig_in({in.vsync,in.vblnk,in.hsync,in.hblnk}),
    .sig_out({out.vsync,out.vblnk,out.hsync,out.hblnk})
    );

delay #(.W(11),.N(N)) u_d_sx(
    .clk(clk),
    .sig_in(in.sx),
    .sig_out(out.sx)
);

delay #(.W(11),.N(N)) u_d_sy(
    .clk(clk),
    .sig_in(in.sy),
    .sig_out(out.sy)
);


endmodule