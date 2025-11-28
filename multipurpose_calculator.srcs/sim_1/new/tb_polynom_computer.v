`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.11.2025 18:10:24
// Design Name: 
// Module Name: tb_polynomial_computer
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


module tb_polynom_computer(

    );
    reg [63:0] expr = 0;
    reg signed [31:0] x;
    wire signed [31:0] res;

    polynom_computer uut(
        .raw_expr(expr),
        .x(x),
        .res(res)
    );

    initial begin
        // Expression: "3+1"
        expr = {"3","+","1","","","","",""};
        x = 32'sh00020000; // 2.0 Q16.16

        #10;
        $display("Result (Q16.16): %b", res);
        $display("Result (real): %f", $itor(res)/65536.0);
        
        // Expression: x^2
        expr = {"x","^","2","","","","",""};
        x = 32'sh00020000; // 2.0 Q16.16
        
        #10;
        $display("Result (Q16.16): %b", res);
        $display("Result (real): %f", $itor(res)/65536.0);
        
        // Expression: x^3 - x + 10
        expr = {"x","^","3","-","x","+","1","0"};
        x = 32'sb0000000000000000_0001100110011001; // 0.1 Q16.16
        
        #10;
        $display("Result (Q16.16): %b", res);
        $display("Result (real): %f", $itor(res)/65536.0);
    end

endmodule
