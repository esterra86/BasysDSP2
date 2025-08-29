module lock #(
    parameter N=2
) (
    input logic rst, clk,
    input logic sig_to_lock,
    output logic out
);


logic [N-1:0] shfreg;

always_ff @( posedge clk ) begin
    if(rst) shfreg <=0;
    else if (sig_to_lock && !shfreg) shfreg <={{N{1'b0}}, sig_to_lock};
    else shfreg <= shfreg <<1;
end

assign out = |shfreg;
    
endmodule