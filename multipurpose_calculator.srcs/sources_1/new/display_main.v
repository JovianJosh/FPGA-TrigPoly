`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.10.2025 21:15:19
// Design Name: 
// Module Name: main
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

module display_main(
    input basys_clock,
    input btnU,
    input btnD,
    input btnC,
    input btnL,
    input btnR,
    input uart_done,
    input [7:0] uart_message,
    output [7:0] JA,
    output [7:0] JB
    );
    
    wire clk_6p25mhz;
    clock_divider unit_6p25mhz (basys_clock, 7, clk_6p25mhz);
    
    wire frame_begin_right, send_pixel_right, sample_pixel_right;
    wire [12:0] pixel_index_right; 
    wire [2:0] selected_menu;
    wire [15:0] main_menu_oled_colour;
    
    reg is_in_main_menu = 1;
    reg is_in_trigono_left = 0;
    reg is_in_graphic_left = 0;
    reg is_in_graphic_right = 0;
    
    wire persist_graphic_right;
    
    main_menu main_menu_controller (
        .basys_clock(basys_clock),
        .btnU(btnU),
        .btnD(btnD),
        .btnC(btnC),
        .is_active(is_in_main_menu),
        .pixel_index(pixel_index_right),
        .oled_colour(main_menu_oled_colour),
        .selected_menu(selected_menu),
        .uart_message(uart_message),
        .uart_done(uart_done)
    );
    
    wire [15:0] trigono_right_oled_colour;
    wire [2:0] trigono_left_func_select;
    wire [63:0] trigono_left_number;
    wire [63:0] trigono_left_number2;
    wire trigono_left_flag;
    
    trigono_right_display trigono_right(
        .basys_clock(basys_clock),
        .pixel_index(pixel_index_right),
        .oled_colour(trigono_right_oled_colour),
        .func_select(trigono_left_func_select),
        .number(trigono_left_number),
        .number2(trigono_left_number2),
        .flag(trigono_left_flag)
    );
    
    wire [15:0] graphic_right_oled_colour;
    wire [2:0] graphic_left_func_select;
    wire [63:0] graphic_left_expression;
    wire [31:0] zoom_x;
    wire [31:0] zoom_y;
    
    graphic_right_display graphic_right(
        .basys_clock(basys_clock),
        .pixel_index(pixel_index_right),
        .oled_colour(graphic_right_oled_colour),
        .func_select(graphic_left_func_select),
        .expression(graphic_left_expression),
        .is_active(is_in_graphic_right),
        .persist(persist_graphic_right),
        .btnU(btnU),
        .btnD(btnD),
        .btnL(btnL),
        .btnR(btnR),
        .btnC(btnC),
        .zoom_x(zoom_x),
        .zoom_y(zoom_y),
        .uart_message(uart_message),
        .uart_done(uart_done)
    );
    
    reg [15:0] oled_colour_right = 16'b00000_000000_00000;
    
    Oled_Display right_led_instance(
        .clk(clk_6p25mhz), 
        .reset(0), // 0: GND 
        .frame_begin(frame_begin_right), 
        .sending_pixels(send_pixel_right),
        .sample_pixel(sample_pixel_right), 
        .pixel_index(pixel_index_right), 
        .pixel_data(oled_colour_right), 
        .cs(JB[0]), 
        .sdin(JB[1]), 
        .sclk(JB[3]), 
        .d_cn(JB[4]), 
        .resn(JB[5]), 
        .vccen(JB[6]),
        .pmoden(JB[7])
    ); 
    
    always @ (selected_menu) 
    begin
        case (selected_menu)
            0: oled_colour_right <= main_menu_oled_colour;
            2: oled_colour_right <= graphic_right_oled_colour;
            5: oled_colour_right <= trigono_right_oled_colour;
            default: oled_colour_right <= 16'b00000_000000_00000;
        endcase
    end
    
    wire frame_begin_left, send_pixel_left, sample_pixel_left;
    wire [12:0] pixel_index_left; 
        
    reg [15:0] oled_colour_left = 16'b00000_000000_00000;
    
    Oled_Display left_led_instance(
        .clk(clk_6p25mhz), 
        .reset(0), // 0: GND 
        .frame_begin(frame_begin_left), 
        .sending_pixels(send_pixel_left),
        .sample_pixel(sample_pixel_left), 
        .pixel_index(pixel_index_left), 
        .pixel_data(oled_colour_left), 
        .cs(JA[0]), 
        .sdin(JA[1]), 
        .sclk(JA[3]), 
        .d_cn(JA[4]), 
        .resn(JA[5]), 
        .vccen(JA[6]),
        .pmoden(JA[7])
    ); 
    
    wire [15:0] trigono_left_oled_colour;
    wire exit_flag_trigono_left;
    
    trigono_left_display trigono_left(
        .basys_clock(basys_clock),
        .btnU(btnU),
        .btnD(btnD),
        .btnR(btnR),
        .btnL(btnL),
        .btnC(btnC),
        .pixel_index(pixel_index_left),
        .oled_colour(trigono_left_oled_colour),
        .exit(exit_flag_trigono_left),
        .func_select(trigono_left_func_select),
        .number(trigono_left_number),
        .number2(trigono_left_number2),
        .flag(trigono_left_flag),
        .is_active(is_in_trigono_left),
        .uart_message(uart_message),
        .uart_done(uart_done)
    );
    
    wire [15:0] graphic_left_oled_colour;
    wire exit_flag_graphic_left;
    wire jump_to_right_flag_graphic_left;
    
    graphic_left_display graphic_left(
        .basys_clock(basys_clock),
        .btnU(btnU),
        .btnD(btnD),
        .btnR(btnR),
        .btnL(btnL),
        .btnC(btnC),
        .uart_message(uart_message),
        .pixel_index(pixel_index_left),
        .oled_colour(graphic_left_oled_colour),
        .exit(exit_flag_graphic_left),
        .jump_to_right(jump_to_right_flag_graphic_left),
        .func_select(graphic_left_func_select),
        .expression(graphic_left_expression),
        .is_active(is_in_graphic_left),
        .rngx(zoom_x),
        .rngy(zoom_y),
        .uart_done(uart_done)
    );
    
    always @ (posedge basys_clock) 
    begin
        if (exit_flag_trigono_left || exit_flag_graphic_left || selected_menu == 0) begin 
            is_in_main_menu <= 1;
            is_in_trigono_left <= 0; 
            is_in_graphic_left <= 0;
            is_in_graphic_right <= 0;
        end
        else if (selected_menu == 2) begin
            if (jump_to_right_flag_graphic_left || persist_graphic_right) begin
                is_in_main_menu <= 0;
                is_in_trigono_left <= 0;
                is_in_graphic_left <= 0;
                is_in_graphic_right <= 1;
            end
            else begin
                is_in_main_menu <= 0;
                is_in_trigono_left <= 0;
                is_in_graphic_left <= 1;
                is_in_graphic_right <= 0;
            end
        end
        else if (selected_menu == 5) begin 
            is_in_main_menu <= 0; 
            is_in_trigono_left <= 1;
            is_in_graphic_left <= 0;
            is_in_graphic_right <= 0;
        end
    end
    
    always @ (selected_menu) begin
        case (selected_menu)
            2: oled_colour_left <= graphic_left_oled_colour;
            5: oled_colour_left <= trigono_left_oled_colour;
            default: oled_colour_left <= 16'b00000_000000_00000;
        endcase
    end
    
endmodule
