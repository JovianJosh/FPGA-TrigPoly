`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.11.2025 18:09:28
// Design Name: 
// Module Name: polynomial_computer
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

module polynom_computer(
    input [63:0] raw_expr, // 8 ASCII characters
    input signed [31:0] x, // Q16.16
    output reg signed [31:0] res = 0 // Q16.16
);

    function automatic [7:0] val_at_index;
        input [79:0] expression;
        input integer idx;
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
    
    function automatic signed [31:0] parse_sign; // Q16.16
        input [7:0] sign;
        input signed [31:0] x; // Q16.16
        begin
            if (sign == 43 /* + */) begin parse_sign = x; end
            else begin parse_sign = -x; end
        end 
    endfunction
    
    function automatic is_number;
        input [7:0] ascii;
        begin
            is_number = (ascii >= 48) && (ascii <= 57);
        end
    endfunction
    
    function automatic signed [31:0] qmul;
        input signed [31:0] a;
        input signed [31:0] b;
        reg signed [63:0] tmp;
        begin
            tmp = a * b;
            qmul = tmp >>> 16;
        end
    endfunction
    
    function automatic signed [31:0] qpow;
        input signed [31:0] base;
        input [3:0] n;
        reg signed [31:0] res_;
        integer j;
        begin
            res_ = 32'sh00010000; // 1 in Q16.16
            for (j = 0; j < n; j = j + 1)
                res_ = qmul(res_, base);
            qpow = res_;
        end
    endfunction
    
    function automatic signed [31:0] parse_number_backward;
        input [79:0] expression;
        input integer pos;
        integer i;
        reg signed [31:0] mul;
        reg stop;
        begin
            mul = 32'sh00010000; // 1 in Q16.16
            parse_number_backward = 0;
            stop = 0;
            for (i = 9; i >= 0; i = i - 1) begin
                if (i <= pos) begin
                    if (stop == 0 && is_number(val_at_index(expression, i))) begin
                        parse_number_backward = parse_number_backward + 
                            qmul(mul, (val_at_index(expression, i) - 48) <<< 16);
                        mul = mul * 10; 
                    end
                    else begin
                        stop = 1;
                    end
                end
            end
        end
    endfunction
    
    function automatic integer power_index;
        input [79:0] expression;
        input integer pos;
        integer i;
        reg stop;
        begin
            stop = 0;
            power_index = -1;
            for (i = 9; i >= 0; i = i - 1) begin
                if (i <= pos) begin
                    if (stop == 0 && val_at_index(expression, i) == 94 /* ^ */) begin
                        power_index = i; 
                    end
                    if (val_at_index(expression, i) == 43 || val_at_index(expression, i) == 45) begin
                        stop = 1;
                    end
                end
            end
        end
    endfunction

    wire [79:0] expression;
    integer i, j, k, m;
    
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
    
    reg [7:0] last_sign = 43;
    reg signed [31:0] last_val;
    
    always @ (*)
    begin
        res = 0;
        for (i = 0; i < 10; i = i + 1) begin
//            $display("Currently at idx %d", i);
//            $display("Value at index is %d", val_at_index(expression, i));
            if (val_at_index(expression, i) == 43 /* + */ ||
                val_at_index(expression, i) == 45 /* - */) begin
                if (i >= 1) begin
//                    $display("i is greater than 1");
//                    $display("val at index i - 1 is %d", val_at_index(expression, i - 1));
                    if (val_at_index(expression, i - 1) == 120 /* x */) begin
//                        $display("x detected");
                        j = i - 2;
                        if (j < 0) begin
                            res = res + parse_sign(last_sign, x);
                        end
                        else begin
                            if (is_number(val_at_index(expression, j))) begin
//                                $display("number before x is detected");
                                res = res + parse_sign(
                                    last_sign,
                                    qmul(parse_number_backward(expression, j), x) 
                                );
                            end
                            else begin
                                res = res + parse_sign(last_sign, x);
                            end
                        end
                    end
                    else if (is_number(val_at_index(expression, i - 1))) begin
                        last_val = parse_number_backward(expression, i - 1);
//                        $display("number is detected: %f", $itor(last_val)/65536.0);
                        j = power_index(expression, i - 1);
                        if (j == -1) begin
                            res = res + parse_sign(last_sign, last_val);
                        end
                        else begin
//                            $display("power before the number is detected");
                            k = j - 1;
                            if (k < 0) begin
                                res = res + parse_sign(last_sign, last_val);
                            end
                            else if (val_at_index(expression, k) == 120 /* x */) begin
//                                $display("x before power is detected");
                                m = k - 1;
                                if (m < 0) begin
                                    res = res + parse_sign(last_sign, qpow(x, last_val >>> 16));
//                                    $display("add %f to res", $itor(parse_sign(last_sign, qpow(x, last_val >>> 16)))/65536.0);
                                end
                                else if (is_number(val_at_index(expression, m))) begin
//                                    $display("number before x is detected");
                                    res = res + parse_sign(last_sign, 
                                        qmul(parse_number_backward(expression, m), qpow(x, last_val >>> 16)));
                                end
                                else begin
//                                    $display("add %f to res", $itor(parse_sign(last_sign, qpow(x, last_val >>> 16)))/65536.0);
                                    res = res + parse_sign(last_sign, qpow(x, last_val >>> 16));
                                end
                            end
                            else if (is_number(val_at_index(expression, k))) begin
//                                $display("number before number is detected");
                                res = res + parse_sign(last_sign, qpow(
                                    parse_number_backward(expression, k),
                                    last_val >>> 16
                                ));
                            end
                            else begin
                                res = res + parse_sign(last_sign, last_val);
                            end
                        end
                    end
                end
                last_sign = val_at_index(expression, i);
//                $display("Res = %f", $itor(res)/65536.0);
            end
        end
//        $display("Parse sign");
//        $display("%b", parse_sign(43, 32'sh00010000));
//        $display("%b", parse_sign(45, 32'sh00010000));
//        $display("Parse Number Backward");
//        $display("%f", $itor(parse_number_backward({"+","3","+","1","2","3","","","","+"}, 5))/65536.0);
//        $display("%f", $itor(parse_number_backward({"+","3","+","1","2","3","","","","+"}, 1))/65536.0);
//        $display("%f", $itor(parse_number_backward({"x","^","2","","","","","","",""}, 2))/65536.0);
//        $display("Power index test");
//        $display("%d", power_index({"+","3","^","1","2","3","","","",""}, 5));
//        $display("Power test");
//        $display("%f", $itor(qpow(2 << 16, 3))/65536.0);
//        $display("%f", $itor(qpow(3 << 16, 3))/65536.0);
//        $display("%f", $itor(qpow(58982, 2))/65536.0);
    end
    
endmodule
