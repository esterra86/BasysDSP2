module key_cntl 
#(
    parameter XPOS = 1+2,
    parameter YPOS = 10
)(
    input logic clk, rst, 
    input logic sys_vsync,
    input logic [11:0] m_x,
    input logic [11:0] m_y,
    input logic m_left, start_key,
    output logic [3:0] btn,
    output logic pressed    
);
import keybox_param::*;

logic [3:0] btn_nxt,pos_to_btn; //withput zero for now
logic active_pos, active, is_key_on, pressed_nxt; 
logic [$clog2(N_LOCK)-1:0] cnt_lock;

typedef enum logic { 
    IDLE,
    LOCK
} tState;
tState state, state_nxt;

key_pos_to_btn #(.XPOS(XPOS), .YPOS(YPOS), .YW(12), .XW(12) )
u_btnpos 
(.clk(clk), .y(m_y), .x(m_x), .active(active_pos), .btn(pos_to_btn));

always_ff @( posedge clk ) begin
    if(rst) is_key_on <=0;
    else if(start_key) is_key_on <=1;
    else if(btn == OK) is_key_on <=0;
end

always_comb begin
    active = active_pos && is_key_on;

    case (state)
        IDLE:  state_nxt = (active && m_left) ? LOCK : IDLE;
        LOCK: state_nxt = cnt_lock==N_LOCK-1 ? IDLE : LOCK;
    endcase

    case (state)
        IDLE: begin btn_nxt = (active && m_left) ? pos_to_btn : NULL;
            pressed_nxt = (active && m_left) ? 1 : 0;   end
        LOCK: begin btn_nxt = btn;  
            pressed_nxt = 1;
        end
    endcase
end

always_ff @( posedge clk ) begin
    if(rst) begin
        state <= IDLE;
        btn <= '0;
    end else begin
        state <= state_nxt;
        btn <= btn_nxt;
        pressed <= pressed_nxt;
    end
end

always_ff @( posedge clk ) begin
    if(rst) cnt_lock<=0;
    else if(state==IDLE) cnt_lock <=0;
    else if(state == LOCK && sys_vsync) cnt_lock <= cnt_lock+1;
    else cnt_lock <= cnt_lock;
end


endmodule