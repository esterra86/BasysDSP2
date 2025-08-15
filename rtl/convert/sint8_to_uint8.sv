module sint8_to_uint8 (
    input  logic signed [7:0] din,   // 8-bit signed input
    output logic [7:0]        dout   // 8-bit unsigned output
);
    always_comb begin
        dout = din + 8'd128;
    end
endmodule
