`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 01:17:56
// Design Name: 
// Module Name: tb_ascii_to_q16_0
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


module tb_ascii_to_q16_0;
    reg  [63:0] number;
    wire [15:0] result;

    ascii_to_q16_0 uut (
        .number(number),
        .result(result)
    );

    initial begin
        $display("=== ASCII to Q16.0 Conversion Test ===");

//        number = "00012..50";
//        #1 $display("Input: %s -> Q16.0 = %b", number, result);

//        number = "123.4567";
//        #1 $display("Input: %s -> Q16.0 = %b", number, result);

//        number = "00007.75";
//        #1 $display("Input: %s -> Q16.0 = %b", number, result);

//        number = "42";
//        #1 $display("Input: %s -> Q16.0 = %b", number, result);

        number[7:0] = 48; // 0
        number[15:8] = 48; // 0
        number[23:16] = 49; // 1
        number[31:24] = 50; // 2
        number[39:32] = 51; // 3
        number[47:40] = 0;
        number[55:48] = 0;
        number[63:56] = 0;
        #1 $display("Q16.0 = %b", result);
        
        number[7:0] = 48; // 0
        number[15:8] = 46; // .
        number[23:16] = 56; // 8
        number[31:24] = 0;
        number[39:32] = 0;
        number[47:40] = 0;
        number[55:48] = 0;
        number[63:56] = 0;
        #1 $display("Q16.0 = %b", result);

        $finish;
    end
endmodule

