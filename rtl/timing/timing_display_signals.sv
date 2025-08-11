/**
 * Copyright (C) 2023  AGH University of Science and Technology
 * MTM UEC2
 * Author: Piotr Kaczmarczyk
 *
 * Description:
 * Vga timing controller.
 */

 `timescale 1 ns / 1 ps

 module timing_display_signals (
     input  logic clk,
     input  logic rst,
     display_if.OUT out
 );
 
 import display_param::*;
 
 
 /**
  * Local variables and signals
  */
 
  logic [10:0] sy_nxt = '0;
  logic [10:0] sx_nxt = '0;
  logic vsync_nxt = '0;
  logic hsync_nxt = '0;
  logic vblnk_nxt = '0;
  logic hblnk_nxt = '0;
 
 // Add your signals and variables here.
 
 
 /**
  * Internal logic
  */
 always_ff@(posedge clk) begin
     if(rst) begin
         out.sy <= '0;
         out.sx <= '0;
         out.vsync <= '0;
         out.hsync <= '0;
         out.hblnk <= '0;
         out.vblnk <= '0;
   
     end else begin
         out.sy <= sy_nxt;
         out.sx <= sx_nxt;
         out.vsync <= vsync_nxt;
         out.hsync <= hsync_nxt;
         out.hblnk <= hblnk_nxt;
         out.vblnk <= vblnk_nxt; 
     end
   end
 
 //Horizontal counter
  always_comb  begin
     if(out.sx < HCNT_MAX) begin
         sx_nxt = out.sx +1;
         sy_nxt = out.sy;
     end else if(out.sy<VCNT_MAX &&  out.sx== HCNT_MAX)begin
         sx_nxt = 0;
         sy_nxt = out.sy +1;
     end else  begin  
         sx_nxt =0;
         sy_nxt=0;
     end
 end
 
 always_comb begin
     case(out.sx)
         (HBLK_START-1):  hblnk_nxt = 1'b1;
         HBLK_STOP:       hblnk_nxt = 1'b0;
         default:         hblnk_nxt =out.hblnk;
     endcase
 end
 
 always_comb begin
     case(out.sx)
         (HSYNC_START-1): hsync_nxt = 1'b1;
         HSYNC_STOP:      hsync_nxt = 1'b0;
         default:         hsync_nxt = out.hsync;
     endcase
 end
 
 always_comb  begin
     if(out.sx ==  HCNT_MAX)
         case(out.sy)
             (VBLK_START-1): vblnk_nxt = 1'b1;
             VBLK_STOP:      vblnk_nxt = 1'b0;
             default:        vblnk_nxt = out.vblnk;
         endcase
     else
         vblnk_nxt = out.vblnk;
 end
 
 
 always_comb  begin
     if(out.sx ==  HCNT_MAX)
         case(out.sy)
             (VSYNC_START-1): vsync_nxt = 1'b1;
             VSYNC_STOP:      vsync_nxt = 1'b0;
             default:         vsync_nxt = out.vsync;
         endcase
     else
         vsync_nxt = out.vsync;
 end
 
 endmodule
 