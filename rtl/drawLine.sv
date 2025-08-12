module drawLine
    #(
        parameter COORDW = 10
    )
    (
        input logic clk,
        input logic rst,
        input logic start,
        input logic [COORDW-1:0] y0,x0,
        input logic [COORDW-1:0] y1,x1,
        output logic [COORDW-1:0] y,x,
        output logic done, drawing
    );

// dx is range of x
logic signed [COORDW:0] dx,dy;
logic signed [COORDW+1:0] p_nxt, p;
logic [COORDW-1:0] y_nxt,x_nxt;
logic done_nxt, drawing_nxt;



typedef enum logic 
{
    CALC,
    IDLE
} tState;
tState state, state_nxt;

always_comb begin
    case(state)
        IDLE: state_nxt = (start) ? CALC : IDLE;
        CALC: state_nxt = (x<x1) ? CALC : IDLE;
    endcase
end

always_ff @(posedge clk) begin
    if(rst) begin
        state <= IDLE;
    end else begin
        state <= state_nxt;
    end
end

always_comb begin
    case(state)
        IDLE: begin
            dy = y1 - y0;
            dx = x1-  x0;
            {x_nxt, y_nxt} = {x0,y0};
            p_nxt = 2*dy-dx; //initial p
            done_nxt =0;
            drawing_nxt =0;
        end
        CALC: begin
            y_nxt = (p>=0) ? y+1 : y;
            p_nxt = (p>=0) ? p + 2*dy - 2*dx : p + 2*dy;
            x_nxt = x +1;
            done_nxt = x==x1-1;
            drawing_nxt =1;
        end            
    endcase
end

always_ff @(posedge clk) begin
    if(rst) begin
        done <=0;
    end else begin
        {x,y} <= {x_nxt, y_nxt};
        p <= p_nxt;
        done <= done_nxt;
        drawing <= drawing_nxt;
    end
end
endmodule