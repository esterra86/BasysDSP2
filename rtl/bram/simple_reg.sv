module simple_reg  //not for big memories
#(
    parameter W =8,
    parameter D=160   
) (
    input logic clk_wr, clk_rd,
    input logic we,
    input logic [$clog2(D)-1:0] addr_rd, addr_wr,
    input logic [W-1 : 0] din,
    output logic [W-1 : 0] dout

);
reg [W-1:0] mem [0:D-1];


always_ff @( posedge clk_wr ) begin
        if(we) mem[addr_wr] <= din;
end

always_ff @( posedge clk_rd ) begin
       dout <= mem[addr_rd];
end



endmodule