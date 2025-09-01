// Parallel-to-Serial Serializer (parameterized)
// Default: 8-bit wide, MSB-first
module serializer #(
    parameter int W = 8
)(
    input  logic                  clk,
    input  logic                  rst,        
    input  logic                  load,       
    input  logic                  shift_en,   
    input  logic [W-1:0] parallel_in,
    output logic                  serial_out,
    output logic                  busy        
);

    logic [W-1:0] shift_reg;
    logic [$clog2(W):0] bit_cnt;

    assign serial_out = shift_reg[W-1];
    assign busy       = (bit_cnt != 0);

    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            shift_reg <= '0;
            bit_cnt   <= '0;
        end else begin
            if (load) begin
                shift_reg <= parallel_in;
                bit_cnt   <= W;
            end else if (shift_en && (bit_cnt != 0)) begin
                shift_reg <= {shift_reg[W-2:0], 1'b0};
                bit_cnt   <= bit_cnt - 1;
            end
        end
    end

endmodule
