`timescale 1 ns / 1 ps

module basys3 (
    input  wire clk,
    input  wire btnC,
    output wire [3:0] vgaRed,
    output wire [3:0] vgaGreen,
    output wire [3:0] vgaBlue,
    output wire Hsync, Vsync,
    inout wire  PS2Clk,PS2Data
);

// GENERATE CLK  - clocking wizard


// MAIN
logic clk40, clk100;


clk_100_40 u_clk
(
    .clk40(clk40),
    .clk100(clk100),
    .clk_in1(clk),
    .locked()
);

top dut
(
    .clk40(clk40),
    .clk100(clk100),
    .rst(btnC),
    .hsync(Hsync),
    .vsync(Vsync),
    .r(vgaRed),
    .g(vgaGreen),
    .b(vgaBlue),
    .ps2_clk(PS2Clk),
    .ps2_data(PS2Data)
);

endmodule