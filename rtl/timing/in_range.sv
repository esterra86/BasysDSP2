module in_range 
#(
    parameter YPOS = 1,
    parameter XPOS=10,
    parameter W= 16,
    parameter H=16,
    parameter SCALE =2,
    parameter COORDW=11
)( 
    input logic [COORDW-1:0] x,y, 
    output logic x_in_range,y_in_range, active
);

always_comb begin
    x_in_range = (x >= XPOS && x < XPOS+W*SCALE); 
    y_in_range = (y >= YPOS && y < (YPOS + H*SCALE)) ;
    active = x_in_range && y_in_range;
end
endmodule