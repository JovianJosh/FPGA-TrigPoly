`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 01:28:23
// Design Name: 
// Module Name: q16_16_to_ascii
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


module q16_16_to_ascii(
    input  [31:0] value, // Q16.16
    output [63:0] ascii_out // 8 ascii bytes: d3 d2 d1 d0 . f2 f1 f0
);

    wire [15:0] int_u  = value[31:16];
    wire [15:0] frac_u = value[15:0];

    wire [31:0] frac_mul = {16'd0, frac_u} * 16'd1000;
    wire [15:0] frac1000 = frac_mul[31:16];

    function [3:0] u_mod10;
        input [15:0] n;
        reg   [15:0] q10;
        begin
            q10     = n / 10;
            u_mod10 = n - (q10 * 10);
        end
    endfunction

    reg [15:0] n;
    reg [3:0] d0, d1, d2, d3;
    always @* begin
        n  = int_u;
        d0 = u_mod10(n); n = n / 10;
        d1 = u_mod10(n); n = n / 10;
        d2 = u_mod10(n); n = n / 10;
        d3 = u_mod10(n);
    end

    reg [15:0] f;
    reg [3:0] f2, f1, f0;
    always @* begin
        f  = frac1000;
        f0 = u_mod10(f); f = f / 10;
        f1 = u_mod10(f); f = f / 10;
        f2 = u_mod10(f);
    end

    wire [7:0] A3 = 8'd48 + {4'd0, d3};
    wire [7:0] A2 = 8'd48 + {4'd0, d2};
    wire [7:0] A1 = 8'd48 + {4'd0, d1};
    wire [7:0] A0 = 8'd48 + {4'd0, d0};

    wire [7:0] DOT = 8'd46;

    wire [7:0] F2 = 8'd48 + {4'd0, f2};
    wire [7:0] F1 = 8'd48 + {4'd0, f1};
    wire [7:0] F0 = 8'd48 + {4'd0, f0};

    assign ascii_out = {A3, A2, A1, A0, DOT, F2, F1, F0};

endmodule
