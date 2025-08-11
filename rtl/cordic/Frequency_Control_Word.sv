// -----------------------------------------------------------------------------
// Module: Frequency_Control_Word
// Description:
//   Generates a frequency control word that ramps up and down between
//   1 and max_value with a programmable step size and delay.
//   The output changes direction when reaching the boundaries.
//
// Notes:
//   - step_size: increment/decrement amount
//   - delay_cycles: number of clock cycles between each change
//   - max_value: upper bound of output
//   - output_width: bit width of output
// -----------------------------------------------------------------------------
module Frequency_Control_Word #(
    parameter int step_size     = 1,       // Step size
    parameter int delay_cycles  = 2000,    // Delay in cycles
    parameter int max_value     = 4,       // Max value
    parameter int output_width  = 16       // Bit width of output
) (
    input  logic                      clk,         // Clock input
    output logic [output_width-1:0]   FCW_output   // Frequency control word output
);

    // Internal signals
    int counter = 0;  // Delay counter
    logic [output_width-1:0] FCW_value = '0;
    logic direction_up = 1'b1;  // 1 = increment, 0 = decrement

    always_ff @(posedge clk) begin
        // Delay counter
        if (counter < delay_cycles - 1) begin
            counter <= counter + 1;
        end else begin
            counter <= 0;

            // Direction: increment
            if (direction_up) begin
                if (FCW_value + step_size >= max_value) begin
                    FCW_value   <= max_value[output_width-1:0];
                    direction_up <= 1'b0; // Switch to decrement
                end else begin
                    FCW_value <= FCW_value + step_size[output_width-1:0];
                end
            end
            // Direction: decrement
            else begin
                if (FCW_value <= step_size) begin
                    FCW_value   <= {{(output_width-1){1'b0}}, 1'b1}; // Minimum = 1
                    direction_up <= 1'b1; // Switch to increment
                end else begin
                    FCW_value <= FCW_value - step_size[output_width-1:0];
                end
            end
        end
    end

    assign FCW_output = FCW_value;

endmodule
