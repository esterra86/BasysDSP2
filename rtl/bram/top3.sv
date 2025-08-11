module top
#(
    parameter WIDTH = 8,
    parameter DEPTH = 10
)
(
    input logic rst,
    input logic clk,
    input logic we,
    input logic [WIDTH-1:0] din,
    output logic [WIDTH-1:0] dout
);

logic [WIDTH-1:0] data1 [DEPTH-1:0];
logic [WIDTH-1:0] data2;
logic [$clog2(DEPTH)-1:0] addr1,addr1_late, addr2;
logic b2_write_done, b2_read_done, b1_write_done ;
logic we1,  we2, rd1, rd2;

always_comb begin
    b1_write_done = addr1 == DEPTH-1;
    b2_read_done = addr2 == DEPTH-1;
end

always_ff @( posedge clk ) begin : bram1_cntl
    if(rst) we1 <=0;
    else if(we && !b1_write_done)  we1 <=1;
    else we1<=0;
    rd1<= b1_write_done;
    we2<= rd1 && b1_write_done;
end  
always_ff @( posedge clk ) begin : bram1_addr
    if(rst) addr1 <=0;
    else if(we && !b1_write_done)  addr1 <= addr1+1;
    else if(we2) addr1 <=0;
    addr1_late <= addr1;
end

always_ff @( posedge clk ) begin : bram2_cntl
    if(rst) rd2<=0; 
    else if(b2_write_done) rd2<=1;
    else if(b2_read_done) rd2 <=0;
end

always_ff @( posedge clk ) begin : bram2_addr
    if(rst) addr2 <= 0;
    else  addr2 <= (rd2) ? addr2+1:0; 
end


bram1 #(.WIDTH(WIDTH), .DEPTH(DEPTH)) u_b1
(
    .clk,
    .rst,
    .we(we1),
    .rd(rd1),
    .addr_wr(addr1_late),
    .data_in(din),
    .data_out(data1)
);

bram2 #(.WIDTH(WIDTH), .DEPTH(DEPTH)) u_b2
(
    .clk,
    .rst,
    .we(we2),
    .rd(rd2),
    .addr_rd(addr2),
    .data_in(data1),
    .ready(b2_write_done),
    .data_out(data2)
);

assign dout = data2;
endmodule