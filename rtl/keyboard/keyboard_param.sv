

 package keyboard_param;

   localparam K_FILE = "../../rtl/data/k6_100x136.mem";

   localparam NULL = 12'o7777;
   localparam DEL = 12'o1000;
   localparam CANCEL = 2'b10;
   localparam ACCEPT = 2'b01;

  localparam N_CHAR =2;
  localparam CHAR_W =8;
  localparam CHAR_H=16
  localparam BOX_XPOS = 20;
  localparam BOX_YPOS = 10;
  localparam BOX_W = (2+CHAR_W+2)*N_CHAR;
  localparam BOX_H = 2+CHAR_H+2


   localparam KEYBOARD_H = 136;
   localparam KEYBOARD_W = 100;

   localparam BTN_H=25;
   localparam BTN_W=25;

   localparam SPACEX=6;
   localparam SPACEY=5;

   localparam OFFSET_X=8;
   localparam OFFSET_Y=15;

   localparam CANCEL_XPOS =68;
   localparam CANCEL_YPOS =2;
   localparam CANCEL_W= 8;
   localparam CANCEL_H=10;

   localparam OK_XPOS =71;
   localparam OK_YPOS =71;
   localparam OK_W =8;
   localparam OK_H =10;

    
endpackage
    