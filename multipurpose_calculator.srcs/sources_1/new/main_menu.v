`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.10.2025 16:04:13
// Design Name: 
// Module Name: main_menu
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

module main_menu(
    input basys_clock,
    input btnU,
    input btnD,
    input btnC,
    input [12:0] pixel_index,
    input is_active,
    input [7:0] uart_message,
    input uart_done,
    output reg [15:0] oled_colour = 16'b00000_000000_00000,
    output reg [2:0] selected_menu = 3'b000
    );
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
        out[0][4] = 77;   out[0][5] = 79;   out[0][6] = 68;   out[0][7] = 69;
        out[2][1] = 71;   out[2][2] = 114;  out[2][3] = 97;   out[2][4] = 112;
        out[2][5] = 104;  out[2][6] = 105;  out[2][7] = 99;   out[3][1] = 73;   
        out[3][2] = 110;  out[3][3] = 116;  out[3][4] = 101;  out[3][5] = 103;  
        out[3][6] = 114;  out[3][7] = 97;   out[3][8] = 108;  out[4][1] = 68;
        out[4][2] = 101;  out[4][3] = 114;  out[4][4] = 105;  out[4][5] = 118;  
        out[4][6] = 97;   out[4][7] = 116;  out[4][8] = 105;  out[4][9] = 118;  
        out[4][10] = 101; out[5][1] = 84;   out[5][2] = 114;  out[5][3] = 105;  
        out[5][4] = 103;  out[5][5] = 111;  out[5][6] = 110;  out[5][7] = 111;
        out[2][0] = 62;
        out[6][1] = 67;  // C
        out[6][2] = 111; // o 
        out[6][3] = 110; // n
        out[6][4] = 116; // t
        out[6][5] = 105; // i
        out[6][6] = 110; // n
        out[6][7] = 117; // u
        out[6][8] = 105; // i
        out[6][9] = 116; // t
        out[6][10] = 121; // y
        out[7][1] = 68;   // D
        out[7][2] = 101;  // e
        out[7][3] = 99;   // c
        out[7][4] = 105;  // i
        out[7][5] = 109;  // m
        out[7][6] = 97;   // a
        out[7][7] = 108;  // l
    end
    
    wire is_on_bit;
    display_bit_checker bit_checker(
        .ascii(out[grid_row_idx][grid_col_idx]),
        .row(offset_row),
        .col(offset_col),
        .out_bit(is_on_bit)
    );
    
    reg [2:0] current_select = 2;
    
    always @(posedge clk_25mhz) begin
        if (is_on_bit)
            oled_colour <= (grid_row_idx == current_select) ? 16'b11111_101001_00000 : 16'b11111_111111_11111;
        else
            oled_colour <= 16'h0000;
    end
    
    /* Debounced Button */
    wire debounced_btnU, debounced_btnD, debounced_btnC;
    button_debouncer btnU_debouncer (clk_1000hz, btnU, debounced_btnU);
    button_debouncer btnD_debouncer (clk_1000hz, btnD, debounced_btnD);
    button_debouncer btnC_debouncer (clk_1000hz, btnC, debounced_btnC);
    
    reg [7:0] counter_u = 0;
    reg [7:0] counter_d = 0;
    
    always @ (posedge clk_1000hz)
    begin
        if (is_active) begin
            if (debounced_btnU) begin
                counter_d <= 0;
                counter_u <= (counter_u == 200) ? 0 : counter_u + 1;
            end
            if (debounced_btnD) begin
                counter_d <= (counter_d == 200) ? 0 : counter_d + 1;
                counter_u <= 0;
            end
        end
    end
    
    parameter w = 8'b01110111,
              a = 8'b01100001,
              s = 8'b01110011,
              d = 8'b01100100,
              space = 8'b00100000,
              enter = 8'b00001101;
              
    reg [17:0] counter = 0;
    
    always @ (posedge basys_clock)
    begin
        if (is_active && uart_done) begin
            case (uart_message)
                w: begin
                    current_select <= (current_select == 2) ? 7 : current_select - 1;
                    out[current_select][0] <= 0;
                    out[(current_select == 2) ? 7 : current_select - 1][0] <= 62;
                end 
                s: begin
                    current_select <= (current_select == 7) ? 2 : current_select + 1;
                    out[current_select][0] <= 0;
                    out[(current_select == 7) ? 2 : current_select + 1][0] <= 62;
                end 
                
            endcase
        end
        if (counter == 99_999) begin
            if (counter_u == 200) begin
                current_select <= (current_select == 2) ? 7 : current_select - 1;
                out[current_select][0] <= 0;
                out[(current_select == 2) ? 7 : current_select - 1][0] <= 62;
            end
            if (counter_d == 200) begin
                current_select <= (current_select == 7) ? 2 : current_select + 1;
                out[current_select][0] <= 0;
                out[(current_select == 7) ? 2 : current_select + 1][0] <= 62;
            end
            
            counter <= 0;
        end 
        
        else counter <= counter + 1;
    end 
    
    // If is_active change from 0 to 1, that means 'exit' get detected, so reset selected_menu
    // Only write current_select on rising edge of btnC
    reg prev_is_active = 1;
    reg prev_btnC = 0;
    always @ (posedge basys_clock)
    begin
        prev_is_active <= is_active;
        if (uart_done && is_active) begin
            if (uart_message == enter) selected_menu <= current_select;
        end
        prev_btnC <= debounced_btnC;
        if (~prev_is_active && is_active) begin
            selected_menu <= 0;
        end
        else if (~prev_btnC && debounced_btnC) begin
            selected_menu <= current_select;
        end
    end
endmodule
