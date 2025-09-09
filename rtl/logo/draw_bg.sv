/**
 * Copyright (C) 2023  AGH University of Science and Technology
 * MTM UEC2
 * Author: Piotr Kaczmarczyk
 *
 * Description:
 * Draw background.
 */


 `timescale 1 ns / 1 ps

 module draw_bg (
     input  logic clk,
     input  logic rst,
     display_if.IN in_timing,
     display_if.OUT out_timing,
     rgb_if.OUT out_paint
 );
 
 
import display_param::*;
 
 logic [11:0] rgb_nxt, rgb_mosaika;
 
 always_ff @( posedge clk ) begin
     if (rst)
         out_paint.rgb <= 12'h0_0_0;
     else
         out_paint.rgb <= rgb_nxt;
    
 end
 always_comb begin : bg_comb_blk
     if (in_timing.vblnk || in_timing.hblnk) begin             // Blanking region:
         rgb_nxt = 12'h0_0_0;                    // - make it it black.
     end else begin                              // Active region:
         if (in_timing.sy == 0)                     // - top edge:
             rgb_nxt = 12'hf_f_0;                // - - make a yellow line.
         else if (in_timing.sy == VER_PIXELS - 1)   // - bottom edge:
             rgb_nxt = 12'hf_0_0;                // - - make a red line.
         else if (in_timing.sx == 0)                // - left edge:
             rgb_nxt = 12'h0_f_0;                // - - make a green line.
         else if (in_timing.sx == HOR_PIXELS - 1)   // - right edge:
             rgb_nxt = 12'h0_0_f;                // - - make a blue line.

         else                                    // The rest of active display pixels:
            rgb_nxt =rgb_mosaika;                // - fill with gray.
     end
 end
 
hitomezashi u_mosaika(
    .clk,
    .sx(in_timing.sx[9:0]), .sy(in_timing.sy[8:0]),
    .rgb(rgb_mosaika)
);

delay_timing #(.N(2))u_d1
    (
        .clk(clk),
        .in(in_timing),
        .out(out_timing)
    );
 endmodule