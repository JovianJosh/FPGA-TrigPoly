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
    reg basys_clock = 0;
    reg rst = 1;
    reg start;
    reg [63:0] raw_expr = 0;
    reg signed [31:0] x = 0;

    wire signed [31:0] res;
    wire done;

    polynom_computer_fsm uut(
        .basys_clock(basys_clock),
        .rst(rst),
        .start(start),
        .raw_expr(raw_expr),
        .x(x),
        .res(res),
        .done(done)
    );
    
    always #5 basys_clock = ~basys_clock;

    initial begin
        $display("=== Polynomial FSM Testbench Start ===");
        rst = 1;
        start = 0;
        #100; rst = 0; #100;
        
        // Expression: "3+1"
        raw_expr = {"3","+","1","","","","",""};
        x = 32'sh00020000; // 2.0 Q16.16
        start = 1; #10; start = 0;
        @(posedge done); #10;
        $display("3+1");
        $display("Result (Q16.16): %b", res);
        $display("Result (real): %f", $itor(res)/65536.0);
        
        // Expression: "1+12"
        raw_expr = {"1","+","1","2","","","",""};
        x = 32'sh00020000; // 2.0 Q16.16
        start = 1; #10; start = 0;
        @(posedge done); #10;
        $display("1+12");
        $display("Result (Q16.16): %b", res);
        $display("Result (real): %f", $itor(res)/65536.0);
        
        // Expression: x^2
        raw_expr = {"x","^","2","","","","",""};
        x = 32'sh00020000; // 2.0 Q16.16
        start = 1; #10; start = 0;
        @(posedge done); #10;
        $display("x^2, x=2");
        $display("Result (Q16.16): %b", res);
        $display("Result (real): %f", $itor(res)/65536.0);
        
        // Expression: x^3 - x + 10
        raw_expr = {"x","^","3","-","x","+","1","0"};
        x = 32'sb0000000000000000_0001100110011001; // 0.1 Q16.16
        start = 1; #10; start = 0;
        @(posedge done); #10;
        $display("x^3-x+10, x=0.1");
        $display("Result (Q16.16): %b", res);
        $display("Result (real): %f", $itor(res)/65536.0);
        
        // Expression: 3x-5^3
        raw_expr = {"3","x","-","5","^","3","",""};
        x = 32'sh00020000; // 2.0 Q16.16
        start = 1; #10; start = 0;
        @(posedge done); #10;
        $display("3x-5^3, x=2");
        $display("Result (Q16.16): %b", res);
        $display("Result (real): %f", $itor(res)/65536.0);
    end

endmodule
