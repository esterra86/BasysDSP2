module mic_rx
#(
    parameter DATAW = 8
)(
    input logic ws,rst,
    input logic bclk, clk_sys,
    input logic din,
    output logic wea, 
    output logic addra
);
localparam ADDR_MAX=5;
logic [DATAW-1:0] deser_dout;
logic [$clog2(DATAW):0] cnt_bits;
logic valid_in, valid_out;

posedge_detector u_det2 (.rst, .clk(bclk),.sig_in(valid_out),.out(wea));


deserializer 
#( .DESERIALIZER_WD(8)) u_deser
(
    .clk(bclk),
    .rst,
    .valid_in,
    .data_in(din),
    .data_out(deser_dout),
    .valid_out 
);
    
simple_reg #(.W(8), .D(5)   
) u_reg (
    .clk_wr(bclk), 
    .we(wea),
    .addr_wr(addra),
    .din(deser_dout),
    .clk_rd(),
    .addr_rd(), 
    .dout()
);

always_ff @( posedge bclk ) begin
    if(rst) cnt_bits <=0;
    else if(ws && cnt_bits<DATAW) cnt_bits <= cnt_bits+1;
    else if(ws==0) cnt_bits<=0;
end

assign valid_in = ws && cnt_bits<DATAW;

always_ff @( posedge bclk ) begin : cnt_addra
    if(rst) addra <=0;
    else if(wea) addra <= addra<ADDR_MAX ? addra+1 : 0;
end
endmodule