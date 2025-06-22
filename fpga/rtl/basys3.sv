`timescale 1 ns / 1 ps

module top_vga_basys3 (
    input  wire clk,
    input  wire btnC,
);

// GENERATE CLK  - clocking wizard


// MAIN

top u_top (
    .clk(pclk),
    .rst(btnC),
);

endmodule
