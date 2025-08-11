`timescale 1 ns / 1 ps

module basys3 (
    input  wire clk,
    input  wire btnC,
    input wire btnU,
    input  logic [7:0] sw,
    output logic [7:0] led
);

logic clk40, clk100;


clk_100_40 u_clk
(
    .clk40(clk40),
    .clk100(clk100),
    .clk_in1(clk),
    .locked()
);

top dut (
    .clk(clk100),
    .rst(btnC),
    .din(sw),
    .start(btnU),
    .dout(led)
);


endmodule
