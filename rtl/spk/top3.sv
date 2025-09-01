`timescale 1ns / 1ps

module top ( 
    input  logic bclk,clk100,             
    input  logic rst, 
    input logic fcw_up, fcw_dn,            
    output logic lrclk, dout,
    output logic [15:0] fcw
    );


logic gen_data, start_gen;

// generate lrclk
div_sig #(.N(16))u_lrclk (.clk(clk100),.rst,.sig_in(bclk),.sig_out(lrclk) );


// read data from ram and convert
posedge_detector u_det5 ( .rst, .clk(clk100), .sig_in(lrclk), .out(rd_ram) ); // rigth channel


//send data outside
logic pos_lrclk, lrclk_b0, pos_bclk,neg_bclk, load;
posedge_detector u_det2 ( .rst, .clk(clk100), .sig_in(lrclk), .out(pos_lrclk));
posedge_detector u_det3( .rst, .clk(clk100), .sig_in(bclk), .out(pos_bclk) );
negedge_detector u_det6( .rst, .clk(clk100), .sig_in(bclk), .out(neg_bclk) );

always_ff @(posedge clk100) begin
    if(rst) lrclk_b0 <=0;
    else if(pos_lrclk) lrclk_b0 <=1;
    else if(neg_bclk) lrclk_b0 <=0;
end
assign load = pos_lrclk;

logic [15:0] shift;
always_ff @(posedge clk100) begin
    if(rst) shift <=1;
    else if(load) shift <= shift <<1;
end

serializer #(.W(16)) u_ser 
(    .clk(clk100),    .rst,  .load,  .shift_en(lrclk && pos_bclk && !lrclk_b0), .parallel_in(shift),    .serial_out(dout),    .busy()    
);

endmodule