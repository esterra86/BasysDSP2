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
logic [$clog2(DEPTH)-1:0] addr1,addr1_nxt, addr2;
logic b2_read_done,b2_write_done, b1_write_done, b1_data_ready;
logic we1, we1_nxt,  we2, rd1, rd2;
logic [2:0] cntl_reg;

typedef enum logic { 
    ACTIVE,
    WAIT
} tState;

tState b1_state, b1_state_nxt, b2_state_nxt, b2_state;

always_comb begin
    case (b1_state)
        ACTIVE: b1_state_nxt = b1_write_done ? WAIT : ACTIVE;
        WAIT: b1_state_nxt = b2_write_done ? ACTIVE : WAIT;
    endcase

    case (b2_state)
        WAIT: b2_state_nxt = b1_write_done ? ACTIVE : WAIT;
        ACTIVE: b2_state_nxt = b2_read_done ? WAIT : ACTIVE;
    endcase
end

always_ff @( posedge clk ) begin
    if(rst) begin
        b2_state <= WAIT;
        b1_state <= ACTIVE;
    end else begin
        b2_state <= b2_state_nxt;
        b1_state <= b1_state_nxt;
    end
end

always_comb begin 
    case (b1_state)
        ACTIVE: begin
            we1_nxt = we;
            b1_data_ready =0;
            addr1_nxt = we1 ? addr1+1 : addr1;
        end
        WAIT: begin
            we1_nxt =0;
            b1_data_ready = 1; 
            addr1_nxt = 0;
        end
    endcase
    b1_write_done = addr1 == DEPTH-1;
    b2_read_done = addr2 == DEPTH-1;
    {b2_write_done, we2, rd1} = cntl_reg;
    rd2 = b2_state == ACTIVE && cntl_reg==0;
end

always_ff @( posedge clk ) begin
    if(b2_state == WAIT && b1_data_ready) cntl_reg <= 3'b001;
    else if (cntl_reg !=0) cntl_reg <= cntl_reg <<1;
end

always_ff @( posedge clk ) begin : bram2_addr
    if(rst) begin
        addr2 <= 0;
        addr1 <= 0;
        we1<=0;
    end else begin
        addr1 <= addr1_nxt;
        we1 <= we1_nxt;
        addr2 <= rd2 ? addr2+1:0;
        
    end 
end

always_ff @( posedge clk ) begin : blockName
    if(rst) cntl_reg <=0;
    else if(b1_write_done) cntl_reg <=3'b001;
    else if(cntl_reg !=0)  cntl_reg <= cntl_reg<<1;
end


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
    .data_out(data2)
);

assign dout = data2;
endmodule