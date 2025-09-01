`timescale 1ns / 1ps

module spk_tx 
#(parameter DATAW = 8
)( 
    input  logic bclk,clk100,             
    input  logic rst, 
    input  logic [7:0] data_to_send,          
    output logic lrclk, dout
    );


logic [15:0] data_convert, tx_buffer;
logic prepare_data;

// generate lrclk
div_sig #(.N(16))u_lrclk (.clk(clk100),.rst,.sig_in(bclk),.sig_out(lrclk) );


//convert nad load tx_buffer
posedge_detector u_det5 ( .rst, .clk(clk100), .sig_in(lrclk), .out(prepare_data) ); // rigth channel

u8_to_pcm16 u_convert(
    .u8(data_to_send),     // Q2.6 signed input (8-bit)
    .pcm16(data_convert)   // 16-bit PCM output
);

always_ff @( posedge clk100 ) begin
    if(prepare_data) tx_buffer <= data_convert;
end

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
(    .clk(clk100),    .rst,  .load,  .shift_en(lrclk && pos_bclk && !lrclk_b0), .parallel_in(tx_buffer),    .serial_out(dout),    .busy()    
);

endmodule