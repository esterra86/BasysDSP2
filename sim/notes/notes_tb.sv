module notes_tb;

import display_param::*;
import keypiano_param::*;

localparam T_CLK40 = 25;    
localparam T_CLK100 = 10;  
localparam T_CLK10 = 100;  
localparam T_CLK20 = 50;

logic clk40,clk100, clk20_48, clk10;
logic rst;
wire vsync, hsync;
wire [3:0] r, g, b;
logic m_left;
logic [11:0] m_x, m_y;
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
    clk20_48 = 1'b0;
    clk10 = 1'b0;
    fork
        forever #(T_CLK40/2) clk40 = ~clk40;
        forever #(T_CLK100/2) clk100 = ~clk100;
        forever #(T_CLK10/2) clk10 = ~clk10;
        forever #(T_CLK20/2) clk20_48 = ~clk20_48;
    join
end

/*
initial begin
    #100 force dut.m_ypos = 11'd45;
    force dut.m_xpos = 11'd25;
    #(2*T_CLK100) force dut.m_left=1;
    #(3*T_CLK100) release dut.m_left;
    #20 force dut.m_ypos = 11'd5;
    force dut.m_xpos = 11'd100;
    force dut.u_key.u_cntl.btn = 4'hd;
    repeat(4) @(posedge clk100);
    release dut.u_key.u_cntl.btn;
  end
*/
initial begin
    $timeformat(-3, 5, "ms");
    @(posedge rst);
    @(negedge rst);
    m_left=0;
    wait (vsync == 1'b0);
    /*
    //--------------------------------START_KEY
    force dut.m_x = 12'd20; 
    force dut.m_y = 12'd25;
    @(posedge clk100); m_left =1;
    @(posedge clk100); m_left =0;
    repeat(1)  @(negedge vsync);
    //----------------------------------BTN1
    force dut.m_x = 12'd115; 
    force dut.m_y = 12'd25;
    repeat(2) @(posedge clk100);
        m_left =1;
    @(posedge clk100);
        m_left =0;
    repeat(1)  @(negedge vsync);
    //----------------------------------BTN2
    force dut.m_x = 12'd138;
    force dut.m_y = 12'd25;
    repeat(2) @(posedge clk100);
        m_left =1;
    @(posedge clk100);
        m_left =0;
    repeat(1)  @(negedge vsync);
    //----------------------------------DEL
    force dut.m_x = 12'd161; 
    force dut.m_y = 12'd106;
    repeat(2) @(posedge clk100);
        m_left =1;
    @(posedge clk100);
        m_left =0;
    repeat(1)  @(negedge vsync);
    //-----------------------------------OK
    force dut.m_x = 12'd115; 
    force dut.m_y = 12'd106;
    repeat(2) @(posedge clk100);
        m_left =1;
    @(posedge clk100);
        m_left =0;
    repeat(1)  @(negedge vsync);
    //-----------------------------------BTN3
    force dut.m_x = 12'd161; 
    force dut.m_y = 12'd25;
    repeat(2) @(posedge clk100);
        m_left =1;
    @(posedge clk100);
        m_left =0;
    */
    force dut.m_x = BLACK2X+13; 
    force dut.m_y = 12'd5;
    repeat(2) @(posedge clk100);
        force dut.u_keypiano.m_left =1;
    #3000000
        force dut.u_keypiano.m_left =0;
        release dut.u_keypiano.m_left;

    repeat(2)  @(negedge vsync);
        force dut.m_x = BLACK4X+13; 
        force dut.m_y = 12'd5;
        repeat(2) @(posedge clk100);
        force dut.u_keypiano.m_left =1;
        #3000000
        force dut.u_keypiano.m_left =0;
        release dut.u_keypiano.m_left;
    repeat(1)  @(negedge vsync);
    $finish;
end

/*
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
*/

top dut (
    .clk40,
    .clk100,
    .clk10,
    .clk20_48,
    .rst(rst),
    .hsync(hsync),
    .vsync(vsync),
    .r(r),
    .g(g),
    .b(b),
    .bclk(),
    .ps2_clk(), .ps2_data()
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