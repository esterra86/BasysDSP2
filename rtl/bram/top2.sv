module top
#(
    parameter WIDTH = 8,
    parameter DEPTH = 10
)
(
    input logic rst,
    input logic clk,
    input logic start,
    input logic [WIDTH-1:0] din,
    output logic [WIDTH-1:0] dout
);

logic [WIDTH-1:0] data1 [DEPTH-1:0];
logic [WIDTH-1:0] data2;
logic [$clog2(DEPTH)-1:0] addr1, addr2;
logic b2_ready, we1, we2, rd1, rd2;



typedef enum logic [3:0] { 
    IDLE = 4'b0000,
    WR1 = 4'b1000,
    RD1= 4'b0100,
    WR2= 4'b0010,
    RD2 = 4'b0001
} tState;
tState state, state_nxt;

always_comb begin
    case (state)
        IDLE: state_nxt = start ? WR1 : IDLE;
        WR1:  state_nxt = addr1 < DEPTH-1 ? WR1 : WR2;
        WR1:  state_nxt = addr1 < DEPTH-1 ? WR1 : WR2;
        WR2:  state_nxt = b2_ready ? RD2 : WR2;
        RD2:  state_nxt = addr2 < DEPTH-1 ? RD2 : IDLE;
        default: state_nxt = IDLE;
    endcase
end

always_ff @( posedge clk ) begin
    state <= rst ? IDLE : state_nxt;
end

always_ff @( posedge clk ) begin
    if(rst) begin
        addr1 <=0;
        addr2 <=0;
    end else begin
        addr1 <= (state == WR1) ? addr1+1 :0;
        addr2 <= (state == RD2) ? addr2+1 :0;
    end
    
end

assign {we1, rd1, we2, rd2} = state;
bram1 #(.WIDTH(WIDTH), .DEPTH(DEPTH)) u_b1
(
    .clk,
    .rst,
    .we(we1),
    .rd(rd1),
    .addr_wr(addr1),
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
    .ready(b2_ready),
    .data_out(data2)
);

assign dout = data2;
endmodule