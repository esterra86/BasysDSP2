module delay #(
    parameter int N = 2,
    parameter int W = 8
) (
    input  logic              clk,
    input  logic [W-1:0]      sig_in,
    output logic [W-1:0]      sig_out
);

    // N-stage delay line, only instantiated if N > 0
    generate
        if (N == 1) begin
            always_ff @(posedge clk) begin
                sig_out <= sig_in;
            end
        end
        else begin
            logic [N-1:0][W-1:0] shift_reg;

            always_ff @(posedge clk) begin
                shift_reg[0] <= sig_in;
                for (int i = 1; i < N; i++) begin
                    shift_reg[i] <= shift_reg[i-1];
                end
                sig_out <= shift_reg[N-1];
            end
        end
    endgenerate
endmodule
