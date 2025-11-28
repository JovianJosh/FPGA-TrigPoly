`timescale 1ns/1ps

module sin_taylor(
    input clk,
    input rst,
    input start,
    input signed [15:0] degrees,
    output reg signed [31:0] sin_out,
    output signed [31:0] abs_sin,   // Q16.16
    output negative,
    output reg done
);
    parameter signed [31:0] DEG_TO_RAD = 1144; // pi/180 * 2^16 = 1144. not upscaled since we will square this
    parameter signed [31:0] INV_7FACT = 3328; // 1/5040 * 2^16 * 256 = 3328. upscaled to prevent truncation during multiplication shifting
    parameter signed [31:0] INV_5FACT = 139776; // 1/120 * 2^16 * 256 = 139776
    parameter signed [31:0] INV_3FACT = 2796288; // 1/6 * 2^16 * 256 = 2796288
    parameter signed [31:0] ONE = 16777216; // 1.0 * 2^16 * 256 = 16777216

    parameter  IDLE = 0,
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
               FINISH = 12;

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
            sin_out <= 0;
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
            
                QUADRANT: begin
                    sign_result <= 0;
                    if (deg_mod <= 90) begin
                        deg_core <= deg_mod;
                    end else if (deg_mod <= 180) begin
                        deg_core <= 180 - deg_mod;
                    end else if (deg_mod <= 270) begin
                        deg_core <= deg_mod - 180;
                        sign_result <= 1;
                    end else begin
                        deg_core <= 360 - deg_mod;
                        sign_result <= 1;
                    end
                    state <= CONVERT;
                end

                CONVERT: begin
                    x_rad <= deg_core * DEG_TO_RAD; // covert deg to rad for calculation
                    state <= X2;
                end

                X2: begin
                    x2 <= qmul(x_rad, x_rad); //x^2 = x_rad^2
                    state <= H1;
                end

                H1: begin
                    temp <= qmul(INV_7FACT, x2); //last term in the taylor expansion (with horner method). (x^2/7!)
                    state <= H2;
                end

                H2: begin
                    acc <= INV_5FACT - temp; //1/5! - (x^2/7!)
                    state <= H3;
                end

                H3: begin
                    temp <= qmul(acc, x2); //x^2 * (1/5! - (x^2/7!))
                    state <= H4;
                end

                H4: begin
                    acc <= temp - INV_3FACT; // -(1/3!) + (x^2 * (1/5! - (x^2/7!))
                    state <= H5;
                end

                H5: begin
                    temp <= qmul(acc, x2); // x^2 * (-(1/3!) + (x^2 * (1/5! - (x^2/7!)))
                    state <= H6;
                end

                H6: begin
                    acc <= ONE + temp; // 1 + (x^2 * (-(1/3!) + (x^2 * (1/5! - (x^2/7!))))
                    state <= H7;
                end

                H7: begin
                    temp <= qmul(x_rad, acc); //x_rad * result of the expansion
                    state <= FINISH;
                end

                FINISH: begin
                    sin_out <= sign_result ? -(temp >> 8) : (temp >> 8); //scale down by 256 for scaling
                    done <= 1'b1;
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
            end
            end
            
    assign abs_sin = sign_result ? -sin_out : sin_out;
    assign negative = sign_result;
                
endmodule