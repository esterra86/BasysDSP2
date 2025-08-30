module cordic_wrapper
#(
    parameter FCW = 16'h001,
    parameter DATAW = 8
)
(
    input logic rst,
    input logic clk,
    input logic [15:0] fcw,
    output logic valid,
    output logic [DATAW-1:0] dout
);

logic valid_phase, valid_out;
logic signed [15:0] phase;
logic [DATAW-1:0] cos,sin;


always_comb begin
    dout = cos;
    valid = valid_out;    
end
//GENERATE DATA
Controlled_Phase_Generator  u_CPG(
    .system_clock(clk),           // Master clock input
    .frequency_control_word(fcw), // Phase increment control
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

endmodule