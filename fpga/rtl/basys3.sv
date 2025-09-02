`timescale 1 ns / 1 ps

module basys3 (
    input  wire clk,
    input  wire btnC,
    output wire [3:0] vgaRed,
    output wire [3:0] vgaGreen,
    output wire [3:0] vgaBlue,
    output wire [2:0] JB,
    output wire Hsync, Vsync,
    inout wire  PS2Clk,PS2Data
);

// GENERATE CLK  - clocking wizard


// MAIN
logic clk40, clk100, clk20_48, clk10;


clk_wiz_10_100_40 u_wiz1
 (
  .clk100(clk100),
  .clk10(clk10),
  .clk40(clk40),
  .locked(),
  .clk_in1(clk)
 );


clk_wiz_2048 u_wiz2
 (
  .clk20_48(clk20_48),
  .locked(),
  .clk_in1(clk)
 );

top dut (
    .clk40(clk40),
    .clk100(clk100),
    .clk20_48(clk20_48),
    .clk10(clk10),
    .rst(rst),
    .hsync(hsync),
    .vsync(vsync),
    .r(r),
    .g(g),
    .b(b),
    .ps2_clk(PS2Clk), .ps2_data(PS2Data),
    .lrclk(JB[0]),
    .bclk(JB[1]),
    .dout(JB[2])
);


endmodule