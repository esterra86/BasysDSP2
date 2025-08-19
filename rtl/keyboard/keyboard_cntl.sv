module keyboard_cntl 
#(
    parameter XPOS = 1+2,
    parameter YPOS = 10,
    parameter N_LOCK= 2
)(
    input logic clk, rst, 
    input logic sys_vsync,
    input logic [11:0] m_x,
    input logic [11:0] m_y,
    input logic open_btn,
    input logic [1:0] close_btn,
    input logic m_left,
    output logic [8:0] buttons,
    output logic pressed,
    output logic is_key_on
    
);

logic [8:0] buttons_nxt,pos_to_btn; //withput zero for now
logic active_pos, pressed_nxt, active; 
logic [$clog2(N_LOCK)-1:0] cnt_lock;

typedef enum logic { 
    IDLE,
    LOCK
} tState;
tState state, state_nxt;

pos_to_btn #(.XPOS(XPOS), .YPOS(YPOS), .YW(12), .XW(12) )
u_btnpos 
(.y(m_y), .x(m_x), .active(active_pos), .buttons(pos_to_btn));

always_ff @( posedge clk ) begin
    if(rst) is_key_on <=0;
    else if(open_btn) is_key_on <=1;
    else if(close_btn !=0) is_key_on <=0;
end
always_comb begin
    active = active_pos && is_key_on;

    case (state)
        IDLE:  state_nxt = (active && m_left) ? LOCK : IDLE;
        LOCK: state_nxt = cnt_lock<N_LOCK ? LOCK : IDLE;
    endcase

    case (state)
        IDLE: begin buttons_nxt = (active && m_left) ? pos_to_btn : '0; 
        pressed_nxt=  (active && m_left) ? 1 : 0; end
        LOCK: begin buttons_nxt = buttons; pressed_nxt=1; end
    endcase
end

always_ff @( posedge clk ) begin
    if(rst) begin
        state <= IDLE;
        buttons <= '0;
        pressed <='0;
    end else begin
        state <= state_nxt;
        buttons <= buttons_nxt;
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