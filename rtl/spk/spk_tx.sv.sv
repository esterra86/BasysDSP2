`timescale 1ns / 1ps

module top ( 
    input  logic bclk,clk100,             
    input  logic rst, 
    input logic fcw_up, fcw_dn,            
    output logic lrclk, dout,
    output logic [15:0] fcw
    );

localparam RAM_D = 256;
logic [$clog2(RAM_D)-1:0] addra, addrb;
logic [7:0] data_cordic, dout_ram1;
logic [15:0] data_convert;
logic gen_data, start_gen, rd_ram, valid;

// generate lrclk
div_sig #(.N(16))u_lrclk (.clk(clk100),.rst,.sig_in(bclk),.sig_out(lrclk) );

//memory
ram_1 u_ram1
(
    .clka(clk100),
    .wea(valid),
    .addra,
    .dina(data_cordic),
    .clkb(clk100),
    .addrb,
    .enb(rd_ram),
    .doutb(dout_ram1)
);
// generate and write data
posedge_detector u_det1 ( .rst, .clk(clk100), .sig_in(addrb==(RAM_D-1)), .out(start_gen) );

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
posedge_detector u_det5 ( .rst, .clk(clk100), .sig_in(lrclk), .out(rd_ram) ); // rigth channel

always_ff @( posedge clk100 or posedge rst ) begin
    if(rst) addrb <=0;
    else if(rd_ram) addrb <= (addrb< RAM_D-1) ? addrb +1 : 0;
end

q6_to_16pcm u_convert(
    .q26_in(dout_ram1),     // Q2.6 signed input (8-bit)
    .pcm16_out(data_convert)   // 16-bit PCM output
);

//send data outside
logic pos_lrclk, lrclk_b0, pos_bclk,neg_bclk, load;
posedge_detector u_det2 ( .rst, .clk(clk100), .sig_in(lrclk), .out(pos_lrclk));
posedge_detector u_det3( .rst, .clk(clk100), .sig_in(bclk), .out(pos_bclk) );
negedge_detector u_det6( .rst, .clk(clk100), .sig_in(bclk), .out(neg_bclk) );
//negedge_detector u_det4( .rst, .clk(clk100), .sig_in(lrclk_b0), .out(load));

always_ff @(posedge clk100) begin
    if(rst) lrclk_b0 <=0;
    else if(pos_lrclk) lrclk_b0 <=1;
    else if(neg_bclk) lrclk_b0 <=0;
end

assign load = pos_lrclk;

serializer #(.W(16)) u_ser 
(    .clk(clk100),    .rst,  .load,  .shift_en(lrclk && pos_bclk && !lrclk_b0), .parallel_in(data_convert),    .serial_out(dout),    .busy()    
);

endmodule