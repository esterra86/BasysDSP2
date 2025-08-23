module rom_bin
#(
    parameter INIT_FILE = "../../rtl/data/digites.mem" ,
    parameter WIDTH =8,
    parameter DEPTH=160
) (
    input logic clk, rst,
    input logic [$clog2(DEPTH)-1:0] addr,
    output logic [WIDTH-1 : 0] dout

);
reg [WIDTH-1:0] rom [0:DEPTH-1];

initial $readmemb(INIT_FILE, rom);

always_ff @( posedge clk ) begin
        dout <= rom[addr];
end




endmodule