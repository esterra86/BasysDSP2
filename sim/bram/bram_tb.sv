module bram_tb;

localparam T_CLK100 = 10;     // 40 MHz

localparam WIDTH = 8;
localparam DEPTH = 10;

integer i;

logic [WIDTH-1:0] test_data;
logic rst,clk100, test_we;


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
     test_data = '0;
     test_we = 0;
    @(negedge rst);
   
    for (i=0 ; i<DEPTH ; i=i+1) begin
        #(3* T_CLK100)
        test_data = test_data + 1;
        #20 
        test_we =1;
        #5
        test_we = 0;
    end

    for (i=0 ; i<3 ; i=i+1) begin
         #(3* T_CLK100)
        test_data = test_data + 1;
        #20 
        test_we =1;
        #5
        test_we = 0;
    end


    for (i=0 ; i<15 ; i=i+1) begin
         #(3* T_CLK100)
        test_data = test_data + 1;
        #20 
        test_we =1;
        #5
        test_we = 0;
    end

    repeat(20) @(posedge clk100);
    $finish;
end


top dut (
    .clk(clk100),
    .rst(rst),
    .din(test_data),
    .we(test_we),
    .dout()
);


endmodule