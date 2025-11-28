`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 01:14:58
// Design Name: 
// Module Name: ascii_to_q16_0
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

module ascii_to_q16_0(
    input  [63:0] number, // 8 ascii
    // most significant digit is located at [7:0]
    // least significant digit is located at [63:56]
    output [15:0] result // Q16.0
);

    integer i;
    integer int_part;
    reg [7:0] c;
    reg [31:0] res;
    reg stop_flag; // to ignore parsing after decimal point is detected

    assign result = res;

    always @(*) begin
        int_part = 0;
        stop_flag = 0;

        for (i = 7; i >= 0; i = i - 1) begin
            case (i)
                7: c = number[7:0];
                6: c = number[15:8];
                5: c = number[23:16];
                4: c = number[31:24];
                3: c = number[39:32];
                2: c = number[47:40];
                1: c = number[55:48];
                0: c = number[63:56];
                default: c = 8'd0;
            endcase

            if (!stop_flag) begin
                if (c >= 48 && c <= 57) begin // '0' to '9'
                    int_part = int_part * 10 + (c - 48);
                end else if (c == 46) begin // '.'
                    stop_flag = 1;
                end
            end
        end

        res = int_part;
    end

endmodule
