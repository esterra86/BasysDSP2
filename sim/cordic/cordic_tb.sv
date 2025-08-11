module cordic_tb;

logic rst, clk100;

localparam T_CLK100 = 10;     // 40 MHz
localparam WIDTH = 8;

initial begin
    rst = 1'b0;
    #(1.25*T_CLK100) rst = 1'b1;
        rst = 1'b1;
    #(2.00*T_CLK100) rst = 1'b0;
end

initial begin
    clk100= 1'b0;
    fork
        forever #(T_CLK100/2) clk100 = ~clk100;
    join
end

initial begin
    $timeformat(-3, 5, "ms");
    @(posedge rst);
    @(negedge rst);
    repeat(300) @(posedge clk100);
    $finish;
end


top dut (
    .clk(clk100),
    .rst(rst)
);


endmodule