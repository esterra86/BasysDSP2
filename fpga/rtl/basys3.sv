            `timescale 1 ns / 1 ps

            module basys3 (
                input  wire clk,
                input  wire btnC,
                output wire [2:0] JB, 
                output wire [15:0] led
            );

            //GENERATE CLOCKS
            logic clk20_48, clk100;
            logic bclk, bclk_mirror;

            assign JB[0] = bclk_mirror;

            clk_100_40 u_clksys
            (
                .clk100(clk100),
                .clk40(),
                .locked(),
                .clk_in1(clk)
            );

            clk20_48 u_clk20
            (
            .clk_out1(clk20_48),
            .locked(),
            .clk_in1(clk)
            );

            freq_div_pos #( .N(20)) u_bclk //N=640
            (   .clk(clk20_48),   .rst(btnC),   .clk_out(bclk) );

            ODDR bclk_oddr (
                .Q(bclk_mirror),
                .C(bclk),
                .CE(1'b1),
                .D1(1'b1),
                .D2(1'b0),
                .R(1'b0),
                .S(1'b0)
            );

            top dut ( 
                .clk100(clk100),     
                .bclk,        
                .rst(btnC),
                .fcw_dn(1'b0),
                .fcw_up(1'b0),             
                .lrclk(JB[1]), 
                .dout(JB[2]),
                .fcw(led)
                );
                
            


            endmodule