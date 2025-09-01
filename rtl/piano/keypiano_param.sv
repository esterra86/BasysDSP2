

 package keypiano_param;

   localparam COLOR_FILE = "../../rtl/piano/piano300x102_palette.mem";
   localparam K_FILE=  "../../rtl/piano/piano300x102.mem";
   localparam N_LOCK =3;

  localparam BTN_NR=17;



   localparam KEYBOARD_H = 102;
   localparam KEYBOARD_W = 300;

   localparam WHITE_H=100;
   localparam WHITE_W=23;
   localparam WHITE_SPACE=7;
   localparam WHITE_OFFSET_X=3;
   localparam WHITE_OFFSET_Y=2; //od dołu

   localparam BLACK_H=63;
   localparam BLACK_W=20;
   localparam BLACK_SMALL_SPACE=11;
   localparam BLACK_BIG_SPACE=41;
   localparam BLACK_OFFSET_X=19;
   localparam BLACK_OFFSET_Y=39; //od dołu
   //offset btn1,btn2 big_space, btn3,btn4, big_space, btn5,btn6,btn,7

   localparam BLACK1X = BLACK_OFFSET_X;
   localparam BLACK2X = BLACK1X + BLACK_W + BLACK_SMALL_SPACE;
   localparam BLACK3X = BLACK2X + BLACK_W + BLACK_BIG_SPACE;
   localparam BLACK4X = BLACK3X + BLACK_W + BLACK_SMALL_SPACE;
   localparam BLACK5X = BLACK4X + BLACK_W + BLACK_BIG_SPACE;
   localparam BLACK6X = BLACK5X + BLACK_W + BLACK_SMALL_SPACE;
   localparam BLACK7X = BLACK6X + BLACK_W + BLACK_SMALL_SPACE;

   localparam WHITE1X = WHITE_OFFSET_X;
   localparam WHITE2X = WHITE1X + WHITE_W + WHITE_SPACE;
   localparam WHITE3X = WHITE2X + WHITE_W + WHITE_SPACE;
   localparam WHITE4X = WHITE3X + WHITE_W + WHITE_SPACE;
   localparam WHITE5X = WHITE4X + WHITE_W + WHITE_SPACE;
   localparam WHITE6X = WHITE5X + WHITE_W + WHITE_SPACE;
   localparam WHITE7X = WHITE6X + WHITE_W + WHITE_SPACE;
   localparam WHITE8X = WHITE7X + WHITE_W + WHITE_SPACE;
   localparam WHITE9X = WHITE8X + WHITE_W + WHITE_SPACE;
   localparam WHITE10X = WHITE9X + WHITE_W + WHITE_SPACE;

endpackage
    