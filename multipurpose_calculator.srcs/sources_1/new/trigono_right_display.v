`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2025 21:28:52
// Design Name: 
// Module Name: trigono_right_display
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


module trigono_right_display(
    input basys_clock,
    input [12:0] pixel_index,
    input [2:0] func_select, // from trigono_left_display
    /*
        000: no function selected
        001: sin
        010: cos
        011: atan,
        100: atan2
    */
    input flag, // 1 -> x, 0 -> y
    input [63:0] number,
    input [63:0] number2,
    output reg [15:0] oled_colour = 16'b00000_000000_00000
    );
    
    /* Clocking */
    wire clk_25mhz;
    clock_divider unit_25mhz (basys_clock, 1, clk_25mhz);
    
    /* Indexing */
    wire [6:0] cur_col;
    wire [5:0] cur_row;
    assign cur_col = pixel_index % 96;
    assign cur_row = pixel_index / 96;
    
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
    
    /* Conversion */
    // 1. Convert ascii string in the input to:
    // a. q16_0
    wire [15:0] number_in_q16_0;
    ascii_to_q16_0 ascii_to_q16_0_instance(
        .number(number),
        .result(number_in_q16_0)
    );
    // b. q16_16
    wire [31:0] number_in_q16_16;
    ascii_to_q16_16 ascii_to_q16_16_instance(
        .number(number),
        .result(number_in_q16_16)
    );
    
//    wire [31:0] number_in_q16_16_2;
//    ascii_to_q16_16 ascii_to_q16_16_2_instance(
//        .number(number2),
//        .result(number_in_q16_16_2)
//    );
    
    // 2. Fit in the number q16_0 to:
    // a. sin_taylor
    wire [31:0] sin_result;
    wire sin_rst = 0;
    wire sin_sign, sin_flag;
    sin_taylor sin_instance(
        .clk(clk_25mhz),
        .rst(sin_rst),
        .start(1),
        .degrees(number_in_q16_0),
        .abs_sin(sin_result),
        .negative(sin_sign),
        .done(sin_flag)
    );
    // b. cos_taylor
    wire [31:0] cos_result;
    wire cos_rst = 0;
    wire cos_sign, cos_flag;
    cos_taylor cos_instance(
        .clk(clk_25mhz),
        .rst(cos_rst),
        .start(1),
        .degrees(number_in_q16_0),
        .abs_cos(cos_result),
        .negative(cos_sign),
        .done(cos_flag)
    );
    // c. arctan_taylor
    wire [31:0] arctan_result;
    wire arctan_rst = 0;
    wire arctan_sign, arctan_flag;
    arctan_taylor arctan_instance(
        .clk(clk_25mhz),
        .rst(arctan_rst),
        .start(1),
        .x(number_in_q16_16),
        .abs_angle(arctan_result),
        .negative(arctan_sign),
        .done(arctan_flag)
    );
    
//    wire [31:0] atan2_result;
//    wire atan2_rst = 0;
//    wire atan2_sign, atan2_flag;
//    atan2_taylor atan2_instance(
//        .clk(clk_25mhz),
//        .rst(atan2_rst),
//        .start(1),
//        .x(number_in_q16_16),
//        .y(number_in_q16_16_2),
//        .abs_angle(atan2_result),
//        .negative(atan2_sign),
//        .done(atan2_flag)
//    );
    
//    wire [63:0] atan2_ascii_result;
//    q16_16_to_ascii q16_16_to_ascii_instance_atan2(
//        .value(atan2_result),
//        .ascii_out(atan2_ascii_result)
//    );
    
    // 3. Convert the result to ascii:
    // a. sin
    wire [63:0] sin_ascii_result;
    q16_16_to_ascii q16_16_to_ascii_instance_sin(
        .value(sin_result),
        .ascii_out(sin_ascii_result)
    );
    // b. cos
    wire [63:0] cos_ascii_result;
    q16_16_to_ascii q16_16_to_ascii_instance_cos(
        .value(cos_result),
        .ascii_out(cos_ascii_result)
    );
    // c. arctan
    wire [63:0] arctan_ascii_result;
    q16_16_to_ascii q16_16_to_ascii_instance_arctan(
        .value(arctan_result),
        .ascii_out(arctan_ascii_result)
    );
    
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
    
        // f =
        out[2][1] = 102; // f
        out[2][2] = 61;  // =
    
        // x =
        out[3][1] = 120; // x
        out[3][2] = 61;  // =
    
        // E X E =
        out[5][1] = 69;  // E
        out[5][2] = 88;  // X
        out[5][3] = 69;  // E
        out[5][4] = 61;  // =
    end
    
    always @ (func_select, number)
    begin
        case (func_select)
            3'b001: begin
                out[2][3] <= 115; // s
                out[2][4] <= 105; // i
                out[2][5] <= 110; // n
                out[2][6] <= 0; 
                out[2][7] <= 0;
                out[4][1] <= 0;
                out[4][2] <= 0;
            end
            3'b010: begin
                out[2][3] <= 99; // c
                out[2][4] <= 111; // o
                out[2][5] <= 115; // s
                out[2][6] <= 0;
                out[2][7] <= 0;
                out[4][1] <= 0;
                out[4][2] <= 0;
            end
            3'b011: begin
                out[2][3] <= 97; // a
                out[2][4] <= 116; // t
                out[2][5] <= 97; // a
                out[2][6] <= 110; // n
                out[2][7] <= 0;
                out[4][1] <= 0;
                out[4][2] <= 0;
            end
            3'b100: begin
                out[2][3] <= 97; // a
                out[2][4] <= 116; // t
                out[2][5] <= 97; // a
                out[2][6] <= 110; // n
                out[2][7] <= 50; // 2
                out[4][1] <= 121; // y
                out[4][2] <= 61;  // =
            end
        endcase
        out[3][3] <= number[7:0];
        out[3][4] <= number[15:8];
        out[3][5] <= number[23:16];
        out[3][6] <= number[31:24];
        out[3][7] <= number[39:32];
        out[3][8] <= number[47:40];
        out[3][9] <= number[55:48];
        out[3][10] <= number[63:56];
        
        if (func_select == 3'b100) begin
            out[4][3] <= number2[7:0];
            out[4][4] <= number2[15:8];
            out[4][5] <= number2[23:16];
            out[4][6] <= number2[31:24];
            out[4][7] <= number2[39:32];
            out[4][8] <= number2[47:40];
            out[4][9] <= number2[55:48];
            out[4][10] <= number2[63:56];
        end
        else begin
            out[4][3] <= 0;
            out[4][4] <= 0;
            out[4][5] <= 0;
            out[4][6] <= 0;
            out[4][7] <= 0;
            out[4][8] <= 0;
            out[4][9] <= 0;
            out[4][10] <= 0;
        end

    end
    
    always @ (posedge basys_clock)
    begin
        case (func_select)
            3'b001: begin
                if (sin_flag) begin
                    if (sin_sign) begin out[6][2] <= 45; end
                    else begin out[6][2] <= 43; end 
                    out[6][3] <= sin_ascii_result[63:56];
                    out[6][4] <= sin_ascii_result[55:48];
                    out[6][5] <= sin_ascii_result[47:40];
                    out[6][6] <= sin_ascii_result[39:32];
                    out[6][7] <= sin_ascii_result[31:24];
                    out[6][8] <= sin_ascii_result[23:16];
                    out[6][9] <= sin_ascii_result[15:8];
                    out[6][10] <= sin_ascii_result[7:0];
                end
            end
            3'b010: begin
                if (cos_flag) begin
                    if (cos_sign) begin out[6][2] <= 45; end
                    else begin out[6][2] <= 43; end
                    out[6][3] <= cos_ascii_result[63:56];
                    out[6][4] <= cos_ascii_result[55:48];
                    out[6][5] <= cos_ascii_result[47:40];
                    out[6][6] <= cos_ascii_result[39:32];
                    out[6][7] <= cos_ascii_result[31:24];
                    out[6][8] <= cos_ascii_result[23:16];
                    out[6][9] <= cos_ascii_result[15:8];
                    out[6][10] <= cos_ascii_result[7:0];
                end
            end
            3'b011: begin
                if (arctan_flag) begin
                    if (arctan_sign) begin out[6][2] <= 45; end
                    else begin out[6][2] <= 43; end
                    out[6][3] <= arctan_ascii_result[63:56];
                    out[6][4] <= arctan_ascii_result[55:48];
                    out[6][5] <= arctan_ascii_result[47:40];
                    out[6][6] <= arctan_ascii_result[39:32];
                    out[6][7] <= arctan_ascii_result[31:24];
                    out[6][8] <= arctan_ascii_result[23:16];
                    out[6][9] <= arctan_ascii_result[15:8];
                    out[6][10] <= arctan_ascii_result[7:0];
               end
            end
//            3'b100: begin
//                if (atan2_flag) begin
//                    if (atan2_sign) begin out[6][2] <= 45; end
//                    else begin out[6][2] <= 43; end
//                    out[6][3] <= atan2_ascii_result[63:56];
//                    out[6][4] <= atan2_ascii_result[55:48];
//                    out[6][5] <= atan2_ascii_result[47:40];
//                    out[6][6] <= atan2_ascii_result[39:32];
//                    out[6][7] <= atan2_ascii_result[31:24];
//                    out[6][8] <= atan2_ascii_result[23:16];
//                    out[6][9] <= atan2_ascii_result[15:8];
//                    out[6][10] <= atan2_ascii_result[7:0];
//               end
//            end
            default: begin
                out[6][2] <= 0;
                out[6][3] <= 0;
                out[6][4] <= 0;
                out[6][5] <= 0;
                out[6][6] <= 0;
                out[6][7] <= 0;
                out[6][8] <= 0;
                out[6][9] <= 0;
                out[6][10] <= 0;
            end
        endcase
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
            if (flag && grid_row_idx == 3) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            else if (!flag && grid_row_idx == 4) begin
                oled_colour <= 16'b11111_101001_00000;
            end
            else begin
                oled_colour <= 16'b11111_111111_11111;
            end
        end
        else begin
            oled_colour <= 16'b00000_000000_00000;
        end
    end

endmodule
