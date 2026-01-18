`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 16:45:55
// Design Name: 
// Module Name: graphic_right_display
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


module graphic_right_display(
    input basys_clock,
    input [12:0] pixel_index,
    input [2:0] func_select, // from graphic_left_display
    /*
        000: no function selected
        001: sin
        010: cos
        011: atan
        100: polynom
    */
    input [63:0] expression,
    input is_active,
    input btnU,
    input btnD,
    input btnL,
    input btnR,
    input btnC,
    input uart_done,
    input [7:0] uart_message,
    input [31:0] zoom_x, // Q16.16
    input [31:0] zoom_y, // Q16.16
    output reg persist = 0,
    output reg [15:0] oled_colour = 16'b00000_000000_00000,
    output reg [3:0] leds = 0
    );
    
    function automatic signed [31:0] qmul;
        input signed [31:0] a;
        input signed [31:0] b;
        reg signed [63:0] tmp;
        begin
            tmp = a * b;
            qmul = tmp >>> 16;
        end
    endfunction
    
    wire [63:0] reversed_expression;
    assign reversed_expression[7:0] = expression[63:56];
    assign reversed_expression[15:8] = expression[55:48];
    assign reversed_expression[23:16] = expression[47:40];
    assign reversed_expression[31:24] = expression[39:32];
    assign reversed_expression[39:32] = expression[31:24];
    assign reversed_expression[47:40] = expression[23:16];
    assign reversed_expression[55:48] = expression[15:8];
    assign reversed_expression[63:56] = expression[7:0];
    
    /* Clocking */
    wire clk_25mhz, clk_1000hz;
    clock_divider unit_25mhz (basys_clock, 1, clk_25mhz);
    clock_divider unit_1000hz (basys_clock, 49_999, clk_1000hz);
    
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
        out[7][1] = 121; // y
        out[7][2] = 61; // =
    end
    
    always @ (func_select, expression)
    begin
        case (func_select)
            3'b001: begin // sin
                out[7][3] <= 115; // s
                out[7][4] <= 105; // i
                out[7][5] <= 110; // n
                out[7][6] <= 40; // ( 
                out[7][7] <= 120; // x
                out[7][8] <= 41; // )
                out[7][9] <= 0;
                out[7][10] <= 0;
            end
            3'b010: begin
                out[7][3] <= 99; // c
                out[7][4] <= 111; // o
                out[7][5] <= 115; // s
                out[7][6] <= 40; // (
                out[7][7] <= 120; // x
                out[7][8] <= 41; // )
                out[7][9] <= 0;
                out[7][10] <= 0;
            end
            3'b011: begin
                out[7][3] <= 97; // a
                out[7][4] <= 116; // t
                out[7][5] <= 97; // a
                out[7][6] <= 110; // n
                out[7][7] <= 40; // (
                out[7][8] <= 120; // x
                out[7][9] <= 41; // )
                out[7][10] <= 0;
            end
            3'b100: begin
                out[7][3] <= expression[7:0];
                out[7][4] <= expression[15:8];
                out[7][5] <= expression[23:16];
                out[7][6] <= expression[31:24];
                out[7][7] <= expression[39:32];
                out[7][8] <= expression[47:40];
                out[7][9] <= expression[55:48];
                out[7][10] <= expression[63:56];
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
    
    /* Center coordinate */
    reg [6:0] center_col = 47;
    reg [5:0] center_row = 27; 
    
    wire signed [31:0] val_x = qmul((cur_col - center_col) <<< 16, zoom_x / 5);
    wire signed [31:0] val_y = (center_row - cur_row) * zoom_y;
    
    /* Compute sin */
    wire signed [31:0] computed_y_sin_async;
    wire sin_rst = 0;
    wire sin_done_flag;
    sin_taylor sin_instance(
        .clk(basys_clock),
        .rst(sin_rst),
        .start(1),
        .degrees(val_x >>> 16), // convert to signed [15:0]
        .sin_out(computed_y_sin_async),
        .done(sin_done_flag)
    );
    
    reg signed [31:0] computed_y_sin; // Q16.16
    always @(posedge clk_25mhz) begin
        computed_y_sin <= computed_y_sin_async;
    end
    
    wire signed [31:0] sin_diff = computed_y_sin - val_y;
    wire signed [31:0] sin_abs_diff = sin_diff[31] ? -sin_diff : sin_diff;
    wire sin_is_close = (sin_abs_diff < zoom_y); // check if |computed_y_sin - val_y| < zoom_y
    
    /* Compute cos */
    wire signed [31:0] computed_y_cos_async;
    wire cos_rst = 0;
    wire cos_done_flag;
    cos_taylor cos_instance(
        .clk(basys_clock),
        .rst(sin_rst),
        .start(1),
        .degrees(val_x >>> 16), // convert to signed [15:0]
        .cos_out(computed_y_cos_async),
        .done(cos_done_flag)
    );
    
    reg signed [31:0] computed_y_cos; // Q16.16
    always @(posedge clk_25mhz) begin
        computed_y_cos <= computed_y_cos_async;
    end
    
    wire signed [31:0] cos_diff = computed_y_cos - val_y;
    wire signed [31:0] cos_abs_diff = cos_diff[31] ? -cos_diff : cos_diff;
    wire cos_is_close = (cos_abs_diff < zoom_y); // check if |computed_y_cos - val_y| < zoom_y
    
    /* Compute arctan */
    wire signed [31:0] computed_y_arctan_async;
    wire arctan_rst = 0;
    wire arctan_done_flag;
    wire arctan_negative;
    arctan_taylor arctan_instance(
        .clk(basys_clock),
        .rst(sin_rst),
        .start(1),
        .x(val_x),
        .abs_angle(computed_y_arctan_async),
        .negative(arctan_negative),
        .done(arctan_done_flag)
    );
    
    reg signed [31:0] computed_y_arctan; // Q16.16
    always @(posedge clk_25mhz) begin
        computed_y_arctan <= computed_y_arctan_async;
    end
    
    wire signed [31:0] arctan_diff = computed_y_arctan - val_y;
    wire signed [31:0] arctan_abs_diff = arctan_diff[31] ? -arctan_diff : arctan_diff;
    wire arctan_is_close = (arctan_abs_diff < zoom_y); // check if |computed_y_arctan - val_y| < zoom_y
    
//    /* Compute polynom */
    wire signed [31:0] computed_y_polynom_async;
    wire polynom_rst = 0;
    wire polynom_done_flag;
    
    polynom_computer_fsm polynom_instance(
        .basys_clock(basys_clock),
        .rst(polynom_rst),
        .start(1),
        .raw_expr(reversed_expression),
        .x(val_x),
        .res(computed_y_polynom_async),
        .done(polynom_done_flag)
    );
    
    reg signed [31:0] computed_y_polynom; // Q16.16
    always @(posedge clk_25mhz) begin
        computed_y_polynom <= computed_y_polynom_async;
    end
    
    wire signed [31:0] polynom_diff = computed_y_polynom - val_y;
    wire signed [31:0] polynom_abs_diff = polynom_diff[31] ? -polynom_diff : polynom_diff;
    wire polynom_is_close = (polynom_abs_diff < zoom_y); // check if |computed_y_polynom - val_y| < zoom_y
    
    always @(posedge clk_25mhz) begin
        if (grid_row_idx == 7) begin
            if (is_on_bit) begin
                oled_colour <= 16'b11111_111111_11111;
            end
            else begin
                oled_colour <= 16'b00000_000000_00000;
            end
        end
        else begin
            if (cur_row == center_row || cur_col == center_col) begin
                oled_colour <= 16'b11111_111111_11111;
            end
            else if ((cur_row == center_row - 1 || cur_row == center_row + 1)
                && cur_col % 5 == center_col % 5) begin
                oled_colour <= 16'b11111_111111_11111;
            end
            else if ((cur_col == center_col - 1 || cur_col == center_col + 1) 
                && (cur_row % 5 == center_row % 5)) begin
                oled_colour <= 16'b11111_111111_11111;
            end
            else begin
                oled_colour <= 16'b00000_000000_00000;
            end
            case (func_select)
                3'b001: begin
                    if (sin_is_close) begin oled_colour <= 16'b11111_000000_00000; end
                end
                3'b010: begin
                    if (cos_is_close) begin oled_colour <= 16'b11111_000000_00000; end
                end
                3'b011: begin
                    if (arctan_is_close) begin oled_colour <= 16'b11111_000000_00000; end
                end
                3'b100: begin
                    if (polynom_is_close) begin oled_colour <= 16'b11111_000000_00000; end
                end
            endcase
            
        end
    end
    
    /* Button Debouncer */
    wire debounced_btnU, debounced_btnD, debounced_btnR, debounced_btnL, debounced_btnC;
    button_debouncer btnU_debouncer (clk_1000hz, btnU, debounced_btnU);
    button_debouncer btnD_debouncer (clk_1000hz, btnD, debounced_btnD);
    button_debouncer btnL_debouncer (clk_1000hz, btnL, debounced_btnL);
    button_debouncer btnR_debouncer (clk_1000hz, btnR, debounced_btnR);
    button_debouncer btnC_debouncer (clk_1000hz, btnC, debounced_btnC);
    
    /* Button counter */
    reg [7:0] counter_d = 0;
    reg [7:0] counter_u = 0;
    reg [9:0] counter_l = 0;
    reg [7:0] counter_r = 0;
    reg [7:0] counter_c = 0;
    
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
                counter_l <= (counter_l == 1000) ? 0 : counter_l + 1; // for jump to left
                counter_r <= 0;
                counter_u <= 0;
                counter_c <= 0;
            end
            else begin
                counter_l <= 0;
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
                counter_c <= (counter_c == 200) ? 0 : counter_c + 1;
            end
        end
    end
    
    reg [31:0] counter = 0;
    always @ (posedge basys_clock)
    begin
        if (is_active && uart_done) begin
            case (uart_message)
                119: begin // w
                    center_row <= (center_row == 0) ? center_row : center_row - 1;
                end
                97: begin // a
                    center_col <= (center_col == 0) ? center_col : center_col - 1;
                end
                115: begin // s
                    center_row <= (center_row == 63) ? center_row : center_row + 1;
                end
                100: begin // 100
                    center_col <= (center_col == 95) ? center_col : center_col + 1;
                end
                32: begin // space
                    center_col <= 47;
                    center_row <= 27;
                end
            endcase
        end
        if (counter == 99_999) begin 
            if (counter_d == 200) begin 
                center_row <= (center_row == 63) ? center_row : center_row + 1;
            end
            if (counter_u == 200) begin
                center_row <= (center_row == 0) ? center_row : center_row - 1;
            end
            if (counter_l == 200) begin
                center_col <= (center_col == 0) ? center_col : center_col - 1;
            end
            if (counter_r == 200) begin
                center_col <= (center_col == 95) ? center_col : center_col + 1;
            end
            if (counter_c == 200) begin
                center_col <= 47;
                center_row <= 27;
            end
            counter <= 0;
        end
        else begin
            counter <= counter + 1;
        end
    end
    
    reg prev_is_active = 1;
    always @ (posedge basys_clock)
    begin
        if (is_active && uart_done && uart_message == 60) begin
            persist <= 0;
        end
        prev_is_active <= is_active;
        if (~prev_is_active && is_active) begin
            persist <= 1;
        end
        if (counter_l == 1000) begin
            persist <= 0;
        end
    end
endmodule
