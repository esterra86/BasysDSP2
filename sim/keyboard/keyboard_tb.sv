module keyboard_tb;

import display_param::*;

localparam T_CLK40 = 25;     // 40 MHz
localparam T_CLK100 = 10;     // 40 MHz

logic clk40,clk100;
logic rst;
wire vsync, hsync;
wire [3:0] r, g, b;


initial begin
    rst = 1'b0;
    #(1.25*T_CLK40) rst = 1'b1;
        rst = 1'b1;
    #(2.00*T_CLK40) rst = 1'b0;
end

initial begin
    clk40 = 1'b0;
    clk100= 1'b0;
    fork
        forever #(T_CLK40/2) clk40 = ~clk40;
        forever #(T_CLK100/2) clk100 = ~clk100;
    join
end


initial begin
    #40 force dut.u_k1.sys_vsync = 1;
    #20 release dut.u_k1.sys_vsync; 
  end

initial begin
    #100 force dut.m0.ypos = 11'd5;
    force dut.m0.xpos = 11'd12;
    #(2*T_CLK100) force dut.m0.left=1;
    #(3*T_CLK100) release dut.m0.left;
    #20 force dut.m0.ypos = 11'd5;
    force dut.m0.xpos = 11'd100;
  end


initial begin
    $timeformat(-3, 5, "ms");
    @(posedge rst);
    @(negedge rst);

    wait (vsync == 1'b0);
    repeat(2) begin
        @(negedge vsync);
    end
    
    $finish;
end


top dut (
    .clk40,
    .clk100,
    .rst(rst),
    .hsync(hsync),
    .vsync(vsync),
    .r(r),
    .g(g),
    .b(b),
    .ps2_clk(),
    .ps2_data()
);


tiff_writer #(
    .XDIM(16'd1056),
    .YDIM(16'd628),
    .FILE_DIR("../../results")
) u_tiff_writer (
    .clk(clk40),
    .r({r,r}), // fabricate an 8-bit value
    .g({g,g}), // fabricate an 8-bit value
    .b({b,b}), // fabricate an 8-bit value
    .go(vsync)
);


endmodule