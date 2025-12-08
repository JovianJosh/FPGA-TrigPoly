`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.12.2025 18:12:54
// Design Name: 
// Module Name: polynom_computer_fsm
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


module polynom_computer_fsm(
    input basys_clock,
    input rst,
    input start,
    input [63:0] raw_expr, // 8 ASCII characters
    input signed [31:0] x, // Q16.16
    output reg signed [31:0] res = 0, // Q16.16
    output reg done
    );
    
    parameter START = 0,
              IDLE = 1,
              SIGN_PARSER = 2,
              COEFFICIENT_PARSER = 3,
              X_PARSER = 4,
              POWER_PARSER = 5,
              POWER_VAL_PARSER = 6,
              COMPUTE = 7,
              FINISH = 8;
    
    function is_number;
        input [7:0] ascii;
        begin
            is_number = (ascii >= 48) && (ascii <= 57);
        end
    endfunction
    
    function is_x;
        input [7:0] ascii;
        begin
            is_x = (ascii == 120);
        end
    endfunction
    
    function is_power;
        input [7:0] ascii;
        begin
            is_power = (ascii == 94);
        end
    endfunction
    
    function signed [31:0] qmul;
        input signed [31:0] a;
        input signed [31:0] b;
        reg signed [63:0] tmp;
        begin
            tmp = a * b;
            qmul = tmp >>> 16;
        end
    endfunction
    
    function [7:0] val_at_index;
        input [79:0] expression;
        input [3:0] idx;
        begin
            case (idx)
                0: val_at_index = expression[79:72];
                1: val_at_index = expression[71:64];
                2: val_at_index = expression[63:56];
                3: val_at_index = expression[55:48];
                4: val_at_index = expression[47:40];
                5: val_at_index = expression[39:32];
                6: val_at_index = expression[31:24];
                7: val_at_index = expression[23:16];
                8: val_at_index = expression[15:8];
                9: val_at_index = expression[7:0];
            endcase
        end
    endfunction
    
    wire [79:0] expression;
    assign expression[79:72] = 43;
    assign expression[71:64] = (raw_expr[63:56] == 0) ? 43 : raw_expr[63:56];
    assign expression[63:56] = (raw_expr[55:48] == 0) ? 43 : raw_expr[55:48];
    assign expression[55:48] = (raw_expr[47:40] == 0) ? 43 : raw_expr[47:40];
    assign expression[47:40] = (raw_expr[39:32] == 0) ? 43 : raw_expr[39:32];
    assign expression[39:32] = (raw_expr[31:24] == 0) ? 43 : raw_expr[31:24];
    assign expression[31:24] = (raw_expr[23:16] == 0) ? 43 : raw_expr[23:16];
    assign expression[23:16] = (raw_expr[15:8] == 0) ? 43 : raw_expr[15:8];
    assign expression[15:8] = (raw_expr[7:0] == 0) ? 43 : raw_expr[7:0];
    assign expression[7:0] = 43;
    
    reg [3:0] state = IDLE;
    reg [3:0] idx = 0;
    reg [7:0] sign = 43;
    reg signed [31:0] coef_val = 0; // Q16.16
    reg [31:0] power_val = 0; // Q32.0
    reg signed [31:0] term = 0; // Q16.16
    reg signed [31:0] acc = 0; // Q16.16
    reg involving_x = 0;
    
    always @ (posedge basys_clock) 
    begin
        if (rst) begin
            state <= START;
            idx <= 0;
            done <= 0;
            acc <= 0;
            sign <= 43;
            coef_val <= 0;
            power_val <= 0;
            term <= 0;
            involving_x <= 0;
        end
        else begin
            case(state)
                START: begin
                    idx <= 0;
                    done <= 0;
                    acc <= 0;
                    if (start) begin
                        state <= IDLE;
                    end
                end
                IDLE: begin
                    sign <= 43;
                    coef_val <= 0;
                    power_val <= 0;
                    term <= 0;
                    involving_x <= 0;
                    state <= SIGN_PARSER;
                end
                SIGN_PARSER: begin
                    if (sign == 43 /* + */ && val_at_index(expression, idx) == 45 /* - */) begin
                        sign <= 45; /* - */
                    end
                    if (sign == 45 /* - */ && val_at_index(expression, idx) == 45 /* - */) begin
                        sign <= 43; /* + */
                    end
                    if (idx == 9) begin
                        state <= FINISH;
                    end
                    else begin
                        idx <= idx + 1;
                        // Only go to other switch if detecting number or x
                        if (is_number(val_at_index(expression, idx + 1))) begin
                            state <= COEFFICIENT_PARSER;
                        end
                        if (is_x(val_at_index(expression, idx + 1))) begin
                            coef_val <= 65536; // one in Q16.16
                            state <= X_PARSER;
                        end
                    end
                end
                COEFFICIENT_PARSER: begin
                    idx <= idx + 1;
                    if (is_number(val_at_index(expression, idx))) begin
                        coef_val <= coef_val * 10 + ((val_at_index(expression, idx) - 48) << 16);
                    end
                    if (val_at_index(expression, idx + 1) == 43 || 
                        val_at_index(expression, idx + 1) == 45) begin
                        involving_x <= 0;
                        power_val <= 1;
                        state <= COMPUTE;
                    end
                    if (is_x(val_at_index(expression, idx + 1))) begin
                        state <= X_PARSER;
                    end
                    if (is_power(val_at_index(expression, idx + 1))) begin
                        involving_x <= 0;
                        state <= POWER_PARSER;
                    end
                end
                X_PARSER: begin
                    involving_x <= 1;
                    idx <= idx + 1;
                    if (val_at_index(expression, idx + 1) == 43 ||
                        val_at_index(expression, idx + 1) == 45) begin
                        power_val <= 1;
                        state <= COMPUTE;
                    end
                    if (is_power(val_at_index(expression, idx + 1))) begin
                        state <= POWER_PARSER;
                    end
                end
                POWER_PARSER: begin
                    idx <= idx + 1;
                    if (is_number(val_at_index(expression, idx + 1))) begin
                        state <= POWER_VAL_PARSER;
                    end
                end
                POWER_VAL_PARSER: begin
                    idx <= idx + 1;
                    if (is_number(val_at_index(expression, idx))) begin
                        power_val <= power_val * 10 + (val_at_index(expression, idx) - 48);
                    end
                    if (val_at_index(expression, idx + 1) == 43 || 
                        val_at_index(expression, idx + 1) == 45) begin
                        state <= COMPUTE;
                    end
                end
                COMPUTE: begin
//                    $display("Coefficient value: %f", $itor(coef_val)/65536.0);
//                    $display("Power val: %f", power_val);
                    if (involving_x) begin
                        if (power_val == 0) begin
                            if (sign == 43) begin acc <= acc + qmul(term, coef_val); end
                            if (sign == 45) begin acc <= acc - qmul(term, coef_val); end
                            state <= IDLE;
                        end
                        else begin
                            term <= (term == 0) ? x : qmul(term, x);
                            power_val <= power_val - 1;
                        end
                    end
                    else begin
                        if (power_val == 0) begin
                            if (sign == 43) begin acc <= acc + term; end
                            if (sign == 45) begin acc <= acc - term; end
                            state <= IDLE;
                        end
                        else begin
                            term <= (term == 0) ? coef_val : qmul(term, coef_val);
                            power_val <= power_val - 1;
                        end
                    end
                end
                FINISH: begin
                    res <= acc;
                    done <= 1;
                    state <= START;
                end
                default: state <= START;
            endcase
        end
    end
    
endmodule
