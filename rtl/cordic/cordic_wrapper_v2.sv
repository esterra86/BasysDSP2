module cordic_wrapper_v2
#(
    parameter FCW_INIT = 16'h001,
    parameter DATAW = 8
)
(
    input logic rst,
    input logic clk,
    input logic run, fcw_up, fcw_dn,
    output logic valid,
    output logic [15:0] fcw,
    output logic [DATAW-1:0] dout
);

logic valid_phase, valid_out;
logic signed [15:0] phase;
logic [DATAW-1:0] cos,sin;


always_comb begin
    dout = cos;
    valid = valid_out && run;    
end

//-----------------------FCW
always_ff @( posedge clk ) begin
    if(rst) fcw <= FCW_INIT;
    else if (fcw_dn && fcw > 1) fcw <= fcw -1;
    else if(fcw_up) fcw <= fcw +1;
end

//GENERATE DATA
Controlled_Phase_Generator  u_CPG(
    .system_clock(clk),           // Master clock input
    .frequency_control_word(fcw & run), // Phase increment control
    .phase_accumulator_out(phase),  // Current phase value
    .output_valid_flag(valid_phase)       // Phase valid flag
);

cordic_0 u_cordic
(
    .aclk(clk),
    .s_axis_phase_tvalid(valid_phase),
    .s_axis_phase_tdata(phase),
    .m_axis_dout_tvalid(valid_out),
    .m_axis_dout_tdata({cos,sin})
  );

endmodule