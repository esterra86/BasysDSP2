
module u8_to_pcm16 #(
    parameter FULL_SCALE_257 = 0
) (
    input      [7:0]  u8,    
    output reg [15:0] pcm16  
);

    reg signed [15:0] tmp;

    always_comb begin
        if (FULL_SCALE_257 == 0) begin
            tmp   = {8'd0, u8};           
            pcm16 = (tmp - 16'sd128) <<< 8;
        end else begin
            tmp   = {8'd0, u8};   
            pcm16 = ((tmp << 8) + tmp) - 16'sd32768;
        end
    end

endmodule
