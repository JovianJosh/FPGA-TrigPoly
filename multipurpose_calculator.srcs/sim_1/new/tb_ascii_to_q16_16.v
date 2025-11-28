`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 00:52:31
// Design Name: 
// Module Name: tb_ascii_to_q16_16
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


module tb_ascii_to_q16_16;
    reg  [63:0] number;
    wire [31:0] result;

    ascii_to_q16_16 uut (
        .number(number),
        .result(result)
    );

    initial begin
//        number = "00012.50";   // ASCII characters
//        #1 $display("Input: %s -> Q16.16 = %b", number, result);
//        #1 $display("Input: %s -> Q16.16 = %h", number, result);

//        number = "123.4567";
//        #1 $display("Input: %s -> Q16.16 = %b", number, result);
//        #1 $display("Input: %s -> Q16.16 = %h", number, result);

        number[7:0] = 48; // 0
        number[15:8] = 46; // .
        number[23:16] = 56; // 8
        number[31:24] = 0;
        number[39:32] = 0;
        number[47:40] = 0;
        number[55:48] = 0;
        number[63:56] = 0;
        #1 $display("Q16.16 = %b", result);

        $finish;
    end
endmodule

