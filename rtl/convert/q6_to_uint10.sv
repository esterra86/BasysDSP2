module q6_to_uint10
(
    input  logic signed [7:0] din,   // 1Q6 fixed-point
    output logic [9:0]        dout  // 10-bit unsigned integer
);
    logic [8:0] in_offset; // range: 0..255
    
    always_comb begin
        in_offset = $unsigned(din) + 9'd128;       // shift range to 0..255
        dout   = (in_offset << 2) + (in_offset >> 6); // scale to 0..1023
    end
endmodule
