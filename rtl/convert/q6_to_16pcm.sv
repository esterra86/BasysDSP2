module q6_to_16pcm (
    input  logic signed [7:0]  q26_in,     // Q2.6 signed input (8-bit)
    output logic signed [15:0] pcm16_out   // 16-bit PCM output
);

    always_comb begin
        // Scale Q2.6 → PCM16 by left-shifting 8+6 = 14 bits, 
        // but we only need ×16384 → shift 14.
        pcm16_out = q26_in <<< 14-6; // = q26_in <<< 8
    end

endmodule
