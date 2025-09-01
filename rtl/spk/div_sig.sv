module div_sig #(
    parameter N = 32,
    parameter EDGE = 0
)(
    input  logic clk,
    input  logic rst,
    input  logic sig_in,
    output logic sig_out
);

    logic sigin_edge;  

    generate
        if (EDGE) begin
            posedge_detector u_det (
                .rst    (rst),
                .clk    (clk),
                .sig_in (sig_in),
                .out    (sigin_edge)
            );
        end else begin
            negedge_detector u_det (
                .rst    (rst),
                .clk    (clk),
                .sig_in (sig_in),
                .out    (sigin_edge)
            );
        end
    endgenerate

    logic [$clog2(N)-1:0] cnt_edge;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt_edge <= '0;
            sig_out <= 0;
        end else if (sigin_edge) begin
            if (cnt_edge == N-1) begin
                cnt_edge <= '0;
                sig_out <= ~sig_out;
            end else begin
                cnt_edge <= cnt_edge + 1;
            end
        end
    end

endmodule

/*
generate lrclk
negedge_detector u_det3 ( .rst, .clk(clk100), .sig_in(bclk), .out(bclk_neg) );
logic [$clog2(32):0] cnt_lrclk;
always_ff @(posedge clk100) begin
    if(rst) begin 
        cnt_lrclk <=0;
        lrclk <=0;
    end else if(bclk_neg) cnt_lrclk <= cnt_lrclk<31 ? cnt_lrck+1 :0;
    else if(cnt_lrclk==31 && bclk_neg) lrclk<= ~lrclk;
end
*/