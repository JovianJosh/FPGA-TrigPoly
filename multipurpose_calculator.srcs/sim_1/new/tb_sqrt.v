`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 17:39:09
// Design Name: 
// Module Name: tb_sqrt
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


module tb_sqrt;
    reg clk;
    reg rst;
    reg start;
    reg signed [31:0] x;  // Q16.16 input
    wire signed [31:0] sqrt_out;  // Q16.16 output
    wire done;
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Instantiate DUT
    sqrt uut(
        .clk(clk),
        .rst(rst),
        .start(start),
        .x(x),
        .sqrt_out(sqrt_out),
        .done(done)
    );
    
    // Test variables
    real real_x, real_sqrt, expected_sqrt, actual_sqrt, error;
    integer test_count;
    
    initial begin
        clk = 0;
        rst = 1;
        start = 0;
        x = 0;
        test_count = 0;
        
        #100;
        rst = 0;
        #100;
        
        $display("Input     Expected   Actual     Error       Rel_Error");
        $display("-----     --------   ------     -----       ---------");
        
        // Test edge cases
        //test_sqrt(32'h00000000); // 0.0
        test_sqrt(32'h00010000); // 1.0
        test_sqrt(32'h00040000); // 4.0
        test_sqrt(32'h00090000); // 9.0
        
        // Test perfect squares
        test_sqrt(32'h00100000); // 16.0
        test_sqrt(32'h00190000); // 25.0
        test_sqrt(32'h00250000); // 36.0
        test_sqrt(32'h00310000); // 49.0
        test_sqrt(32'h00400000); // 64.0
        test_sqrt(32'h00510000); // 81.0
        
        // Test fractional numbers
        test_sqrt(32'h00004000); // 0.25
        test_sqrt(32'h00001000); // 0.0625
        test_sqrt(32'h00000100); // 0.00390625
        
        // Test numbers between perfect squares
        test_sqrt(32'h00020000); // 2.0
        test_sqrt(32'h00050000); // 5.0
        test_sqrt(32'h000A0000); // 10.0
        test_sqrt(32'h00120000); // 18.0
        test_sqrt(32'h00200000); // 32.0
        test_sqrt(32'h00300000); // 48.0
        
        // Test larger numbers
        test_sqrt(32'h01000000); // 256.0
        test_sqrt(32'h04000000); // 1024.0
        test_sqrt(32'h10000000); // 4096.0
        
        // Test numbers close to 1 (critical for fixed-point)
        test_sqrt(32'h0000C000); // 0.75
        test_sqrt(32'h0000E000); // 0.875
        test_sqrt(32'h0000F000); // 0.9375
        test_sqrt(32'h0000F800); // 0.96875
        test_sqrt(32'h0000FC00); // 0.984375
        test_sqrt(32'h0000FE00); // 0.9921875
        test_sqrt(32'h0000FF00); // 0.99609375
        test_sqrt(32'h0000FF80); // 0.998046875
        
        // Test numbers just above 1
        test_sqrt(32'h00010400); // 1.015625
        test_sqrt(32'h00010800); // 1.03125
        test_sqrt(32'h00011000); // 1.0625
        test_sqrt(32'h00012000); // 1.125
        test_sqrt(0);
        
        $display("\nTesting complete! %0d tests executed", test_count);
        $finish;
    end
    
    task test_sqrt;
        input signed [31:0] test_x;
        begin
            test_count = test_count + 1;
            x = test_x;
            start = 1;
            #10 start = 0;
            
            // Wait for computation to complete
            @(posedge done);
            #20; // Wait a bit after done goes high
            
            // Convert Q16.16 to real
            real_x = $itor(test_x) / 65536.0;
            
            // Calculate expected sqrt using real arithmetic
            expected_sqrt = $sqrt(real_x);
            
            // Convert actual output from Q16.16 to real
            actual_sqrt = $itor(sqrt_out) / 65536.0;
            
            error = actual_sqrt - expected_sqrt;
            
            if (expected_sqrt == 0) begin
                $display("%8.6f  %8.6f  %8.6f  %10.2e    N/A", 
                        real_x,
                        expected_sqrt,
                        actual_sqrt,
                        error);
            end else begin
                $display("%8.6f  %8.6f  %8.6f  %10.2e  %8.2f%%", 
                        real_x,
                        expected_sqrt,
                        actual_sqrt,
                        error,
                        (error / expected_sqrt) * 100.0);
            end
            
            // Wait before next test to ensure clean state
            #100;
        end
    endtask
    
endmodule
