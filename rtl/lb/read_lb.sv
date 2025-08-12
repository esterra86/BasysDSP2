module read_lb
    #(
        parameter ADDRW = 6,
        parameter ADDR_MAX = 48,
        parameter SCALE =2,
        parameter H = 64,
        parameter W= 48
    )
    (
        input logic rst,
        input logic clk_display,
        display_if.IN in_time,
        output logic [ADDRW-1:0] addr_rd,
        output logic display,
        output logic y_in_range
    );

    logic [$clog2(SCALE):0] cnt_xscale;
    logic x_in_range, xscale_rst;
      
    always_comb begin
        x_in_range = (in_time.sx >= 0 && in_time.sx < SCALE*W) ;
        y_in_range = (in_time.sy >= 1 && in_time.sy < (1 +SCALE * H)) ;
        xscale_rst = cnt_xscale == SCALE-1; 
    end
    
    always_ff @(posedge clk_display) begin
        if (in_time.hsync || rst) begin
            addr_rd <= 0;
            cnt_xscale <= 0;
        end else if (display) begin
            cnt_xscale <= (xscale_rst) ? 0 : cnt_xscale+1;
            addr_rd <= (xscale_rst) ? addr_rd+1 : addr_rd;
        end
    end
    
    assign display = y_in_range && x_in_range;
    
endmodule