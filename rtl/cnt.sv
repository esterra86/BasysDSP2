module cnt
  # (parameter N = 10,
     parameter WIDTH = $clog2(N))

  ( input   logic clk,
    input   logic rst,
    input   logic en,
    output  logic [WIDTH-1:0]  out,
    output  logic done
    );

  always_ff @ (posedge clk) begin
    if (rst) begin
      out <= 0;
    end else if (en) begin
        out <= (out==N-1) ? 0 : out + 1;
    end
  end

  assign done = (out == N-1);

endmodule