module top
(
    input logic rst,
    input logic clk
);
localparam FCW = 16'h001;
localparam DEPTH  = 64 ;
localparam DATAW = 8;
localparam ADDR_B1 = $clog2(DEPTH)-1;
integer j;
logic valid_phase, valid_out;
logic signed [15:0] phase, fcw;
logic [DATAW-1:0] cos,sin;

logic [ADDR_B1:0] addr_b1;
logic [2:0] cntl_reg; // {we_b2, operation on data_b1, rd_b1}
logic [DATAW-1:0] data_b1 [0:DEPTH-1];
logic [DATAW-1:0] data_b2_in [0:DEPTH-1];



Controlled_Phase_Generator  u_CPG(
    .system_clock(clk),           // Master clock input
    .frequency_control_word(FCW), // Phase increment control
    .phase_accumulator_out(phase),  // Current phase value
    .output_valid_flag(valid_phase)       // Phase valid flag
);

cordic_1 u_cordic
(
    .aclk(clk),
    .s_axis_phase_tvalid(valid_phase),
    .s_axis_phase_tdata(phase),
    .m_axis_dout_tvalid(valid_out),
    .m_axis_dout_tdata({cos,sin})
  );

//----------------------------------------------------------------------------------------------
always_ff @( posedge clk ) begin
    if(rst) addr_b1<=0;
    else if (valid_out) addr_b1 <= addr_b1<DEPTH-1 ? addr_b1+1 : 0;
    else addr_b1 <= addr_b1;
end

always_ff @( posedge clk ) begin
    if(rst) cntl_reg <= 3'b000;
    else if (addr_b1 == DEPTH-1 && cntl_reg =='0) cntl_reg <= 3'b001;
    else if (cntl_reg != 0) cntl_reg <= cntl_reg <<1;
    else cntl_reg <= cntl_reg;
end

always_comb begin
    if(cntl_reg[1]) begin
         for (j = 0; j < DEPTH; j = j + 1) begin : READ_GEN
            data_b2_in[j] = data_b1[j];
         end
    end
end

  bram1 #(.WIDTH(DATAW), .DEPTH(DEPTH)) u_b1
(
    .clk,
    .rst,
    .we(valid_out),
    .rd(cntl_reg[0]),
    .addr_wr(addr_b1),
    .data_in(cos),
    .data_out(data_b1)
);


bram2 #(.WIDTH(DATAW), .DEPTH(DEPTH)) u_b2
(
    .clk,
    .rst,
    .we(cntl_reg[2]),
    .rd(0),
    .addr_rd(0),
    .data_in(data_b2_in),
    .data_out()
);
endmodule