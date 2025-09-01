

 package keybox_param;

   localparam K_FILE = "../../rtl/data/k8_75x118.mem";
   localparam COLOR_FILE=  "../../rtl/data/color/k8_75x118_pal.mem";
   localparam N_LOCK =1;

   localparam NULL = 4'hb;
   localparam DEL = 4'he;
   localparam OK = 4'hd;

  localparam N_CHAR =3;
  localparam CHAR_W =8;
  localparam CHAR_H=16;
  localparam BOX_OFFSET=2;
  localparam BORDER=5;
  localparam TEXT_W = CHAR_W*N_CHAR;
  localparam BOX_W = 1*(BORDER +BOX_OFFSET) + TEXT_W;
  localparam BOX_H = 1*(BORDER +BOX_OFFSET) + CHAR_H;
  localparam TEXT_X = BORDER +BOX_OFFSET;
  localparam TEXT_Y = BORDER +BOX_OFFSET;



   localparam KEYBOARD_H = 118;
   localparam KEYBOARD_W = 75;

   localparam BTN_H=25;
   localparam BTN_W=20;
   localparam SPACEX=3;
   localparam SPACEY=3;
   localparam OFFSET_X=5;
   localparam OFFSET_Y=4;

    
endpackage
    