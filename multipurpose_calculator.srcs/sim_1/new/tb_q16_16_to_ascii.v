`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 01:30:43
// Design Name: 
// Module Name: tb_q16_16_to_ascii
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


module tb_q16_16_to_ascii;
    reg  [31:0] value;
    wire [63:0] ascii_out;

    q16_16_to_ascii uut (
        .value(value),
        .ascii_out(ascii_out)
    );

    initial begin
        $display("=== Q16.16 to ASCII Test ===");

        value = 32'h000C8000; // 12.5 in Q16.16
        #1 $display("Q16.16 = %h -> ASCII = %s", value, ascii_out);

        value = 32'h007B74BC; // ~123.4567
        #1 $display("Q16.16 = %h -> ASCII = %s", value, ascii_out);

        value = 32'h00077C00; // 7.75
        #1 $display("Q16.16 = %h -> ASCII = %s", value, ascii_out);

        value = 32'h00020000; // 2.0
        #1 $display("Q16.16 = %h -> ASCII = %s", value, ascii_out);

        value = 32'h00000000; // 0.0
        #1 $display("Q16.16 = %h -> ASCII = %s", value, ascii_out);
        
        value = 32'h00011000;
        #1 $display("Q16.16 = %h -> ASCII = %s", value, ascii_out);
        
        value = 32'b00000000001001101001111001010100;
        #1 $display("Q16.16 = %h -> ASCII = %s", value, ascii_out);
        
        value = 32'b0000000000000001_1010101010101010;
        #1 $display("Q16.16 = %h -> ASCII = %s", value, ascii_out);

        $finish;
    end
endmodule
