module Controlled_Phase_Generator #(
    parameter FREQUENCY_BASE_INCREMENT = 256
)(
    input  logic              system_clock,                // Master clock input
    input  logic [15:0]       frequency_control_word,      // Frequency control word
    output logic [15:0]       phase_accumulator_out,       // Current phase value output
    output logic              output_valid_flag            // Indicates valid phase output
);

    // Fixed-point representation of phase boundaries (1.2.13 format)
    localparam signed [15:0] POSITIVE_PI_BOUNDARY = 16'sb0110010010001000; // +π
    localparam signed [15:0] NEGATIVE_PI_BOUNDARY = 16'sb1001101101111000; // -π

    // Internal phase accumulator
    logic signed [15:0] phase_accumulator_register = 16'sd0;

    // Frequency increment value (product of base increment and control word)
    logic signed [31:0] frequency_increment_value;

    assign frequency_increment_value = FREQUENCY_BASE_INCREMENT * $signed(frequency_control_word);

    always_ff @(posedge system_clock) begin
        output_valid_flag <= 1'b1;
        if (phase_accumulator_register + frequency_increment_value[15:0] < POSITIVE_PI_BOUNDARY) begin
            phase_accumulator_register <= phase_accumulator_register + frequency_increment_value[15:0];
        end else begin
            phase_accumulator_register <= NEGATIVE_PI_BOUNDARY;
        end
    end

    assign phase_accumulator_out = phase_accumulator_register;

endmodule