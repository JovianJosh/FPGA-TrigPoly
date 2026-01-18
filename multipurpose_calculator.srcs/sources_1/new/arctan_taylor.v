`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2025 18:27:58
// Design Name: 
// Module Name: arctan_taylor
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


module arctan_taylor(
    input clk,
    input rst,
    input start,
    input signed [31:0] x,
    output reg signed [31:0] angle,//Q16.16
    output signed [31:0] abs_angle,
    output negative,
    output reg done
);

    //use q16.16
    parameter signed [31:0] PI_OVER_2 = 102944,      // 1.5708 * 2^16
                            ONE = 65536,             // 1.0 * 2^16
                            INV_3 = 21845,           // 1/3 * 2^16
                            INV_5 = 13107,           // 1/5 * 2^16
                            INV_7 = 9362,            // 1/7 * 2^16
                            INV_9 = 7281,            // 1/9 * 2^16
                            INV_11 = 5957,
                            INV_13 = 5041,
                            INV_15 = 4369,
                            INV_17 = 3855,
                            INV_19 = 3449,
                            ZERO_POINT9 = 58982,     // 0.9 * 2^16
                            RAD_TO_DEG = 3755;       // 180/pi * 2^16
    
    parameter IDLE = 0,
              RANGE_CHECK = 1,
              COMPUTE_RECIPROCAL = 2,
              X2 = 3,
              H1 = 4, H2 = 5, H3 = 6, H4 = 7, H5 = 8, H6 = 9, H7 = 10,
              H8 = 11, H9 = 12, H10 = 13, H11 = 14, H12 = 15, H13 = 16,
              H14 = 17, H15 = 18, H16 = 19, H17 = 20, H18 = 21, H19 = 22,
              FINISH = 23,
              SIGN = 24,
              CONV = 25;

    reg [5:0] state = IDLE;
    reg signed [31:0] x_abs;
    reg signed [31:0] x_reduced;
    reg signed [31:0] x2;
    reg signed [31:0] temp;
    reg signed [31:0] acc;
    reg signed [31:0] result;
    reg signed [31:0] x_point9;
    reg signed [31:0] angle_rad;
    reg result_sign;
    reg use_reciprocal;

    function automatic signed [31:0] qdiv;
        input signed [31:0] a;
        input signed [31:0] b;
        reg signed [63:0] temp_div;
        begin
            temp_div = a;
            temp_div = temp_div << 16;
            temp_div = temp_div / b;
            qdiv = temp_div[31:0];
        end
    endfunction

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

    always@(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            x_abs <= 0;
            x_reduced <= 0;
            temp <= 0;
            acc <= 0;
            result <= 0;
            result_sign <= 0;
            use_reciprocal <= 0;
            done <= 0;
            angle <= 0;
            angle_rad <= 0;
        end
        else begin
            case (state)
                IDLE : begin
                    done <= 0;
                    use_reciprocal <= 0;
                    if (start) begin
                        if (x < 0) begin
                            x_abs <= -x;
                            result_sign <= 1;
                        end
                        else begin
                            x_abs <= x;
                            result_sign <= 0;
                        end
                        state <= RANGE_CHECK;
                    end
                end
                    
                RANGE_CHECK : begin
                    if (x_abs > ONE) begin
                        use_reciprocal <= 1;
                        state <= COMPUTE_RECIPROCAL;
                    end else begin
                        x_reduced <= x_abs;
                        use_reciprocal <= 0;
                        state <= X2;
                    end
                end
                
                COMPUTE_RECIPROCAL : begin
                    x_reduced <= qdiv(ONE, x_abs);
                    state <= X2;
                end
                
                X2 : begin x2 <= qmul(x_reduced, x_reduced); acc <= INV_19; state <= H1; end
                H1 : begin temp <= qmul(x2, acc); state <= H2; end
                H2 : begin acc <= INV_17 - temp; state <= H3; end
                H3 : begin temp <= qmul(x2, acc); state <= H4; end
                H4 : begin acc <= INV_15 - temp; state <= H5; end
                H5 : begin temp <= qmul(x2, acc); state <= H6; end
                H6 : begin acc <= INV_13 - temp; state <= H7; end
                H7 : begin temp <= qmul(x2, acc); state <= H8; end
                H8 : begin acc <= INV_11 - temp; state <= H9; end
                H9 : begin temp <= qmul(x2, acc); state <= H10; end
                H10: begin acc <= INV_9 - temp; state <= H11; end
                H11: begin temp <= qmul(x2, acc); state <= H12; end
                H12: begin acc <= INV_7 - temp; state <= H13; end
                H13: begin temp <= qmul(x2, acc); state <= H14; end
                H14: begin acc <= INV_5 - temp; state <= H15; end
                H15: begin temp <= qmul(x2, acc); state <= H16; end
                H16: begin acc <= INV_3 - temp; state <= H17; end
                H17: begin temp <= qmul(x2, acc); state <= H18; end
                H18: begin acc <= ONE - temp; state <= H19; end
                H19: begin temp <= qmul(x_reduced, acc); state <= FINISH; end
                
                FINISH: begin
                    result <= temp;
                    x_point9 <= (x_reduced - ZERO_POINT9);
                    state <= SIGN;
                end
                
                SIGN : begin
                    if (use_reciprocal) begin
                        // for |x| > 1: arctan(|pi|) = pi/2 - arctan(1/|x|)
                        if (x_reduced >= ZERO_POINT9) begin
                            angle_rad <= PI_OVER_2 - (result + (x_point9 >> 2));
                        end else begin
                            angle_rad <= PI_OVER_2 - result;
                        end
                    end else begin
                        // for |x| <= 1: direct computation
                        if (x_reduced >= ZERO_POINT9) begin
                            angle_rad <= result + (x_point9 >> 2); //linear approximation for the case  0.9 <= x <= 1.0
                        end else begin
                            angle_rad <= result;
                        end
                    end                    
                    state <= CONV;
                end
                    
                CONV : begin
                    angle <= qmul(angle_rad, RAD_TO_DEG) * 1000;
                    done <= 1;
                    state <= IDLE;
                end
                    
                default : state <= IDLE;
            endcase 
        end
    end
    
    assign abs_angle = ((result_sign) ? -angle : angle);
    assign negative = (result_sign);
            
endmodule