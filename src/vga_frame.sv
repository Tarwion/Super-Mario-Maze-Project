/*******************************************************************************
 * CS220: Digital Circuit Lab
 * Computer Science Department
 * University of Crete
 * 
 * Date: 2025/03/10
 * Author: CS220 Student Implementation
 * Filename: vga_frame.sv
 * Description: VGA Frame generator with proper ROM synchronization
 *
 ******************************************************************************/

module vga_frame
  import vga_pkg::*;
(
  input logic           clk,
  input logic           rst,

  input logic [5:0]     i_player_bcol,
  input logic [5:0]     i_player_brow,

  input logic [5:0]     i_exit_bcol,
  input logic [5:0]     i_exit_brow,

  input logic           i_cfg_enable,
  input vga_cfg_t       i_cfg,

  input  logic          i_pix_rgb_ready,
  output logic          o_pix_rgb_valid,
  output logic [11:0]   o_pix_rgb_data
);

// Simple pixel position tracking (only during visible area)
logic [11:0] pixel_col, pixel_row;

// Block coordinates and pixel within block
logic [5:0] block_col, block_row;
logic [3:0] pixel_in_block_col, pixel_in_block_row;
logic [7:0] pixel_in_block_addr;

// ROM signals
logic [11:0] maze_addr;
logic [7:0] player_addr, exit_addr;
logic [15:0] maze_pixel, player_pixel, exit_pixel;

// Block detection
logic is_player_block, is_exit_block;

// Pipeline registers
logic pix_ready_d;
logic is_player_block_d, is_exit_block_d;

// Track pixel position - start at 1 to address ROM one pixel earlier (shift left)
always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        pixel_col <= 1;  // Start at 1 to get data one pixel earlier
        pixel_row <= 0;
    end else if (i_cfg_enable) begin
        if (i_pix_rgb_ready) begin
            if (pixel_col == i_cfg.hcnt - 1) begin
                pixel_col <= 0;
                if (pixel_row == i_cfg.vcnt - 1) begin
                    pixel_row <= 0;
                end else begin
                    pixel_row <= pixel_row + 1;
                end
            end else begin
                pixel_col <= pixel_col + 1;
            end
        end
    end
end

// Calculate block coordinates for ROM addressing
assign block_col = pixel_col[11:4];
assign block_row = pixel_row[11:4];
assign pixel_in_block_col = pixel_col[3:0];
assign pixel_in_block_row = pixel_row[3:0];
assign pixel_in_block_addr = {pixel_in_block_row, pixel_in_block_col};

// Generate ROM addresses
assign maze_addr = {block_row, block_col};
assign player_addr = pixel_in_block_addr;
assign exit_addr = pixel_in_block_addr;

// Determine which block we're in
assign is_player_block = (block_col == i_player_bcol) && (block_row == i_player_brow);
assign is_exit_block = (block_col == i_exit_bcol) && (block_row == i_exit_brow);

// Pipeline stage for ROM latency
always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        pix_ready_d <= 0;
        is_player_block_d <= 0;
        is_exit_block_d <= 0;
    end else begin
        pix_ready_d <= i_pix_rgb_ready && i_cfg_enable;
        is_player_block_d <= is_player_block;
        is_exit_block_d <= is_exit_block;
    end
end

// Output selection with priority: Player > Exit > Maze (no pipeline delay)
always_comb begin
    o_pix_rgb_valid = i_pix_rgb_ready && i_cfg_enable;
    
    if (i_pix_rgb_ready && i_cfg_enable) begin
        if (is_player_block_d) begin
            o_pix_rgb_data = {player_pixel[15:12], player_pixel[11:8], player_pixel[7:4]};
        end else if (is_exit_block_d) begin
            o_pix_rgb_data = {exit_pixel[15:12], exit_pixel[11:8], exit_pixel[7:4]};
        end else begin
            o_pix_rgb_data = {maze_pixel[15:12], maze_pixel[11:8], maze_pixel[7:4]};
        end
    end else begin
        o_pix_rgb_data = 12'h000;
    end
end

// ROM instantiations - enable ROM one cycle before we need the data
rom #(
    .size(4096),
    .width(16),
    .file("/home/ugrads/class19/csd4497/lab3-csd4497/src/roms/maze1.rom"),
    .asize(12)
) maze_rom (
    .clk(clk),
    .en(i_pix_rgb_ready && i_cfg_enable),  // Enable when requesting next pixel
    .addr(maze_addr),
    .dout(maze_pixel)
);

rom #(
    .size(256),
    .width(16),
    .file("/home/ugrads/class19/csd4497/lab3-csd4497/src/roms/player.rom"),
    .asize(8)
) player_rom (
    .clk(clk),
    .en(i_pix_rgb_ready && i_cfg_enable && is_player_block),  // Enable when next pixel is in player block
    .addr(player_addr),
    .dout(player_pixel)
);

rom #(
    .size(256),
    .width(16),
    .file("/home/ugrads/class19/csd4497/lab3-csd4497/src/roms/exit.rom"),
    .asize(8)
) exit_rom (
    .clk(clk),
    .en(i_pix_rgb_ready && i_cfg_enable && is_exit_block),  // Enable when next pixel is in exit block
    .addr(exit_addr),
    .dout(exit_pixel)
);

endmodule