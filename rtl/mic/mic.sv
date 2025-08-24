module mic (
    input logic ws,
    input logic bclk, clk_sys,
    input logic din
);
    
deserializer 
#( .DESERIALIZER_WD()
)
(
    input logic clk,
    input logic rst,
    input logic valid_in,
    input logic data_in,

    output logic [DESERIALIZER_WD-1:0] data_out,
    output logic valid_out 
);
    
    ram_8_256 u_ram1
(
    .clka(clk_sys),
    .wea,
    .addra,
    .dina(data_convert),
    .clkb(clk_display),
    .addrb,
    .enb(display),
    .doutb(dout_ram1)
);
always_ff @( posedge clk_sys ) begin : blockName
    if(rst) wea <=0;
    else if(sys_vsync && valid) wea<=1;
    else if (addra == DEPTH-1) wea <=0;
    else wea<=wea;
end

always_ff @( posedge clk_sys ) begin : cnt_addra
    if(rst) addra <=0;
    else addra <= wea ? addra+1 : 0;
end
endmodule