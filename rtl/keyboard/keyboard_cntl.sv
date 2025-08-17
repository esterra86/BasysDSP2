module keyboard_cntl 
#(
    parameter XPOS = 1+2,
    parameter YPOS = 10,
    parameter BTN_W = 60,
    parameter BTN_H = 128,
    parameter N_LOCK= 2
)(
    input logic clk, rst, 
    input logic vsync,
    input logic [11:0] m_x,
    input logic [11:0] m_y,
    input logic m_left,
    output logic [8:0] buttons,
    output logic pressed
    
);

logic [8:0] buttons_nxt,pos_to_btn; //withput zero for now
logic active_buttons, pressed_nxt, sys_vsync; 
logic [$clog2(N_LOCK)-1:0] cnt_lock;

typedef enum logic { 
    IDLE,
    LOCK
} tState;
tState state, state_nxt;

pos_to_btn #(.XPOS(XPOS), .YPOS(YPOS), .BTN_W(BTN_W), .BTN_H(BTN_H), .YW(12), .XW(12)) u_btnpos 
(.y(m_y), .x(m_x), .active(active_buttons), .buttons(pos_to_btn));

posedge_detector u_det_vsync ( .clk, .rst, .sig_in(vsync), .out(sys_vsync));

always_comb begin
    case (state)
        IDLE:  state_nxt = (active_buttons && m_left) ? LOCK : IDLE;
        LOCK: state_nxt = cnt_lock<N_LOCK ? LOCK : IDLE;
    endcase

    case (state)
        IDLE: begin buttons_nxt = (active_buttons && m_left) ? pos_to_btn : '0; 
        pressed_nxt=  (active_buttons && m_left) ? 1 : 0; end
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