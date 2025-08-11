// -----------------------------------------------------------------------------
// Module: Controlled_Phase_Generator
// Description:
//   Generates a continuously incrementing phase value controlled by a 
//   frequency control word. The phase wraps between -π and +π boundaries
//   based on the input frequency control.
//   Output rate of phase change is determined by FREQUENCY_BASE_INCREMENT
//   and frequency_control_word.
//
// Notes:
//   - frequency_control_word: larger values = faster phase accumulation
//   - Zero = no accumulation
//   - Output in fixed-point format (-π to +π)
// -----------------------------------------------------------------------------
module Controlled_Phase_Generator #(
    parameter int FREQUENCY_BASE_INCREMENT = 256  // Base increment value
) (
    input  logic                  system_clock,           // Master clock input
    input  logic signed [15:0]    frequency_control_word, // Phase increment control
    output logic signed [15:0]    phase_accumulator_out,  // Current phase value
    output logic                  output_valid_flag       // Phase valid flag
);

    // Fixed-point representation of +π and -π boundaries (16-bit signed)
    localparam logic signed [15:0] POSITIVE_PI_BOUNDARY = 16'sb0110010010001000; // +π
    localparam logic signed [15:0] NEGATIVE_PI_BOUNDARY = 16'sb1001101101111000; // -π

    // Internal registers
    logic signed [15:0] phase_accumulator_register = 16'sd0;
    logic signed [31:0] frequency_increment_value;

    // Multiply base increment by frequency tuning word
    always_comb begin
        frequency_increment_value = FREQUENCY_BASE_INCREMENT * frequency_control_word;
    end

    // Phase accumulation logic
    always_ff @(posedge system_clock) begin
        output_valid_flag <= 1'b1; // Phase always valid after reset
        
        // Check if adding increment will stay below +π
        if (phase_accumulator_register + frequency_increment_value[15:0] < POSITIVE_PI_BOUNDARY) begin
            phase_accumulator_register <= phase_accumulator_register + frequency_increment_value[15:0];
        end else begin
            // Wrap to -π when exceeding +π
            phase_accumulator_register <= NEGATIVE_PI_BOUNDARY;
        end
    end

    // Output assignment
    assign phase_accumulator_out = phase_accumulator_register;

endmodule
