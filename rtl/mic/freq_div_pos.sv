module freq_div_pos #(
    parameter N = 10
)(
    input  wire clk,
    input  wire rst,
    output reg  clk_out
);


    localparam CNT_WIDTH = $clog2(N);

    reg [CNT_WIDTH-1:0] counter;

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            counter <= 0;
            clk_out <= 0;
        end else begin
            if (counter == N-1) begin
                counter <= 0;
            end else begin
                counter <= counter + 1'b1;
            end

            if (counter < (N/2))
                clk_out <= 1'b1;
            else
                clk_out <= 1'b0;
        end
    end

endmodule
