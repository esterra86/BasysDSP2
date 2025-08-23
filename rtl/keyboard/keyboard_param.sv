

 package keyboard_param;

   localparam K_FILE = "../../rtl/data/k8_75x118.mem";
   localparam COLOR_FILE=  "../../rtl/data/color/k8_75x118_pal.mem";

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

   localparam BTN_H=27;
   localparam BTN_W=22;
   localparam SPACEX=2;
   localparam SPACEY=1;
   localparam OFFSET_X=4;
   localparam OFFSET_Y=3;

  localparam X_BTN1 = OFFSET_X ;
  localparam Y_BTN1 = OFFSET_Y ;
  localparam X_BTN2 = OFFSET_X + BTN_W +SPACEX;
  localparam Y_BTN2 = OFFSET_Y ;
  localparam X_BTN3 = OFFSET_X + 2*BTN_W +2*SPACEX;
  localparam Y_BTN3 = OFFSET_Y ;

  localparam X_BTN4 = OFFSET_X ;
  localparam Y_BTN4 = OFFSET_Y + BTN_H + SPACEY ;
  localparam X_BTN5 = OFFSET_X + BTN_W +SPACEX;
  localparam Y_BTN5 = OFFSET_Y + BTN_H + SPACEY ;
  localparam X_BTN6 = OFFSET_X + 2*BTN_W +2*SPACEX;
  localparam Y_BTN6 = OFFSET_Y + BTN_H + SPACEY ;

  localparam X_BTN7 = OFFSET_X ;
  localparam Y_BTN7 = OFFSET_Y + 2*(BTN_H + SPACEY) ;
  localparam X_BTN8 = OFFSET_X + BTN_W +SPACEX;
  localparam Y_BTN8 = OFFSET_Y + 2*(BTN_H + SPACEY) ;
  localparam X_BTN9 = OFFSET_X + 2*BTN_W +2*SPACEX;
  localparam Y_BTN9 = OFFSET_Y + 2*(BTN_H + SPACEY) ;

  localparam X_BTN0 = OFFSET_X ;
  localparam Y_BTN0 = OFFSET_Y + 3*(BTN_H + SPACEY);

  localparam X_OK = OFFSET_X + 3*(BTN_W +SPACEX);
  localparam Y_OK = OFFSET_Y + 2 *(BTN_H + SPACEY);

  localparam X_DEL = OFFSET_X + 3*(BTN_W +SPACEX);
  localparam Y_DEL = OFFSET_Y;

    
endpackage
    