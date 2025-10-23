/*******************************************************************************
 * CS220: Digital Circuit Lab
 * Computer Science Department
 * University of Crete
 * 
 * Date: 2025/XX/XX
 * Author: Your name here
 * Filename: maze_controller.sv
 * Description: Maze game controller with FSM for player movement and collision detection
 *
 ******************************************************************************/

module maze_controller(
  input  logic clk,
  input  logic rst,

  input  logic i_mode,
  input  logic i_control,
  input  logic i_up,
  input  logic i_down,
  input  logic i_left,
  input  logic i_right,

  output logic [5:0] o_player_bcol,
  output logic [5:0] o_player_brow,

  input  logic [5:0] i_exit_bcol,
  input  logic [5:0] i_exit_brow,

  output logic [7:0] o_seg,
  output logic [3:0] o_seg_en
);

typedef enum logic [3:0] {
  IDLE     = 0,
  PLAY     = 1,
  UP       = 2,
  DOWN     = 3,
  LEFT     = 4,
  RIGHT    = 5,
  READROM  = 6,
  CHECK    = 7,
  UPDATE   = 8,
  END      = 9
} state_t;

state_t current_state, next_state;

logic [5:0] player_bcol, player_brow;
logic [5:0] new_bcol, new_brow;

logic [2:0] control_count;
logic [2:0] control_exit_count;

logic [33:0] timer_count;
logic [33:0] timeout_limit;
logic timeout;

logic [15:0] maze_pixel;
logic [11:0] maze_addr;
logic maze_en;
logic move_valid;

logic control_d, up_d, down_d, left_d, right_d;
logic control_edge, up_edge, down_edge, left_edge, right_edge;

always_comb begin
  if (i_mode == 0) 
    timeout_limit = 34'd2250000000; // 90 seconds @ 25MHz
  else 
    timeout_limit = 34'd9750000000; // 150 seconds @ 65MHz
end

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    control_d <= 0;
    up_d <= 0;
    down_d <= 0;
    left_d <= 0;
    right_d <= 0;
  end else begin
    control_d <= i_control;
    up_d <= i_up;
    down_d <= i_down;
    left_d <= i_left;
    right_d <= i_right;
  end
end

assign control_edge = i_control && !control_d;
assign up_edge = i_up && !up_d;
assign down_edge = i_down && !down_d;
assign left_edge = i_left && !left_d;
assign right_edge = i_right && !right_d;

logic any_move_edge;
assign any_move_edge = up_edge || down_edge || left_edge || right_edge;

assign timeout = (timer_count >= timeout_limit);

logic reach_exit;
assign reach_exit = (player_bcol == i_exit_bcol) && (player_brow == i_exit_brow);

rom #(
  .size(4096),
  .width(16),
  .file("/home/ugrads/class19/csd4497/lab3-csd4497/src/roms/maze1.rom"),
  .asize(12)
) maze_rom (
  .clk(clk),
  .en(maze_en),
  .addr(maze_addr),
  .dout(maze_pixel)
);

assign maze_addr = {new_brow, new_bcol};

assign maze_en = (current_state == READROM);

assign move_valid = (maze_pixel != 16'h0000);

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    current_state <= IDLE;
  end else begin
    current_state <= next_state;
  end
end

always_comb begin
  next_state = current_state;
  
  case (current_state)
    IDLE: begin
      if (control_count == 3)
        next_state = PLAY;
    end
    
    PLAY: begin
      if (reach_exit)
        next_state = END;
      else if (timeout)
        next_state = END;
      else if (control_exit_count == 6)
        next_state = IDLE;
      else if (up_edge)
        next_state = UP;
      else if (down_edge)
        next_state = DOWN;
      else if (left_edge)
        next_state = LEFT;
      else if (right_edge)
        next_state = RIGHT;
    end
    
    UP: begin
      next_state = READROM;
    end
    
    DOWN: begin
      next_state = READROM;
    end
    
    LEFT: begin
      next_state = READROM;
    end
    
    RIGHT: begin
      next_state = READROM;
    end
    
    READROM: begin
      next_state = CHECK;
    end
    
    CHECK: begin
      if (move_valid)
        next_state = UPDATE;
      else
        next_state = PLAY;
    end
    
    UPDATE: begin
      next_state = PLAY;
    end
    
    END: begin
      if (control_edge)
        next_state = IDLE;
    end
    
    default: next_state = IDLE;
  endcase
end

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    control_count <= 0;
  end else if (current_state == IDLE) begin
    if (control_edge) begin
      if (control_count < 3)
        control_count <= control_count + 1;
    end else if (any_move_edge) begin
      control_count <= 0;
    end
  end else begin
    control_count <= 0;
  end
end

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    control_exit_count <= 0;
  end else if (current_state == PLAY || current_state == UP || current_state == DOWN || 
               current_state == LEFT || current_state == RIGHT || current_state == READROM || 
               current_state == CHECK || current_state == UPDATE) begin
    if (control_edge) begin
      if (control_exit_count < 6)
        control_exit_count <= control_exit_count + 1;
    end else if (any_move_edge) begin
      control_exit_count <= 0;
    end
  end else begin
    control_exit_count <= 0;
  end
end

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    timer_count <= 0;
  end else begin
    case (current_state)
      PLAY, UP, DOWN, LEFT, RIGHT, READROM, CHECK, UPDATE: begin
        if (timer_count < timeout_limit)
          timer_count <= timer_count + 1;
      end
      default: begin
        timer_count <= 0;
      end
    endcase
  end
end

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    player_bcol <= 1;
    player_brow <= 0;
  end else begin
    case (current_state)
      IDLE: begin
        player_bcol <= 1;
        player_brow <= 0;
      end
      UPDATE: begin
        player_bcol <= new_bcol;
        player_brow <= new_brow;
      end
      default: begin
        // Keep current position
      end
    endcase
  end
end

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    new_bcol <= 1;
    new_brow <= 0;
  end else begin
    case (current_state)
      IDLE: begin
        new_bcol <= 1;
        new_brow <= 0;
      end
      UP: begin
        new_bcol <= player_bcol;
        new_brow <= (player_brow > 0) ? player_brow - 1 : player_brow;
      end
      DOWN: begin
        new_bcol <= player_bcol;
        new_brow <= (player_brow < 63) ? player_brow + 1 : player_brow;
      end
      LEFT: begin
        new_bcol <= (player_bcol > 0) ? player_bcol - 1 : player_bcol;
        new_brow <= player_brow;
      end
      RIGHT: begin
        new_bcol <= (player_bcol < 63) ? player_bcol + 1 : player_bcol;
        new_brow <= player_brow;
      end
      default: begin
        // Keep current new position
      end
    endcase
  end
end

assign o_player_bcol = player_bcol;
assign o_player_brow = player_brow;


logic [15:0] seconds_count;
logic [25:0] second_counter;  
logic [25:0] second_limit;

always_comb begin
  if (i_mode == 0)
    second_limit = 25000000;  // 25MHz
  else
    second_limit = 65000000;  // 65MHz
end

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    second_counter <= 0;
    seconds_count <= 0;
  end else begin
    case (current_state)
      PLAY, UP, DOWN, LEFT, RIGHT, READROM, CHECK, UPDATE: begin
        if (second_counter >= second_limit - 1) begin
          second_counter <= 0;
          if (seconds_count < 9999)  // Max display is 9999
            seconds_count <= seconds_count + 1;
        end else begin
          second_counter <= second_counter + 1;
        end
      end
      END: begin
        // Keep the time frozen
      end
      default: begin
        second_counter <= 0;
        seconds_count <= 0;
      end
    endcase
  end
end

logic [3:0] digit0, digit1, digit2, digit3;

always_comb begin
  digit0 = 4'(seconds_count % 16'd10);
  digit1 = 4'((seconds_count / 16'd10) % 16'd10);
  digit2 = 4'((seconds_count / 16'd100) % 16'd10);
  digit3 = 4'((seconds_count / 16'd1000) % 16'd10);
end


function logic [7:0] seven_seg_decode(input logic [3:0] digit);
  case (digit)
    4'd0: seven_seg_decode = 8'b11000000;  // 0
    4'd1: seven_seg_decode = 8'b11111001;  // 1
    4'd2: seven_seg_decode = 8'b10100100;  // 2
    4'd3: seven_seg_decode = 8'b10110000;  // 3
    4'd4: seven_seg_decode = 8'b10011001;  // 4
    4'd5: seven_seg_decode = 8'b10010010;  // 5
    4'd6: seven_seg_decode = 8'b10000010;  // 6
    4'd7: seven_seg_decode = 8'b11111000;  // 7
    4'd8: seven_seg_decode = 8'b10000000;  // 8
    4'd9: seven_seg_decode = 8'b10010000;  // 9
    default: seven_seg_decode = 8'b11111111;  // All off
  endcase
endfunction

logic [18:0] refresh_counter;
logic [1:0] active_digit;

always_ff @(posedge clk or posedge rst) begin
  if (rst) begin
    refresh_counter <= 0;
  end else begin
    refresh_counter <= refresh_counter + 1;
  end
end


assign active_digit = refresh_counter[18:17];

always_comb begin
  case (active_digit)
    2'b00: begin
      o_seg = seven_seg_decode(digit0);
      o_seg_en = 4'b1110;  
    end
    2'b01: begin
      o_seg = seven_seg_decode(digit1);
      o_seg_en = 4'b1101;  
    end
    2'b10: begin
      o_seg = seven_seg_decode(digit2);
      o_seg_en = 4'b1011;  
    end
    2'b11: begin
      o_seg = seven_seg_decode(digit3);
      o_seg_en = 4'b0111;  
    end
    default: begin
      o_seg = 8'hFF;
      o_seg_en = 4'h0;
    end
  endcase
end

endmodule