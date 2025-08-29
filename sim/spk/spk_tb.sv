module spk_tb;

logic rst, clk100, clk20;

localparam T_CLK100 = 10;
localparam T_CLK20 = 25;
localparam WIDTH = 8;

logic lrclk;

initial begin
    rst = 1'b0;
    #(1.25*T_CLK20) rst = 1'b1;
        rst = 1'b1;
    #(2.00*T_CLK20) rst = 1'b0;
end

initial begin
    clk100= 1'b0;
    clk20 = 1'b0;
    fork
        forever #(T_CLK100/2) clk100 = ~clk100;
        forever #(T_CLK20/2) clk20 = ~clk20;
    join
end

initial begin
    $timeformat(-3, 5, "ms");
    @(posedge rst);
    @(negedge rst);

    repeat(3) @(posedge lrclk);
    
    $finish;
end

top dut ( 
    .clk20_48(clk20),.clk100,             
    .rst,
    .fcw_dn(1'b0), .fcw_up(1'b0),             
    .bclk(), .lrclk, .dout()
    );

endmodule