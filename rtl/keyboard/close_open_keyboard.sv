module close_open_keyboard (
    input logic clk, rst,
    input logic m_right,
    display_if.IN in_time,
    output logic open_btn,
    output logic [1:0] close_btn
);
logic accept_range, cancel_range, box_range;
logic 
in_range #(.XPOS(OK_XPOS), .YPOS(OK_YPOS), .W(OK_W), .H(OK_H), .SCALE(1)) u_accept
(.x(in_time.sx), .y(in_time.sy), .active(accept_range));

in_range #(.XPOS(CANCEL_XPOS), .YPOS(CANCEL_YPOS), .W(CANCEL_W), .H(CANCEL_H), .SCALE(1)) u_cancel
(.x(in_time.sx), .y(in_time.sy), .active(cancel_range));

in_range #(.XPOS(BOX_XPOS), .YPOS(BOX_YPOS), .W(BOX_W), .H(BOX_H), .SCALE(1)) u_box
(.x(in_time.sx), .y(in_time.sy), .active(box_range));

always_ff @( posedge clk ) begin : blockName
    if(rst) begin
        open_btn <=0;
        close_btn<='0;
    end else if(m_right) begin
        open_btn <= box_range;
        close_btn <= {close_range, accept_range};
    end else begin
        open_btn <= '0;
        close_btn <='0;
    end
end
endmodule