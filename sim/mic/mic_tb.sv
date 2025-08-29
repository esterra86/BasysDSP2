module mic_tb;

logic rst, clk100, clk20;
integer i,j;

localparam T_CLK100 = 10;
localparam T_CLK20 = 50;
localparam WIDTH = 8;

logic [0:19] test_data;
logic out, ws;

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

/*
initial begin
    $timeformat(-3, 5, "ms");
    @(posedge rst);
    ws=0;
    test_data = '0;
    @(negedge rst);

    for (j = 0 ; j<5 ; j=j+1 ) begin
        @(negedge clk20);
        ws=1;
        test_data = {8'ha5, 8'h00,4'hx};
        for (i = 0; i<20 ; i=i+1 ) begin
            @(posedge clk20);
            out = test_data[i];
        end
        @(negedge clk20);
        ws=0;
        test_data = {8'hb6, 8'h00,4'hx};
        for (i = 0; i<20 ;i=i+1 ) begin
            @(posedge clk20);
            out = test_data[i];
        end
    end
    
    $finish;
end
*/

initial begin
    $timeformat(-3, 5, "ms");
    @(posedge rst);
    @(negedge rst);

    repeat(100) @(posedge clk100);
    
    $finish;
end

basys3 dut(
    .clk(clk100),
    .btnC(rst),
    .JB()
);

endmodule