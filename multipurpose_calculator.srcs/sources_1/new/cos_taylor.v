`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2025 00:21:02
// Design Name: 
// Module Name: cos_taylor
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


module cos_taylor(
    input clk,
    input rst,
    input start,
    input signed [15:0] degrees,
    output reg signed [31:0] cos_out,   // Q16.16
    output signed [15:0] abs_cos,
    output negative,
    output reg done
);

    parameter signed [31:0] DEG_TO_RAD = 1144; // pi/180 * 2^16 = 1144
    parameter signed [31:0] INV_8FACT = 416;   // 1/40320 * 2^16 * 256
    parameter signed [31:0] INV_6FACT = 23301; // 1/720 * 2^16 * 256
    parameter signed [31:0] INV_4FACT = 699050; // 1/24 * 2^16 * 256  
    parameter signed [31:0] INV_2FACT = 8388608; // 1/2 * 2^16 * 256
    parameter signed [31:0] ONE = 16777216; // 1.0 * 2^16 * 256 = 16777216
    //calculations will be done in Q8.24 since the fractional values are more critical in calculation
    //then shift back to Q16.16 right after calculations
    
    parameter IDLE = 0,
              REDUCE = 1,
              QUADRANT = 2,
              CONVERT = 3,
              X2 = 4,
              H1 = 5,
              H2 = 6,
              H3 = 7,
              H4 = 8,
              H5 = 9,
              H6 = 10,
              H7 = 11,
              H8 = 12,
              FINISH = 13;

    reg [3:0] state;
    reg signed [15:0] deg_mod;
    reg [7:0] deg_core;
    reg sign_result;
    reg signed [31:0] x_rad;
    reg signed [31:0] x2;
    reg signed [31:0] temp;
    reg signed [31:0] acc;

    function automatic signed [31:0] qmul;
        input signed [31:0] a;
        input signed [31:0] b;
        reg signed [63:0] p;
        reg signed [63:0] rounded;
        begin
            p = a * b;
            rounded = p + (1 << 15);
            qmul = rounded[47:16];
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            done <= 0;
            cos_out <= 0;
            deg_mod <= 0;
            deg_core <= 0;
            sign_result <= 0;
            x_rad <= 0;
            x2 <= 0;
            temp <= 0;
            acc <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        deg_mod <= degrees;
                        state <= REDUCE;
                    end
                end
            
                REDUCE: begin
                    if (deg_mod < 0) begin
                        deg_mod <= deg_mod + 360;
                        state <= REDUCE;
                    end
                    else if (deg_mod >= 360) begin
                        deg_mod <= deg_mod - 360;
                        state <= REDUCE;
                    end
                    else begin
                        state <= QUADRANT;
                    end
                end

                QUADRANT : begin
                    sign_result <= 0;
                    if (deg_mod <= 90) begin
                        deg_core <= deg_mod;
                    end else if (deg_mod <= 180) begin
                        deg_core <= 180 - deg_mod;
                        sign_result <= 1;
                    end else if (deg_mod <= 270) begin
                        deg_core <= deg_mod - 180;
                        sign_result <= 1;
                    end else begin
                        deg_core <= 360 - deg_mod;
                        //basically the 4 quadrants
                    end
                    state <= CONVERT;
                end

                CONVERT: begin
                    x_rad <= deg_core * DEG_TO_RAD; // Q8.24 format
                    state <= X2;
                end

                X2: begin
                    x2 <= qmul(x_rad, x_rad); // x^2 in Q8.24
                    state <= H1;
                end

                H1: begin
                    temp <= qmul(INV_8FACT, x2); // x^2/8!
                    state <= H2;
                end

                H2: begin
                    acc <= INV_6FACT - temp; // 1/6! - x^2/8!
                    state <= H3;
                end

                H3: begin
                    temp <= qmul(acc, x2); // x^2 * (1/6! - x^2/8!)
                    state <= H4;
                end

                H4: begin
                    acc <= INV_4FACT - temp; // 1/4! - x^2 * (1/6! - x^2/8!)
                    state <= H5;
                end

                H5: begin
                    temp <= qmul(acc, x2); // x^2 * (1/4! - x^2 * (1/6! - x^2/8!))
                    state <= H6;
                end

                H6: begin
                    acc <= INV_2FACT - temp; // 1/2! - x^2 * (1/4! - x^2 * (1/6! - x^2/8!))
                    state <= H7;
                end

                H7: begin
                    temp <= qmul(acc, x2); // x^2 * (1/2! - x^2 * (1/4! - x^2 * (1/6! - x^2/8!)))
                    state <= H8;
                end

                H8: begin
                    acc <= ONE - temp; // 1 - x^2 * (1/2! - x^2 * (1/4! - x^2 * (1/6! - x^2/8!)))
                    state <= FINISH;
                end

                FINISH: begin
                    //shift back from 8.24 to 16.16 then add 0.000229 (error tolerance for overflow)
                    cos_out <= (sign_result) ? -((acc + 3842) >> 8) : ((acc + 3842) >> 8);
                    done <= 1;
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
            end
            end

    assign abs_cos = sign_result ? -cos_out : cos_out;
    assign negative = sign_result;
    //this is the part that will be used for the IO and parsing
    //cos_out is the whole array of bits. and these are the integer and fixed point bits

endmodule
