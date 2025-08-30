module cordic_display
(
    input logic clk_sys,
    input logic clk_display,
    input logic rst,
    display_if.IN in_time,
    display_if.OUT out_time,
    rgb_if.IN in_paint,
    rgb_if.OUT out_paint
);
localparam COORDW = 10;
localparam DATAW = 8;
localparam DEPTH = 256;
localparam W=256;//8BIT
localparam H = 256; //DEPTH - LICZBA PRÓBEK

logic [DATAW-1:0] data_cordic;
logic [DATAW-1:0] data_convert, dout_ram1;

logic [$clog2(DEPTH)-1:0] addra, addrb;
logic display, valid, wea;

assign display = (in_time.sx >= 0 && in_time.sx < W) && (in_time.sy >= 1 && in_time.sy < (1 + H)) ;

posedge_detector u_det_hsync ( .clk(clk_sys), .rst, .sig_in(in_time.hsync), .out(sys_hsync));
posedge_detector u_det_vsync (  .clk(clk_sys), .rst, .sig_in(in_time.vsync), .out(sys_vsync));

cordic_wrapper u_c1 (.rst, .clk(clk_sys), .valid,  .dout(data_cordic) );


sint8_to_uint8 u_convert( .din(data_cordic), .dout(data_convert));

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

always_ff @( posedge clk_display ) begin : cnt_addrB
    if(rst||sys_hsync) addrb <=0;
    else if(display) addrb <= addrb+1;
end


logic active;
assign active = dout_ram1 == in_time.sy[7:0];
always_ff @(posedge clk_display) begin
    if (display && active) begin
        out_paint.rgb <= 12'h777;
    end else
        out_paint.rgb <= in_paint.rgb;
end


delay_timing #(.N(1))u_d1
    (
        .clk(clk_display),
        .in(in_time),
        .out(out_time)
    );

endmodule