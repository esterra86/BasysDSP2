module fixedpoint_1Q6_to_int10 (
    input  logic signed [7:0] din,   // 1Q6 fixed-point
    output logic signed [9:0] dout   // 10-bit integer
);
    logic signed [17:0] tmp; // big enough to hold shift

    always_comb begin
        tmp = din <<< 8;     // multiply by 256
        dout = tmp[9:0];     // keep lower 10 bits (sign extended)
    end
endmodule