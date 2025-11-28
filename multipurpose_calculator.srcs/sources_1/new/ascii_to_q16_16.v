`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 00:45:26
// Design Name: 
// Module Name: ascii_to_q16_16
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


module ascii_to_q16_16(
    input  [63:0] number, // 8 ascii
    output [31:0] result // Q16.16
);

    integer i;
    integer int_part;
    integer frac_part;
    integer frac_div;
    reg [7:0] c;
    reg seen_dot;
    reg [31:0] res;

    assign result = res;

    always @(*) begin
        int_part = 0;
        frac_part = 0;
        frac_div = 1;
        seen_dot = 0;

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
            endcase

            if (c >= 48 && c <= 57) begin // '0' to '9'
                if (!seen_dot)
                    int_part = int_part * 10 + (c - 8'd48);
                else begin
                    frac_part = frac_part * 10 + (c - 8'd48);
                    frac_div = frac_div * 10;
                end
            end
            else if (c == 46) begin // '.'
                seen_dot = 1;
            end
        end

        res = (int_part << 16) + ((frac_part << 16) / frac_div);
    end

endmodule
