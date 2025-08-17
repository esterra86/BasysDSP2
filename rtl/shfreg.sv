module shfreg #(
    parameter N
) (
    input logic rst, clk,
    input logic sig_to_lock,
    input logic en,
    output logic out
);


logic [N-1:0] shfreg;

always_ff @( posedge clk ) begin
    if(rst) shfreg <=0;
    else if (sig_to_lock && !shfreg) shfreg <={N'b0, sig_to_lock};
    else if (en) shfreg <= shfreg <<1;
end

assign out = |shfreg;
    
endmodule