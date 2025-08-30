module cordic_tb;

logic rst, clk100;
integer i,j,k;
logic  [7:0] sine_out;


localparam T_CLK100 = 100;   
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

    for (i = 0; i < 256; i = i + 1 ) begin
                @(posedge clk100);
    end

    repeat(10) @(posedge clk100);
    $finish;
end


sinelut_acc dut(
    .clk(clk100),
    .rst(rst),
    .sine_out(sine_out)
);
endmodule