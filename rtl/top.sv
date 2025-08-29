`timescale 1ns / 1ps

module top ( 
    input  logic bclk,clk100,             
    input  logic rst, 
    input logic fcw_up, fcw_dn,            
    output logic lrclk, dout,
    output logic [15:0] fcw
    );

localparam RAM_D = 256;
//generate clocks
logic [$clog2(RAM_D)-1:0] addra, addrb;
logic [7:0] data_cordic, dout_ram1;
logic [15:0] data_convert;
logic load, gen_data, start_gen, rd_ram, valid;

 
  freq_div_neg #( .N(32)) u_lrclk
 (   .clk(bclk),   .rst,   .clk_out(lrclk) );

//memory
ram_1 u_ram1
(
    .clka(clk100),
    .wea(valid),
    .addra,
    .dina(data_cordic),
    .clkb(bclk),
    .addrb,
    .enb(rd_ram),
    .doutb(dout_ram1)
);
// generate and write data
posedge_detector u_det2 ( .rst, .clk(clk100), .sig_in(addrb==(RAM_D-1)), .out(start_gen) );

always_ff @( posedge clk100 ) begin
  if(rst) gen_data <=1;
  else if(start_gen) gen_data <= 1;
  else if(addra == RAM_D-1) gen_data <=0;
end

always_ff @( posedge clk100 ) begin
    if(rst) addra <=0;
    else if(valid) addra <= (addra< RAM_D-1) ? addra +1 : 0;
end

cordic_wrapper_v2 u_c1 
(.rst, .clk(clk100), .run(gen_data), 
.fcw_dn, .fcw_up, .valid,  .dout(data_cordic), .fcw );

// read data from ram and convert
posedge_detector u_det1 ( .rst, .clk(bclk), .sig_in(lrclk), .out(rd_ram) ); // rigth channel

always_ff @( posedge bclk or posedge rst ) begin
    if(rst) addrb <=0;
    else if(rd_ram) addrb <= (addrb< RAM_D-1) ? addrb +1 : 0;
end

q6_to_16pcm u_convert(
    .q26_in(dout_ram1),     // Q2.6 signed input (8-bit)
    .pcm16_out(data_convert)   // 16-bit PCM output
);

//send data outside
always_ff @( posedge bclk ) begin
    load <=rd_ram;
end
serializer #(.W(16)) u_ser 
(    .clk(bclk),    .rst,  .load,  .shift_en(lrclk), .parallel_in(data_convert),    .serial_out(dout),    .busy()    
);

endmodule