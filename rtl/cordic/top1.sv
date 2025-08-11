module top
#(
    parameter WIDTH = 16
)
(
    input logic rst,
    input logic clk
);
localparam FCW = 16'h001;
localparam DEPTH  = 64 ;
logic valid_phase, valid_out;
logic signed [WIDTH-1:0] phase, fcw;
logic [7:0] cos,sin;
logic [$clog2(DEPTH)-1:0] addr_b1;


/*
Frequency_Control_Word 
u_FCW
(
    .clk,         
    .FCW_output(fcw)
); */

Controlled_Phase_Generator  u_CPG(
    .system_clock(clk),           // Master clock input
    .frequency_control_word(FCW), // Phase increment control
    .phase_accumulator_out(phase),  // Current phase value
    .output_valid_flag(valid_phase)       // Phase valid flag
);

cordic_1 u_cordic
(
    .aclk(clk),
    .s_axis_phase_tvalid(valid_phase),
    .s_axis_phase_tdata(phase),
    .m_axis_dout_tvalid(valid_out),
    .m_axis_dout_tdata({cos,sin})
  );
/*
blk_mem_gen_0 u_b1 
(   .clka(clk),
    .rsta(rst),
    .ena,
    .wea,
    .addra,
    .dina(cos),
    .douta(),
    .rsta_busy()
  );

always_ff @( posedge clk ) begin
    if(rst) addra<=0;
    else if (valid_out) addra <= addra<511 ? addra+1 : 0;
    else addra <= addra;
end

logic ena;
logic [1:0] wea;
assign ena = 1'b1;
assign wea = {1'b1, valid_out}; */
endmodule