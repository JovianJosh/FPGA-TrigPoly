`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 15:49:15
// Design Name: 
// Module Name: graphic_left_display
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module graphic_left_display(
    input basys_clock,
    input btnU,
    input btnD,
    input btnR,
    input btnL,
    input btnC,
    input [7:0] uart_message,
    input [12:0] pixel_index,
    input is_active,
    input uart_done,
    output reg [15:0] oled_colour = 16'b00000_000000_00000,
    output reg exit = 0,
    output reg jump_to_right = 0,
    output reg [2:0] func_select = 3'b000,
    // 000 -> no function selected
    // 001 -> sin
    // 010 -> cos
    // 011 -> atan
    // 100 -> polynom
    output reg [63:0] expression = 0,
    output reg [31:0] rngx = 0, // Q16.16
    output reg [31:0] rngy = 0 // Q16.16
    );
    /* Selection state */
    localparam SIN = 0;
    localparam COS = 1;
    localparam ATAN = 2;
    localparam POLYNOM = 3;
    localparam ZERO = 4;
    localparam ONE = 5;
    localparam TWO = 6;
    localparam THREE = 7;
    localparam FOUR = 8;
    localparam FIVE = 9;
    localparam SIX = 10;
    localparam SEVEN = 11;
    localparam EIGHT = 12;
    localparam BACKSPACE = 13;
    localparam NINE = 14;
    localparam POWER = 15;
    localparam PLUS = 16;
    localparam MINUS = 17;
    localparam VAR_X = 18;
    localparam RNG_X_MINUS = 19;
    localparam RNG_X_PLUS = 20;
    localparam RNG_Y_MINUS = 21;
    localparam RNG_Y_PLUS = 22;
    
    wire [63:0] rngx_ascii;
    q16_16_to_ascii q16_16_to_ascii_instance_rngx(
        .value(rngx),
        .ascii_out(rngx_ascii)
    );
    
    wire [63:0] rngy_ascii;
    q16_16_to_ascii q16_16_to_ascii_instance_rngy(
        .value(rngy * 5),
        .ascii_out(rngy_ascii)
    );
    
    /* Clock */
    wire clk_25mhz, clk_1000hz;
    clock_divider unit_25mhz (basys_clock, 1, clk_25mhz);
    clock_divider unit_1000hz (basys_clock, 49_999, clk_1000hz);
    
    /* Reverse pixel index for left display */
    wire [12:0] reversed_pixel_index;
    assign reversed_pixel_index = 6143 - pixel_index;
    
    /* Indexing */
    wire [6:0] cur_col;
    wire [5:0] cur_row;
    assign cur_col = reversed_pixel_index % 96;
    assign cur_row = reversed_pixel_index / 96;
    
    reg [6:0] col_r;
    reg [5:0] row_r;
    always @(posedge clk_25mhz) begin
        col_r <= cur_col;
        row_r <= cur_row;
    end
    
    wire [3:0] grid_col_idx = col_r / 8;
    wire [2:0] grid_row_idx = row_r / 8;
    wire [2:0] offset_col   = col_r[2:0]; // == col_r % 8
    wire [2:0] offset_row   = row_r[2:0]; // == row_r % 8
    
    /* Display */
    reg [7:0] out[7:0][11:0];
    integer row;
    integer col;
    initial begin
        // Clear all cells
        for (row = 0; row <= 7; row = row + 1) begin
            for (col = 0; col <= 11; col = col + 1) begin
                out[row][col] = 0;
            end
        end
    
        // Header: G R A P H I C
        out[0][2] = 71;  // G
        out[0][3] = 82;  // R
        out[0][4] = 65;  // A
        out[0][5] = 80;  // P
        out[0][6] = 72;  // H
        out[0][7] = 73;  // I
        out[0][8] = 67;  // C
    
        // Row 1: sin -> 012
        out[1][0] = 115; // s
        out[1][1] = 105; // i
        out[1][2] = 110; // n
        out[1][8] = 48;  // 0
        out[1][9] = 49;  // 1
        out[1][10] = 50; // 2
    
        // Row 2: cos -> 345
        out[2][0] = 99;  // c
        out[2][1] = 111; // o
        out[2][2] = 115; // s
        out[2][8] = 51;  // 3
        out[2][9] = 52;  // 4
        out[2][10] = 53; // 5
    
        // Row 3: atan -> 678
        out[3][0] = 97;  // a
        out[3][1] = 116; // t
        out[3][2] = 97;  // a
        out[3][3] = 110; // n
        out[3][8] = 54;  // 6
        out[3][9] = 55;  // 7
        out[3][10] = 56; // 8
    
        // Row 4: polynom -> <9^
        out[4][0] = 112; // p
        out[4][1] = 111; // o
        out[4][2] = 108; // l
        out[4][3] = 121; // y
        out[4][4] = 110; // n
        out[4][5] = 111; // o
        out[4][6] = 109; // m
        out[4][8] = 60;  // <
        out[4][9] = 57;  // 9
        out[4][10] = 94; // ^
    
        // Row 5: + - x
        out[5][8] = 43;  // +
        out[5][9] = 45;  // -
        out[5][10] = 120; // x
        
        // Row 6: rngx-    +
        out[6][1] = 114; // r
        out[6][2] = 110; // n
        out[6][3] = 103; // g
        out[6][4] = 120; // x
        out[6][5] = 45; // -
        out[6][10] = 43; // +
        
        // Row 7: rngy-    +
        out[7][1] = 114; // r
        out[7][2] = 110; // n
        out[7][3] = 103; // g
        out[7][4] = 121; // y
        out[7][5] = 45; // -
        out[7][10] = 43; // +
    end
    
    always @ (rngx, rngy)
    begin
        case (func_select)
            3'b001: begin
                out[6][6] <= rngx_ascii[63:56];
                out[6][7] <= rngx_ascii[55:48];
                out[6][8] <= rngx_ascii[47:40];
                out[6][9] <= rngx_ascii[39:32];
                out[7][6] <= rngy_ascii[39:32];
                out[7][7] <= rngy_ascii[31:24];
                out[7][8] <= rngy_ascii[23:16];
                out[7][9] <= rngy_ascii[15:8];
            end
            3'b010: begin
                out[6][6] <= rngx_ascii[63:56];
                out[6][7] <= rngx_ascii[55:48];
                out[6][8] <= rngx_ascii[47:40];
                out[6][9] <= rngx_ascii[39:32];
                out[7][6] <= rngy_ascii[39:32];
                out[7][7] <= rngy_ascii[31:24];
                out[7][8] <= rngy_ascii[23:16];
                out[7][9] <= rngy_ascii[15:8];
            end
            3'b011: begin
                out[6][6] <= rngx_ascii[39:32];
                out[6][7] <= rngx_ascii[31:24];
                out[6][8] <= rngx_ascii[23:16];
                out[6][9] <= rngx_ascii[15:8];
                out[7][6] <= rngy_ascii[63:56];
                out[7][7] <= rngy_ascii[55:48];
                out[7][8] <= rngy_ascii[47:40];
                out[7][9] <= rngy_ascii[39:32];
            end
            3'b100: begin
                out[6][6] <= rngx_ascii[63:56];
                out[6][7] <= rngx_ascii[55:48];
                out[6][8] <= rngx_ascii[47:40];
                out[6][9] <= rngx_ascii[39:32];
                out[7][6] <= rngy_ascii[63:56];
                out[7][7] <= rngy_ascii[55:48];
                out[7][8] <= rngy_ascii[47:40];
                out[7][9] <= rngy_ascii[39:32];
            end
        endcase
    end
    
    /* Button Debouncer */
    wire debounced_btnU, debounced_btnD, debounced_btnR, debounced_btnL, debounced_btnC;
    button_debouncer btnU_debouncer (clk_1000hz, btnU, debounced_btnU);
    button_debouncer btnD_debouncer (clk_1000hz, btnD, debounced_btnD);
    button_debouncer btnL_debouncer (clk_1000hz, btnL, debounced_btnL);
    button_debouncer btnR_debouncer (clk_1000hz, btnR, debounced_btnR);
    button_debouncer btnC_debouncer (clk_1000hz, btnC, debounced_btnC);
    
    reg [7:0] counter_d = 0;
    reg [7:0] counter_u = 0;
    reg [7:0] counter_l = 0;
    reg [9:0] counter_r = 0;
    reg [9:0] counter_c = 0;
    // This counter is for delay in button click, so that it won't change state too fast
    
    always @ (posedge clk_1000hz)
    begin
        if (is_active) begin
            if (debounced_btnU) begin
                counter_d <= 0;
                counter_l <= 0;
                counter_r <= 0;
                counter_u <= (counter_u == 200) ? 0 : counter_u + 1;
                counter_c <= 0;
            end
            if (debounced_btnD) begin
                counter_d <= (counter_d == 200) ? 0 : counter_d + 1;
                counter_l <= 0;
                counter_r <= 0;
                counter_u <= 0;
                counter_c <= 0;
            end
            if (debounced_btnL) begin
                counter_d <= 0;
                counter_l <= (counter_l == 200) ? 0 : counter_l + 1;
                counter_r <= 0;
                counter_u <= 0;
                counter_c <= 0;
            end
            if (debounced_btnR) begin
                counter_d <= 0;
                counter_l <= 0;
                counter_r <= (counter_r == 1000) ? 0 : counter_r + 1; // for jump to right
                counter_u <= 0;
                counter_c <= 0;
            end
            else begin
                counter_r <= 0;
            end
            if (debounced_btnC) begin
                counter_d <= 0;
                counter_l <= 0;
                counter_r <= 0;
                counter_u <= 0;
                counter_c <= (counter_c == 1000) ? 0 : counter_c + 1; // for exit
            end
            else begin
                counter_c <= 0; // reset so that it will not reset too long if user does not intend to exit
            end
        end
    end 
    
    reg [31:0] jump_counter = 0;
    always @ (posedge basys_clock)
    begin
        if (is_active && uart_done) begin
            if (uart_message == 32) begin // ' '
                exit <= 1;
            end
            if (uart_message == 62) begin // '>'
                jump_to_right <= 1;
            end
        end
        if (jump_counter == 99_999) begin
            if (counter_r == 1000) begin jump_to_right <= 1; end
            else begin jump_to_right <= 0; end
            if (counter_c == 1000) begin exit <= 1; end
            else begin exit <= 0; end
            jump_counter <= 0;
        end
        else begin
            jump_counter <= jump_counter + 1;
        end
    end
    
    reg [3:0] index_to_fill = 0;
    reg [4:0] op_select = SIN;
    reg [31:0] counter = 0;
    always @ (posedge basys_clock)
    begin
        if (is_active && uart_done) begin
            if ((uart_message >= 48 && uart_message <= 57) || 
                uart_message == 120 || uart_message == 43 || 
                uart_message == 45 || uart_message == 94) begin // 0 to 9 
                index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                case (index_to_fill)
                    0: expression[7:0]   <= uart_message[7:0];
                    1: expression[15:8]  <= uart_message[7:0];
                    2: expression[23:16] <= uart_message[7:0];
                    3: expression[31:24] <= uart_message[7:0];
                    4: expression[39:32] <= uart_message[7:0];
                    5: expression[47:40] <= uart_message[7:0];
                    6: expression[55:48] <= uart_message[7:0];
                    7: expression[63:56] <= uart_message[7:0];
                endcase
            end
            if (uart_message == 8) begin
                index_to_fill <= (index_to_fill == 0) ? 0 : index_to_fill - 1;
                case (index_to_fill - 1)
                    0: expression[7:0]   <= 0;
                    1: expression[15:8]  <= 0;
                    2: expression[23:16] <= 0;
                    3: expression[31:24] <= 0;
                    4: expression[39:32] <= 0;
                    5: expression[47:40] <= 0;
                    6: expression[55:48] <= 0;
                    7: expression[63:56] <= 0;
                endcase
            end
            if (uart_message == 115) begin // s
                case (op_select)
                    SIN: op_select <= COS;
                    COS: op_select <= ATAN;
                    ATAN: op_select <= POLYNOM;
                    POLYNOM: op_select <= SIN;
                    default: op_select <= SIN;
                endcase
            end
            if (uart_message == 119) begin // w
                case (op_select)
                    SIN: op_select <= POLYNOM;
                    COS: op_select <= SIN;
                    ATAN: op_select <= COS;
                    POLYNOM: op_select <= ATAN;
                    default: op_select <= POLYNOM;
                endcase
            end
            if (uart_message == 13) begin // enter
                case (op_select)
                    SIN: begin
                        func_select <= 3'b001;
                        rngx <= (5 << 16);
                        rngy <= 2612;
                    end
                    COS: begin
                        func_select <= 3'b010;
                        rngx <= (5 << 16);
                        rngy <= 2612; // 0.04 
                    end
                    ATAN: begin
                        func_select <= 3'b011;
                        rngx <= 8192; // 0.125
                        rngy <= 78643; // 1.2 
                    end
                    POLYNOM: begin
                        func_select <= 3'b100;
                        rngx <= (5 << 16);
                        rngy <= (1 << 16); 
                    end
                endcase
            end
            if (uart_message == 105) begin // i -> add y 
                case (func_select)
                    3'b001: begin
                        rngy <= (rngy > 13105) ? 13105 /* 0.2 */ : rngy + 2621;
                    end
                    3'b010: begin
                        rngy <= (rngy > 13105) ? 13105 /* 0.2 */ : rngy + 2621;
                    end
                    3'b011: begin
                        rngy <= (rngy > 393215) ? 393215 /* 6 */ : rngy + 78643;
                    end
                    3'b100: begin
                        rngy <= (rngy == (200 << 16)) ? (200 << 16) : rngy + (1 << 16);
                    end
                endcase
            end
            if (uart_message == 106) begin // j -> minus x
                case (func_select)
                    3'b001: begin
                        rngx <= (rngx == (5 << 16)) ? (5 << 16) : rngx - (5 << 16);
                    end
                    3'b010: begin
                        rngx <= (rngx == (5 << 16)) ? (5 << 16) : rngx - (5 << 16);
                    end
                    3'b011: begin
                        rngx <= (rngx == 8192) ? 8192 : rngx - 8192;
                    end
                    3'b100: begin
                        rngx <= (rngx == (5 << 16)) ? (5 << 16) : rngx - (5 << 16);
                    end
                endcase
            end
            if (uart_message == 107) begin // k -> minus y
                case (func_select)
                    3'b001: begin
                        rngy <= (rngy == 2621) ? 2621 : rngy - 2621;
                    end
                    3'b010: begin
                        rngy <= (rngy == 2621) ? 2621 : rngy - 2621;
                    end
                    3'b011: begin
                        rngy <= (rngy == 78643) ? 78643 : rngy - 78643; 
                    end
                    3'b100: begin
                        rngy <= (rngy == (1 << 16)) ? (1 << 16) : rngy - (1 << 16);
                    end
                endcase
            end 
            if (uart_message == 108) begin // l -> add x 
                case (func_select)
                    3'b001: begin
                        rngx <= (rngx == (50 << 16)) ? (50 << 16) : rngx + (5 << 16);
                    end
                    3'b010: begin
                        rngx <= (rngx == (50 << 16)) ? (50 << 16) : rngx + (5 << 16);
                    end
                    3'b011: begin
                        rngx <= (rngx > 40960) ? 40960 : rngx + 8192;
                    end
                    3'b100: begin
                        rngx <= (rngx == (1000 << 16)) ? (1000 << 16) : rngx + (5 << 16);
                    end
                endcase
            end
        end
        
        if (counter == 99_999) begin
            case (op_select)
                SIN: begin
                    if (counter_d == 200) begin op_select <= COS; end
                    if (counter_u == 200) begin op_select <= RNG_Y_MINUS; end
                    if (counter_r == 200) begin op_select <= ZERO; end
                    if (counter_l == 200) begin op_select <= TWO; end
                    if (counter_c == 200) begin 
                        func_select <= 3'b001;
                        rngx <= (5 << 16);
                        rngy <= 2612; // 0.04
                    end
                end
                COS: begin
                    if (counter_d == 200) begin op_select <= ATAN; end
                    if (counter_u == 200) begin op_select <= SIN; end
                    if (counter_r == 200) begin op_select <= ZERO; end
                    if (counter_l == 200) begin op_select <= TWO; end 
                    if (counter_c == 200) begin 
                        func_select <= 3'b010;
                        rngx <= (5 << 16);
                        rngy <= 2612; // 0.04 
                    end
                end
                ATAN: begin
                    if (counter_d == 200) begin op_select <= POLYNOM; end
                    if (counter_u == 200) begin op_select <= COS; end
                    if (counter_r == 200) begin op_select <= ZERO; end
                    if (counter_l == 200) begin op_select <= TWO; end
                    if (counter_c == 200) begin 
                        func_select <= 3'b011;
                        rngx <= 8192; // 0.125
                        rngy <= 78643; // 1.2 
                    end
                end
                POLYNOM: begin
                    if (counter_d == 200) begin op_select <= RNG_X_MINUS; end
                    if (counter_u == 200) begin op_select <= ATAN; end
                    if (counter_r == 200) begin op_select <= ZERO; end
                    if (counter_l == 200) begin op_select <= TWO; end
                    if (counter_c == 200) begin 
                        func_select <= 3'b100;
                        rngx <= (5 << 16);
                        rngy <= (1 << 16); 
                    end
                end
                ZERO: begin
                    if (counter_d == 200) begin op_select <= THREE; end
                    if (counter_u == 200) begin op_select <= RNG_Y_PLUS; end
                    if (counter_r == 200) begin op_select <= ONE; end
                    if (counter_l == 200) begin op_select <= SIN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 48;
                            1: expression[15:8]  <= 48;
                            2: expression[23:16] <= 48;
                            3: expression[31:24] <= 48;
                            4: expression[39:32] <= 48;
                            5: expression[47:40] <= 48;
                            6: expression[55:48] <= 48;
                            7: expression[63:56] <= 48;
                        endcase
                    end
                end
                ONE: begin
                    if (counter_d == 200) begin op_select <= FOUR; end
                    if (counter_u == 200) begin op_select <= RNG_Y_PLUS; end
                    if (counter_r == 200) begin op_select <= TWO; end
                    if (counter_l == 200) begin op_select <= ZERO; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 49;
                            1: expression[15:8]  <= 49;
                            2: expression[23:16] <= 49;
                            3: expression[31:24] <= 49;
                            4: expression[39:32] <= 49;
                            5: expression[47:40] <= 49;
                            6: expression[55:48] <= 49;
                            7: expression[63:56] <= 49;
                        endcase
                    end
                end
                TWO: begin
                    if (counter_d == 200) begin op_select <= FIVE; end
                    if (counter_u == 200) begin op_select <= RNG_Y_PLUS; end
                    if (counter_r == 200) begin op_select <= SIN; end
                    if (counter_l == 200) begin op_select <= ONE; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 50;
                            1: expression[15:8]  <= 50;
                            2: expression[23:16] <= 50;
                            3: expression[31:24] <= 50;
                            4: expression[39:32] <= 50;
                            5: expression[47:40] <= 50;
                            6: expression[55:48] <= 50;
                            7: expression[63:56] <= 50;
                        endcase
                    end
                end
                THREE: begin
                    if (counter_d == 200) begin op_select <= SIX; end
                    if (counter_u == 200) begin op_select <= ZERO; end
                    if (counter_r == 200) begin op_select <= FOUR; end
                    if (counter_l == 200) begin op_select <= SIN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 51;
                            1: expression[15:8]  <= 51;
                            2: expression[23:16] <= 51;
                            3: expression[31:24] <= 51;
                            4: expression[39:32] <= 51;
                            5: expression[47:40] <= 51;
                            6: expression[55:48] <= 51;
                            7: expression[63:56] <= 51;
                        endcase
                    end
                end
                FOUR: begin
                    if (counter_d == 200) begin op_select <= SEVEN; end
                    if (counter_u == 200) begin op_select <= ONE; end
                    if (counter_r == 200) begin op_select <= FIVE; end
                    if (counter_l == 200) begin op_select <= THREE; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 52;
                            1: expression[15:8]  <= 52;
                            2: expression[23:16] <= 52;
                            3: expression[31:24] <= 52;
                            4: expression[39:32] <= 52;
                            5: expression[47:40] <= 52;
                            6: expression[55:48] <= 52;
                            7: expression[63:56] <= 52;
                        endcase
                    end
                end
                FIVE: begin
                    if (counter_d == 200) begin op_select <= EIGHT; end
                    if (counter_u == 200) begin op_select <= TWO; end
                    if (counter_r == 200) begin op_select <= SIN; end
                    if (counter_l == 200) begin op_select <= FOUR; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 53;
                            1: expression[15:8]  <= 53;
                            2: expression[23:16] <= 53;
                            3: expression[31:24] <= 53;
                            4: expression[39:32] <= 53;
                            5: expression[47:40] <= 53;
                            6: expression[55:48] <= 53;
                            7: expression[63:56] <= 53;
                        endcase
                    end
                end
                SIX: begin
                    if (counter_d == 200) begin op_select <= BACKSPACE; end
                    if (counter_u == 200) begin op_select <= THREE; end
                    if (counter_r == 200) begin op_select <= SEVEN; end
                    if (counter_l == 200) begin op_select <= SIN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 54;
                            1: expression[15:8]  <= 54;
                            2: expression[23:16] <= 54;
                            3: expression[31:24] <= 54;
                            4: expression[39:32] <= 54;
                            5: expression[47:40] <= 54;
                            6: expression[55:48] <= 54;
                            7: expression[63:56] <= 54;
                        endcase
                    end
                end
                SEVEN: begin
                    if (counter_d == 200) begin op_select <= NINE; end
                    if (counter_u == 200) begin op_select <= FOUR; end
                    if (counter_r == 200) begin op_select <= EIGHT; end
                    if (counter_l == 200) begin op_select <= SIX; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 55;
                            1: expression[15:8]  <= 55;
                            2: expression[23:16] <= 55;
                            3: expression[31:24] <= 55;
                            4: expression[39:32] <= 55;
                            5: expression[47:40] <= 55;
                            6: expression[55:48] <= 55;
                            7: expression[63:56] <= 55;
                        endcase
                    end
                end
                EIGHT: begin
                    if (counter_d == 200) begin op_select <= POWER; end
                    if (counter_u == 200) begin op_select <= FIVE; end
                    if (counter_r == 200) begin op_select <= SIN; end
                    if (counter_l == 200) begin op_select <= SEVEN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 56;
                            1: expression[15:8]  <= 56;
                            2: expression[23:16] <= 56;
                            3: expression[31:24] <= 56;
                            4: expression[39:32] <= 56;
                            5: expression[47:40] <= 56;
                            6: expression[55:48] <= 56;
                            7: expression[63:56] <= 56;
                        endcase
                    end
                end
                BACKSPACE: begin
                    if (counter_d == 200) begin op_select <= PLUS; end
                    if (counter_u == 200) begin op_select <= SIX; end
                    if (counter_r == 200) begin op_select <= NINE; end
                    if (counter_l == 200) begin op_select <= SIN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 0) ? 0 : index_to_fill - 1;
                        case (index_to_fill - 1)
                            0: expression[7:0]   <= 0;
                            1: expression[15:8]  <= 0;
                            2: expression[23:16] <= 0;
                            3: expression[31:24] <= 0;
                            4: expression[39:32] <= 0;
                            5: expression[47:40] <= 0;
                            6: expression[55:48] <= 0;
                            7: expression[63:56] <= 0;
                        endcase
                    end
                end
                NINE: begin
                    if (counter_d == 200) begin op_select <= MINUS; end
                    if (counter_u == 200) begin op_select <= SEVEN; end
                    if (counter_r == 200) begin op_select <= POWER; end
                    if (counter_l == 200) begin op_select <= BACKSPACE; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 57;
                            1: expression[15:8]  <= 57;
                            2: expression[23:16] <= 57;
                            3: expression[31:24] <= 57;
                            4: expression[39:32] <= 57;
                            5: expression[47:40] <= 57;
                            6: expression[55:48] <= 57;
                            7: expression[63:56] <= 57;
                        endcase
                    end
                end
                POWER: begin
                    if (counter_d == 200) begin op_select <= VAR_X; end
                    if (counter_u == 200) begin op_select <= EIGHT; end
                    if (counter_r == 200) begin op_select <= SIN; end
                    if (counter_l == 200) begin op_select <= NINE; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 94;
                            1: expression[15:8]  <= 94;
                            2: expression[23:16] <= 94;
                            3: expression[31:24] <= 94;
                            4: expression[39:32] <= 94;
                            5: expression[47:40] <= 94;
                            6: expression[55:48] <= 94;
                            7: expression[63:56] <= 94;
                        endcase
                    end
                end
                PLUS: begin
                    if (counter_d == 200) begin op_select <= RNG_X_PLUS; end
                    if (counter_u == 200) begin op_select <= BACKSPACE; end
                    if (counter_r == 200) begin op_select <= MINUS; end
                    if (counter_l == 200) begin op_select <= SIN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 43;
                            1: expression[15:8]  <= 43;
                            2: expression[23:16] <= 43;
                            3: expression[31:24] <= 43;
                            4: expression[39:32] <= 43;
                            5: expression[47:40] <= 43;
                            6: expression[55:48] <= 43;
                            7: expression[63:56] <= 43;
                        endcase
                    end
                end
                MINUS: begin
                    if (counter_d == 200) begin op_select <= RNG_X_PLUS; end
                    if (counter_u == 200) begin op_select <= NINE; end
                    if (counter_r == 200) begin op_select <= VAR_X; end
                    if (counter_l == 200) begin op_select <= PLUS; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 45;
                            1: expression[15:8]  <= 45;
                            2: expression[23:16] <= 45;
                            3: expression[31:24] <= 45;
                            4: expression[39:32] <= 45;
                            5: expression[47:40] <= 45;
                            6: expression[55:48] <= 45;
                            7: expression[63:56] <= 45;
                        endcase
                    end
                end
                VAR_X: begin
                    if (counter_d == 200) begin op_select <= RNG_X_PLUS; end
                    if (counter_u == 200) begin op_select <= POWER; end
                    if (counter_r == 200) begin op_select <= SIN; end
                    if (counter_l == 200) begin op_select <= MINUS; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: expression[7:0]   <= 120;
                            1: expression[15:8]  <= 120;
                            2: expression[23:16] <= 120;
                            3: expression[31:24] <= 120;
                            4: expression[39:32] <= 120;
                            5: expression[47:40] <= 120;
                            6: expression[55:48] <= 120;
                            7: expression[63:56] <= 120;
                        endcase
                    end
                end
                RNG_X_MINUS: begin
                    if (counter_d == 200) begin op_select <= RNG_Y_MINUS; end
                    if (counter_u == 200) begin op_select <= POLYNOM; end
                    if (counter_r == 200) begin op_select <= RNG_X_PLUS; end
                    if (counter_l == 200) begin op_select <= RNG_X_PLUS; end
                    if (counter_c == 200) begin
                        case (func_select)
                            3'b001: begin
                                rngx <= (rngx == (5 << 16)) ? (5 << 16) : rngx - (5 << 16);
                            end
                            3'b010: begin
                                rngx <= (rngx == (5 << 16)) ? (5 << 16) : rngx - (5 << 16);
                            end
                            3'b011: begin
                                rngx <= (rngx == 8192) ? 8192 : rngx - 8192;
                            end
                            3'b100: begin
                                rngx <= (rngx == (5 << 16)) ? (5 << 16) : rngx - (5 << 16);
                            end
                        endcase
                        // to be filled
                    end
                end
                RNG_X_PLUS: begin
                    if (counter_d == 200) begin op_select <= RNG_Y_PLUS; end
                    if (counter_u == 200) begin op_select <= VAR_X; end
                    if (counter_r == 200) begin op_select <= RNG_X_MINUS; end
                    if (counter_l == 200) begin op_select <= RNG_X_MINUS; end
                    if (counter_c == 200) begin
                        case (func_select)
                            3'b001: begin
                                rngx <= (rngx == (50 << 16)) ? (50 << 16) : rngx + (5 << 16);
                            end
                            3'b010: begin
                                rngx <= (rngx == (50 << 16)) ? (50 << 16) : rngx + (5 << 16);
                            end
                            3'b011: begin
                                rngx <= (rngx > 40960) ? 40960 : rngx + 8192;
                            end
                            3'b100: begin
                                rngx <= (rngx == (1000 << 16)) ? (1000 << 16) : rngx + (5 << 16);
                            end
                        endcase
                        // to be filled
                    end
                end
                RNG_Y_MINUS: begin
                    if (counter_d == 200) begin op_select <= SIN; end
                    if (counter_u == 200) begin op_select <= RNG_X_MINUS; end
                    if (counter_r == 200) begin op_select <= RNG_Y_PLUS; end
                    if (counter_l == 200) begin op_select <= RNG_Y_PLUS; end
                    if (counter_c == 200) begin
                        case (func_select)
                            3'b001: begin
                                rngy <= (rngy == 2621) ? 2621 : rngy - 2621;
                            end
                            3'b010: begin
                                rngy <= (rngy == 2621) ? 2621 : rngy - 2621;
                            end
                            3'b011: begin
                                rngy <= (rngy == 78643) ? 78643 : rngy - 78643; 
                            end
                            3'b100: begin
                                rngy <= (rngy == (1 << 16)) ? (1 << 16) : rngy - (1 << 16);
                            end
                        endcase
                        // to be filled
                    end
                end
                RNG_Y_PLUS: begin
                    if (counter_d == 200) begin op_select <= TWO; end
                    if (counter_u == 200) begin op_select <= RNG_X_PLUS; end
                    if (counter_r == 200) begin op_select <= RNG_Y_MINUS; end
                    if (counter_l == 200) begin op_select <= RNG_Y_MINUS; end
                    if (counter_c == 200) begin
                        case (func_select)
                            3'b001: begin
                                rngy <= (rngy > 13105) ? 13105 /* 0.2 */ : rngy + 2621;
                            end
                            3'b010: begin
                                rngy <= (rngy > 13105) ? 13105 /* 0.2 */ : rngy + 2621;
                            end
                            3'b011: begin
                                rngy <= (rngy > 393215) ? 393215 /* 6 */ : rngy + 78643;
                            end
                            3'b100: begin
                                rngy <= (rngy == (200 << 16)) ? (200 << 16) : rngy + (1 << 16);
                            end
                        endcase
                        // to be filled
                    end
                end
            endcase
            counter <= 0;
        end 
        else begin
            counter <= counter + 1;
        end
        
    end
    
    wire is_on_bit;
    display_bit_checker bit_checker(
        .ascii(out[grid_row_idx][grid_col_idx]),
        .row(offset_row),
        .col(offset_col),
        .out_bit(is_on_bit)
    );
    
    always @(posedge clk_25mhz) begin
        if (is_on_bit) begin
            oled_colour <= 16'b11111_111111_11111;
            if (op_select == SIN && grid_row_idx == 1 && 
                grid_col_idx >= 0 && grid_col_idx <= 2) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == COS && grid_row_idx == 2 &&
                grid_col_idx >= 0 && grid_col_idx <= 2) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == ATAN && grid_row_idx == 3 &&
                grid_col_idx >= 0 && grid_col_idx <= 3) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == POLYNOM && grid_row_idx == 4 &&
                grid_col_idx >= 0 && grid_col_idx <= 6) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == ZERO && grid_row_idx == 1 &&
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == ONE && grid_row_idx == 1 &&
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == TWO && grid_row_idx == 1 &&
                grid_col_idx == 10) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == THREE && grid_row_idx == 2 &&
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == FOUR && grid_row_idx == 2 && 
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == FIVE && grid_row_idx == 2 &&
                grid_col_idx == 10) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == SIX && grid_row_idx == 3 &&
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == SEVEN && grid_row_idx == 3 &&
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == EIGHT && grid_row_idx == 3 &&
                grid_col_idx == 10) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == BACKSPACE && grid_row_idx == 4 &&
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == NINE && grid_row_idx == 4 &&
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == POWER && grid_row_idx == 4 &&
                grid_col_idx == 10) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == PLUS && grid_row_idx == 5 &&
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == MINUS && grid_row_idx == 5 &&
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == VAR_X && grid_row_idx == 5 && 
                grid_col_idx == 10) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == RNG_X_MINUS && grid_row_idx == 6 &&
                grid_col_idx == 5) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == RNG_X_PLUS && grid_row_idx == 6 &&
                grid_col_idx == 10) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == RNG_Y_MINUS && grid_row_idx == 7 &&
                grid_col_idx == 5) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == RNG_Y_PLUS && grid_row_idx == 7 &&
                grid_col_idx == 10) begin
                oled_colour <= 16'b11111_101001_00000;
            end
        end
        else begin
            if (grid_row_idx >= 0 && grid_row_idx <= 5) begin oled_colour <= 16'h0000; end
            else begin oled_colour <= 16'b01000_010000_01000; end
        end
    end
endmodule
