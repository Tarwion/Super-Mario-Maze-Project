/*******************************************************************************
 * CS220: Digital Circuit Lab
 * Computer Science Department
 * University of Crete
 * 
 * Date: 2025/XX/XX
 * Author: Your name here
 * Filename: vga_sync.sv
 * Description: Implements VGA HSYNC and VSYNC timings and output RGB
 *
 ******************************************************************************/

module vga_sync
import vga_pkg::*;
(
  input logic           clk,
  input logic           rst,

  input logic           i_cfg_enable,


  input vga_cfg_t       i_cfg,

  output logic          o_pix_rgb_ready,
  input  logic          i_pix_rgb_valid,
  input  logic [11:0]   i_pix_rgb_data,
  
  output logic          o_hsync,
  output logic          o_vsync,
  output logic [11:0]   o_rgb
);

logic [11:0] hcnt;
logic [11:0] vcnt;


always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        hcnt <= 0;
        vcnt <= 0;
    end else if (i_cfg_enable) begin
        if (hcnt == (i_cfg.hcnt + i_cfg.hfp + i_cfg.hsp + i_cfg.hbp - 1)) begin
            hcnt <= 0;
            if (vcnt == (i_cfg.vcnt + i_cfg.vfp + i_cfg.vsp + i_cfg.vbp - 1))
                vcnt <= 0;
            else
                vcnt <= vcnt + 1;
        end else begin
            hcnt <= hcnt + 1;
        end
    end
end

assign o_hsync = ~((hcnt >= i_cfg.hcnt  + i_cfg.hfp) && (hcnt < i_cfg.hcnt  + i_cfg.hfp + i_cfg.hsp));
assign o_vsync = ~((vcnt >= i_cfg.vcnt + i_cfg.vfp) && (vcnt < i_cfg.vcnt + i_cfg.vfp + i_cfg.vsp));

assign o_pix_rgb_ready = (hcnt < i_cfg.hcnt) && (vcnt < i_cfg.vcnt);

always_comb begin
    if (o_pix_rgb_ready && i_pix_rgb_valid)
        o_rgb = i_pix_rgb_data;
    else
        o_rgb = 12'd0;
end


endmodule
