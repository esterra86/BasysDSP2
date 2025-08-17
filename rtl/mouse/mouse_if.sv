interface mouse_if;
    logic [11:0] xpos;
    logic [11:0] ypos;
    logic [3:0] zpos;
    logic left;
    logic right;
  
    modport IN (input xpos, ypos, zpos, left, right);
    modport OUT (output xpos, ypos, zpos, left, right);
  
endinterface