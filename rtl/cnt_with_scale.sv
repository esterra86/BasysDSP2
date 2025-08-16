module cnt_with_scale 
#(
    parameter SCALE=2,
    parameter MAX_VAL= 60
)(
    input logic clk, rst,
    input logic en,
    output logic [$clog2(MAX_VAL)-1:0] out,
    output logic done
);
    
logic [$clog2(SCALE)-1:0] cnt_scale;
logic [$clog2(MAX_VAL)-1:0] cnt;

always_comb begin
    done = cnt == MAX_VAL;
    out = cnt;
end
    
always_ff @( posedge clk ) begin
    if(rst) begin
        cnt_scale <= SCALE-1;
        cnt <= 0;
    end  else if(en) begin
        cnt_scale <= cnt_scale==0 ? SCALE-1 : cnt_scale-1;
        if(cnt_scale==0) cnt <= cnt < MAX_VAL-1 ? cnt+1 :0;
    end
end

endmodule