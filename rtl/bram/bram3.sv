module bram2
 #(
    parameter WIDTH = 8,     // Width of each register
    parameter DEPTH = 8      // Number of registers
)(
    input logic clk,
    input logic rst,

    input logic we,
    input logic rd,
    input logic [$clog2(DEPTH)-1:0] addr_rd,
    input logic [WIDTH-1:0] data_in [0:DEPTH-1],
    output logic [WIDTH-1:0] data_out,
    output logic ready
);

    // Register array
    reg [WIDTH-1:0] memory [0:DEPTH-1];
    integer i;

    // Write logic: regular write to one register
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            ready <= 0;
            for (i = 0; i < DEPTH; i = i + 1)
                memory[i] <= {WIDTH{1'b0}};
        end else if (we) begin
            ready <=1;
            for (i = 0; i < DEPTH; i = i + 1)
                memory[i] <= data_in[i];
        end else 
            ready <=0;
    end

    // Continuous parallel read
    always_ff @(posedge clk) begin 
         for (i = 0; i < DEPTH; i = i + 1)
             memory[i] <= data_in[i];
    end

endmodule