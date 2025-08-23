module pos_to_btn #(
    parameter XPOS = 1+2,
    parameter YPOS = 10,
    parameter COORDW=11
)(
    input logic [COORDW-1:0] x,
    input logic [COORDW-1:0] y,
    output logic [4:0] btn,
    output logic active
);

import keyboard_param::*;

in_range #(.XPOS(XPOS+X_BTN0), .YPOS(Y_BTN0), .W(BTN_W), .H(BTN_H), .COORDW(COORDW)) u_btn0
(.x, .y, .active(btn0));

in_range #(.XPOS(XPOS+X_BTN1), .YPOS(Y_BTN1), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn1
(.x, .y, .active(btn1));
in_range #(.XPOS(XPOS+X_BTN2), .YPOS(Y_BTN2), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn2
(.x, .y, .active(btn2));
in_range #(.XPOS(XPOS+X_BTN3), .YPOS(Y_BTN3), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn3
(.x, .y, .active(btn3));

in_range #(.XPOS(XPOS+X_BTN4), .YPOS(Y_BTN4), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn4
(.x, .y, .active(btn4));
in_range #(.XPOS(XPOS+X_BTN5), .YPOS(Y_BTN5), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn5
(.x, .y, .active(btn5));
in_range #(.XPOS(XPOS+X_BTN6), .YPOS(Y_BTN6), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn6
(.x, .y, .active(btn6));

in_range #(.XPOS(XPOS+X_BTN7), .YPOS(Y_BTN7), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn7
(.x, .y, .active(btn7));
in_range #(.XPOS(XPOS+X_BTN8), .YPOS(Y_BTN8), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn8
(.x, .y, .active(btn8));
in_range #(.XPOS(XPOS+X_BTN9), .YPOS(Y_BTN9), .W(BTN_W), .H(BTN_H) ,.COORDW(COORDW)) u_btn9
(.x, .y, .active(btn9));

in_range #(.XPOS(XPOS+X_OK), .YPOS(Y_OK), .W(2*BTN_W), .H(2*BTN_H) ,.COORDW(COORDW)) u_ok
(.x, .y, .active(ok));
in_range #(.XPOS(XPOS+X_DEL), .YPOS(Y_DEL), .W(2*BTN_W), .H(2*BTN_H) ,.COORDW(COORDW)) u_del
(.x, .y, .active(del));

always_comb begin
    case ({ok, del, btn0,btn1,btn2,btn3,btn4,btn5, btn6,btn7, btn8, btn9})
        12'h800: btn=OK;
        12'h400: btn=DEL;
        12'h200: btn=0;
        12'h100: btn=1; 
        12'h080: btn=2;
        12'h040: btn=3; 
        12'h020: btn=4;
        12'h010: btn=5; 
        12'h008: btn=6;
        12'h004: btn=7; 
        12'h002: btn=8;
        12'h001: btn=9; 
        default: btn= NULL;
    endcase

    active = btn !=NULL;
end

endmodule