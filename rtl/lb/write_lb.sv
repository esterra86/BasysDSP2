module write_lb
#(
    parameter ADDR_WR = 6,
    parameter ADDR_RD = 12,
    parameter ADDRW_WR =$clog2(ADDR_WR),
     parameter ADDRW_RD =$clog2(ADDR_RD),
    parameter SCALE =2,
    parameter H = 64,
    parameter W= 48
)
(
    input logic rst,
    input logic clk,
    display_if.IN in_time,
    output logic [ADDRW_WR-1:0] addr_wr,
    output logic [ADDRW_RD-1:0] addr_rd,
    output logic we
);

logic sys_hsync, sys_vsync;
logic [ADDRW_WR-1:0] addr_wr_nxt;
logic [$clog2(SCALE):0] cnt_yscale;
logic [$clog2(W)-1:0] cnt_line;
logic y_in_range, yscale_rst, yactive;

typedef enum logic 
{
    WRITE,
    IDLE
} tState;
tState state, state_nxt;

posedge_detector u_det_vsync
(
    .clk(clk),
    .rst,
    .sig_in(in_time.vsync),
    .out(sys_vsync)
);

posedge_detector u_det_hsync
(
    .clk(clk),
    .rst,
    .sig_in(in_time.hsync),
    .out(sys_hsync)
);

always_comb begin
    y_in_range = (in_time.sy >= 0 && in_time.sy < H*SCALE) ;
    yscale_rst = cnt_yscale == SCALE-1;
    yactive = yscale_rst && y_in_range;
end

always_ff @(posedge clk) begin
    if (sys_vsync || rst) begin
        cnt_line <= 0;
        cnt_yscale <= SCALE-1;
    end else if (sys_hsync && y_in_range) begin
        cnt_yscale <= (yscale_rst) ? 0 : cnt_yscale+1;
        cnt_line <= (yscale_rst) ? cnt_line+1 : cnt_line;
    end
end


always_comb begin
    case(state)
        IDLE: state_nxt = (yactive && sys_hsync) ? WRITE : IDLE;
        WRITE: state_nxt = (addr_wr_nxt < ADDR_WR) ? WRITE : IDLE;
    endcase
end



always_ff @(posedge clk) begin
    if(rst) begin
        state <= IDLE;
    end else begin
        state <= state_nxt;
    end
end

always_ff @(posedge clk) begin
    if(state == IDLE) begin
        addr_wr_nxt <= 0;
        we <=0;
    end else if(state == WRITE) begin
        we<=1;
        addr_wr_nxt <= addr_wr_nxt +1;
    end
end

always_ff @(posedge clk) begin
    if(rst || sys_vsync) begin
        addr_rd <= 0;
    end else if(state == WRITE) begin
        addr_rd <= addr_rd +1;
        addr_wr <= addr_wr_nxt;
    end
end




endmodule