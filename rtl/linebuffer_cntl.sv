module linebuffer_cntl #(
    parameter ROM_W=20,
    parameter LB_W=20
) (
    input logic rst, clk_rd, clk_wr,
    input logic en_rom, en_rd, en_wr,
    input logic rst_wr, rst_rd, rst_rom,
    output logic [$clog2(ROM_W)-1:0] addr_rom,
    output logic [$clog2(LB_W)-1:0] addr_rd, addr_wr
);
always_ff @( posedge clk_wr ) begin
    if(rst ||rst_rom) addr_rom <= 0;
    else if(en_rom) addr_rom <= addr_rom +1;
end


always_ff @( posedge clk_wr ) begin
    if(rst || rst_wr) addr_wr <= 0;
    else if(en_wr) addr_wr <= addr_wr+1;
end


always_ff @( posedge clk_rd ) begin
    if(rst||rst_rd) addr_rd <='0;
    else if(en_rd) addr_rd <= addr_rd+1;
end
endmodule