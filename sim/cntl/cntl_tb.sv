module cntl_tb;

localparam T_CLK40 = 25;     // 40 MHz
localparam T_CLK100 = 10;     // 40 MHz

logic clk40,clk100;
logic rst;
logic [11:0] m_x, m_y;
logic sys_vsync;
logic pressed, m_left, start_key;
logic [3:0] btn;

integer i;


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


initial begin
    $timeformat(-3, 5, "ms");
    @(posedge rst);
    @(negedge rst);
    start_key=0;
    m_left=0;
    for (i = 0 ; i<3 ;i=i+1 ) begin
        m_x=20+3*i;
        m_y=15+5*i;
         @(posedge clk100);
        m_left =1;
        @(posedge clk100);
        m_left =0;
        repeat(4) @(posedge clk100);
        sys_vsync =1;
         @(posedge clk100);
        sys_vsync =0;
    end

    @(posedge clk100);
    start_key =1;
    @(posedge clk100);
    start_key =0;

    for (i = 0 ; i<10 ;i=i+1 ) begin
        m_x=20+3*i;
        m_y=15+5*i;

        @(posedge clk100);
        m_left =1;
         @(posedge clk100);
        m_left =0;

        repeat(4) @(posedge clk100);
        sys_vsync =1;
         @(posedge clk100);
        sys_vsync =0;
    end

    force dut.btn = 4'he;
    repeat(4) @(posedge clk100);
    $finish;
end

key_cntl #( .XPOS(10), .YPOS(10), .N_LOCK(2))
u_dut (
    .clk(clk100), .rst, 
    .sys_vsync,
    .m_x,
    .m_y,
    .m_left, .start_key,
    .btn,
    .pressed    
);

endmodule