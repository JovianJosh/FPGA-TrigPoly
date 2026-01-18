`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2025 20:31:29
// Design Name: 
// Module Name: trigono_left_display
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


module trigono_left_display(
    input basys_clock,
    input btnU,
    input btnD,
    input btnR,
    input btnL,
    input btnC,
    input uart_done,
    input [7:0] uart_message,
    input [12:0] pixel_index,
    input is_active,
    output reg [15:0] oled_colour = 16'b00000_000000_00000,
    output reg exit = 0,
    output reg [2:0] func_select = 3'b001,
    /*
        000: no function selected
        001: sin
        010: cos
        011: atan,
        100: atan2
    */
    output reg [63:0] number = 0, // only contain max 8 ascii characters
    // divided in the form of [63:56], [55:48], ..., [15:8], [7:0]
    output reg [63:0] number2 = 0,
    output reg flag = 1
    );
    
    /* Selection state */
    localparam SIN = 0;
    localparam COS = 1;
    localparam ATAN = 2;
    localparam ATAN2 = 3;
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
    localparam COMMA = 15;
    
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
        for (row = 0; row <= 7; row = row + 1) begin
            for (col = 0; col <= 11; col = col + 1) begin
                out[row][col] = 0;
            end
        end
    
        // Header: T R I G O N O
        out[0][2] = 84;  // T
        out[0][3] = 82;  // R
        out[0][4] = 73;  // I
        out[0][5] = 71;  // G
        out[0][6] = 79;  // O
        out[0][7] = 78;  // N
        out[0][8] = 79;  // O
    
        // Row 2: sin -> 012
        out[2][1] = 115; // s
        out[2][2] = 105; // i
        out[2][3] = 110; // n
        out[2][7] = 48;  // 0
        out[2][8] = 49;  // 1
        out[2][9] = 50;  // 2
    
        // Row 3: cos -> 345
        out[3][1] = 99;  // c
        out[3][2] = 111; // o
        out[3][3] = 115; // s
        out[3][7] = 51;  // 3
        out[3][8] = 52;  // 4
        out[3][9] = 53;  // 5
    
        // Row 4: atan -> 678
        out[4][1] = 97;  // a
        out[4][2] = 116; // t
        out[4][3] = 97;  // a
        out[4][4] = 110; // n
        out[4][7] = 54;  // 6
        out[4][8] = 55;  // 7
        out[4][9] = 56;  // 8
    
        // Row 5: atan2 -> <9
        out[5][1] = 97;  // a
        out[5][2] = 116; // t
        out[5][3] = 97;  // a
        out[5][4] = 110; // n
        out[5][5] = 50;  // 2
        out[5][7] = 60;  // <
        out[5][8] = 57;  // 9
        out[5][9] = 46; // .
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
    reg [7:0] counter_r = 0;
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
                counter_r <= (counter_r == 200) ? 0 : counter_r + 1;
                counter_u <= 0;
                counter_c <= 0;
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
    
    parameter space = 8'b00100000;
    reg [17:0] ctr = 0;
    always @ (posedge basys_clock)
    begin
        if (uart_done && is_active) begin
            if (uart_message == space) exit <= 1;
            else exit <= 0;
            end
        if (ctr == 99_999) begin
            if (counter_c == 1000) exit <= 1;
            else exit <= 0;
            ctr <= 0;
        end
        else ctr <= ctr + 1;
    end
    
    reg [3:0] index_to_fill = 0;
    reg [3:0] index_to_fill2 = 0;
    reg [3:0] op_select = SIN;
    reg [31:0] counter = 0;
    parameter w = 8'b01110111,
              s = 8'b01110011,
              enter = 8'b00001101,
              a = 97;
    always @ (posedge basys_clock)
    begin
        if (func_select != 3'b100) begin
            flag <= 1;
        end
        if (is_active && uart_done) begin
            if (uart_message >= 48 && uart_message <= 57 
                || uart_message == 46) begin // 0 to 9, and comma 
                if (flag) begin
                    index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                    case (index_to_fill)
                        0: number[7:0]   <= uart_message[7:0];
                        1: number[15:8]  <= uart_message[7:0];
                        2: number[23:16] <= uart_message[7:0];
                        3: number[31:24] <= uart_message[7:0];
                        4: number[39:32] <= uart_message[7:0];
                        5: number[47:40] <= uart_message[7:0];
                        6: number[55:48] <= uart_message[7:0];
                        7: number[63:56] <= uart_message[7:0];
                    endcase
                end
                else begin
                    index_to_fill2 <= (index_to_fill2 == 8) ? 8 : index_to_fill2 + 1;
                    case (index_to_fill2)
                        0: number2[7:0]   <= uart_message[7:0];
                        1: number2[15:8]  <= uart_message[7:0];
                        2: number2[23:16] <= uart_message[7:0];
                        3: number2[31:24] <= uart_message[7:0];
                        4: number2[39:32] <= uart_message[7:0];
                        5: number2[47:40] <= uart_message[7:0];
                        6: number2[55:48] <= uart_message[7:0];
                        7: number2[63:56] <= uart_message[7:0];
                    endcase
                end
            end
            if (uart_message == w) begin
                if (op_select == SIN) op_select <= ATAN2;
                else op_select <= op_select - 1;
            end
            
            if (uart_message == s) begin
                if (op_select == ATAN2) op_select <= SIN;
                else op_select <= op_select + 1;
            end
            
            if (uart_message == enter) begin
                func_select <= op_select + 1;
            end
            
            if (uart_message == a && func_select == 3'b100) begin
                flag <= !flag;
            end
            
            if (uart_message == 8) begin
                if (flag) begin
                    index_to_fill <= (index_to_fill == 0) ? 0 : index_to_fill - 1;
                    case (index_to_fill - 1)
                        0: number[7:0]   <= 0;
                        1: number[15:8]  <= 0;
                        2: number[23:16] <= 0;
                        3: number[31:24] <= 0;
                        4: number[39:32] <= 0;
                        5: number[47:40] <= 0;
                        6: number[55:48] <= 0;
                        7: number[63:56] <= 0;
                    endcase
                end
                else begin
                    index_to_fill2 <= (index_to_fill2 == 0) ? 0 : index_to_fill2 - 1;
                    case (index_to_fill2 - 1)
                        0: number2[7:0]   <= 0;
                        1: number2[15:8]  <= 0;
                        2: number2[23:16] <= 0;
                        3: number2[31:24] <= 0;
                        4: number2[39:32] <= 0;
                        5: number2[47:40] <= 0;
                        6: number2[55:48] <= 0;
                        7: number2[63:56] <= 0;
                    endcase
                end
            end
        end
        
        if (counter == 99_999) begin
            case (op_select)
                SIN: begin
                    if (counter_d == 200) begin op_select <= COS; end
                    if (counter_u == 200) begin op_select <= ATAN2; end
                    if (counter_r == 200) begin op_select <= ZERO; end
                    if (counter_l == 200) begin op_select <= TWO; end
                    if (counter_c == 200) begin func_select <= 3'b001; end
                end
                COS: begin
                    if (counter_d == 200) begin op_select <= ATAN; end
                    if (counter_u == 200) begin op_select <= SIN; end
                    if (counter_r == 200) begin op_select <= ZERO; end
                    if (counter_l == 200) begin op_select <= TWO; end 
                    if (counter_c == 200) begin func_select <= 3'b010; end
                end
                ATAN: begin
                    if (counter_d == 200) begin op_select <= ATAN2; end
                    if (counter_u == 200) begin op_select <= COS; end
                    if (counter_r == 200) begin op_select <= ZERO; end
                    if (counter_l == 200) begin op_select <= TWO; end
                    if (counter_c == 200) begin func_select <= 3'b011; end
                end
                ATAN2: begin
                    if (counter_d == 200) begin op_select <= SIN; end
                    if (counter_u == 200) begin op_select <= ATAN; end
                    if (counter_r == 200) begin op_select <= ZERO; end
                    if (counter_l == 200) begin op_select <= TWO; end
                    if (counter_c == 200) begin func_select <= 3'b100; end
                end
                ZERO: begin
                    if (counter_d == 200) begin op_select <= THREE; end
                    if (counter_u == 200) begin op_select <= BACKSPACE; end
                    if (counter_r == 200) begin op_select <= ONE; end
                    if (counter_l == 200) begin op_select <= SIN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: number[7:0]   <= 48;
                            1: number[15:8]  <= 48;
                            2: number[23:16] <= 48;
                            3: number[31:24] <= 48;
                            4: number[39:32] <= 48;
                            5: number[47:40] <= 48;
                            6: number[55:48] <= 48;
                            7: number[63:56] <= 48;
                        endcase
                    end
                end
                ONE: begin
                    if (counter_d == 200) begin op_select <= FOUR; end
                    if (counter_u == 200) begin op_select <= NINE; end
                    if (counter_r == 200) begin op_select <= TWO; end
                    if (counter_l == 200) begin op_select <= ZERO; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: number[7:0]   <= 49;
                            1: number[15:8]  <= 49;
                            2: number[23:16] <= 49;
                            3: number[31:24] <= 49;
                            4: number[39:32] <= 49;
                            5: number[47:40] <= 49;
                            6: number[55:48] <= 49;
                            7: number[63:56] <= 49;
                        endcase
                    end
                end
                TWO: begin
                    if (counter_d == 200) begin op_select <= FIVE; end
                    if (counter_u == 200) begin op_select <= COMMA; end
                    if (counter_r == 200) begin op_select <= SIN; end
                    if (counter_l == 200) begin op_select <= ONE; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: number[7:0]   <= 50;
                            1: number[15:8]  <= 50;
                            2: number[23:16] <= 50;
                            3: number[31:24] <= 50;
                            4: number[39:32] <= 50;
                            5: number[47:40] <= 50;
                            6: number[55:48] <= 50;
                            7: number[63:56] <= 50;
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
                            0: number[7:0]   <= 51;
                            1: number[15:8]  <= 51;
                            2: number[23:16] <= 51;
                            3: number[31:24] <= 51;
                            4: number[39:32] <= 51;
                            5: number[47:40] <= 51;
                            6: number[55:48] <= 51;
                            7: number[63:56] <= 51;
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
                            0: number[7:0]   <= 52;
                            1: number[15:8]  <= 52;
                            2: number[23:16] <= 52;
                            3: number[31:24] <= 52;
                            4: number[39:32] <= 52;
                            5: number[47:40] <= 52;
                            6: number[55:48] <= 52;
                            7: number[63:56] <= 52;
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
                            0: number[7:0]   <= 53;
                            1: number[15:8]  <= 53;
                            2: number[23:16] <= 53;
                            3: number[31:24] <= 53;
                            4: number[39:32] <= 53;
                            5: number[47:40] <= 53;
                            6: number[55:48] <= 53;
                            7: number[63:56] <= 53;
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
                            0: number[7:0]   <= 54;
                            1: number[15:8]  <= 54;
                            2: number[23:16] <= 54;
                            3: number[31:24] <= 54;
                            4: number[39:32] <= 54;
                            5: number[47:40] <= 54;
                            6: number[55:48] <= 54;
                            7: number[63:56] <= 54;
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
                            0: number[7:0]   <= 55;
                            1: number[15:8]  <= 55;
                            2: number[23:16] <= 55;
                            3: number[31:24] <= 55;
                            4: number[39:32] <= 55;
                            5: number[47:40] <= 55;
                            6: number[55:48] <= 55;
                            7: number[63:56] <= 55;
                        endcase
                    end
                end
                EIGHT: begin
                    if (counter_d == 200) begin op_select <= COMMA; end
                    if (counter_u == 200) begin op_select <= FIVE; end
                    if (counter_r == 200) begin op_select <= SIN; end
                    if (counter_l == 200) begin op_select <= SEVEN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: number[7:0]   <= 56;
                            1: number[15:8]  <= 56;
                            2: number[23:16] <= 56;
                            3: number[31:24] <= 56;
                            4: number[39:32] <= 56;
                            5: number[47:40] <= 56;
                            6: number[55:48] <= 56;
                            7: number[63:56] <= 56;
                        endcase
                    end
                end
                BACKSPACE: begin
                    if (counter_d == 200) begin op_select <= ZERO; end
                    if (counter_u == 200) begin op_select <= SIX; end
                    if (counter_r == 200) begin op_select <= NINE; end
                    if (counter_l == 200) begin op_select <= SIN; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 0) ? 0 : index_to_fill - 1;
                        case (index_to_fill - 1)
                            0: number[7:0]   <= 0;
                            1: number[15:8]  <= 0;
                            2: number[23:16] <= 0;
                            3: number[31:24] <= 0;
                            4: number[39:32] <= 0;
                            5: number[47:40] <= 0;
                            6: number[55:48] <= 0;
                            7: number[63:56] <= 0;
                        endcase
                    end
                end
                NINE: begin
                    if (counter_d == 200) begin op_select <= ONE; end
                    if (counter_u == 200) begin op_select <= SEVEN; end
                    if (counter_r == 200) begin op_select <= COMMA; end
                    if (counter_l == 200) begin op_select <= BACKSPACE; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: number[7:0]   <= 57;
                            1: number[15:8]  <= 57;
                            2: number[23:16] <= 57;
                            3: number[31:24] <= 57;
                            4: number[39:32] <= 57;
                            5: number[47:40] <= 57;
                            6: number[55:48] <= 57;
                            7: number[63:56] <= 57;
                        endcase
                    end
                end
                COMMA: begin
                    if (counter_d == 200) begin op_select <= TWO; end
                    if (counter_u == 200) begin op_select <= EIGHT; end
                    if (counter_r == 200) begin op_select <= SIN; end
                    if (counter_l == 200) begin op_select <= NINE; end
                    if (counter_c == 200) begin
                        index_to_fill <= (index_to_fill == 8) ? 8 : index_to_fill + 1;
                        case (index_to_fill)
                            0: number[7:0]   <= 46;
                            1: number[15:8]  <= 46;
                            2: number[23:16] <= 46;
                            3: number[31:24] <= 46;
                            4: number[39:32] <= 46;
                            5: number[47:40] <= 46;
                            6: number[55:48] <= 46;
                            7: number[63:56] <= 46;
                        endcase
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
            if (op_select == SIN && grid_row_idx == 2 && 
                grid_col_idx >= 1 && grid_col_idx <= 3) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == COS && grid_row_idx == 3 &&
                grid_col_idx >= 1 && grid_col_idx <= 3) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == ATAN && grid_row_idx == 4 &&
                grid_col_idx >= 1 && grid_col_idx <= 4) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == ATAN2 && grid_row_idx == 5 &&
                grid_col_idx >= 1 && grid_col_idx <= 5) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == ZERO && grid_row_idx == 2 &&
                grid_col_idx == 7) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == ONE && grid_row_idx == 2 &&
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == TWO && grid_row_idx == 2 &&
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == THREE && grid_row_idx == 3 &&
                grid_col_idx == 7) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == FOUR && grid_row_idx == 3 && 
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == FIVE && grid_row_idx == 3 &&
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == SIX && grid_row_idx == 4 &&
                grid_col_idx == 7) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == SEVEN && grid_row_idx == 4 &&
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == EIGHT && grid_row_idx == 4 &&
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == BACKSPACE && grid_row_idx == 5 &&
                grid_col_idx == 7) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == NINE && grid_row_idx == 5 &&
                grid_col_idx == 8) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            if (op_select == COMMA && grid_row_idx == 5 &&
                grid_col_idx == 9) begin
                oled_colour <= 16'b11111_101001_00000;
            end
        end
        else
            oled_colour <= 16'h0000;
    end
endmodule
