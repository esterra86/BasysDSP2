module bram1 #(
    parameter WIDTH = 8,     // Width of each register
    parameter DEPTH = 8      // Number of registers
)(
    input logic clk,
    input logic rst,
    input logic rd,
    input logic we,
    input logic [$clog2(DEPTH)-1:0] addr_wr,
    input logic [WIDTH-1:0] data_in,

    output logic [WIDTH-1:0] data_out [0:DEPTH-1]  // Parallel read outputs
);

    integer i,j;
    (* ram_style = "block" *) reg [WIDTH-1:0] memory [0:DEPTH-1];

    // Write logic: regular write to one register
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < DEPTH; i = i + 1)
                memory[i] <= {WIDTH{1'b0}};
        end else if (we) begin
            memory[addr_wr] <= data_in;
        end
    end

    // Continuous parallel read
     always_ff @(posedge clk) begin 
        if(rd) begin
            for (j = 0; j < DEPTH; j = j + 1) begin : READ_GEN
            data_out[j] <= memory[j];
        end
        end
    end

endmodule