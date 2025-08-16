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


//initial begin
//    #6000 force dut.u_draw1.sys_vsync = 1;
//    #20 release dut.u_draw1.sys_vsync; 
//  end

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
    .b(b)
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