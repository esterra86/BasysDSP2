interface rgb_if;
    logic [11:0] rgb;
  
    modport IN (input rgb);
    modport OUT (output rgb);
  
endinterface