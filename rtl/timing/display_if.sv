interface display_if;
    logic [10:0] sy;
    logic        vsync;
    logic        vblnk;
    logic [10:0] sx;
    logic        hsync;
    logic        hblnk;
  
    modport IN (input sy,  vsync, vblnk,  sx, hsync, hblnk);
    modport OUT (output sy,  vsync, vblnk,  sx, hsync, hblnk);
  
  endinterface