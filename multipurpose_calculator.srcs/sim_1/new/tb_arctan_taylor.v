`timescale 1ns / 1ps

module tb_arctan_taylor;
    reg clk;
    reg rst;
    reg start;
    reg signed [31:0] x;  // Q16.16 input
    wire signed [31:0] abs_angle;  // Q16.16 output (absolute value in degrees)
    wire negative;                 // Sign indicator
    wire done;
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Instantiate DUT
    arctan_taylor uut(
        .clk(clk),
        .rst(rst),
        .start(start),
        .x(x),
        .abs_angle(abs_angle),
        .negative(negative),
        .done(done)
    );
    
    // Test variables
    real real_x, expected_deg, actual_deg, error_deg;
    real signed_actual_deg;
    
    initial begin
        clk = 0;
        rst = 1;
        start = 0;
        x = 0;
        
        #100 rst = 0;
        #100;
        
        $display("Input      Expected(deg)  Actual(deg)    Sign    Error(deg)");
        $display("-----      -------------  -----------    ----    ----------");
        
        // Test x = 0 (edge case)
        test_arctan(32'h00000000); // 0.0
        
        // Test small values (0.01 to 0.09)
        test_arctan(32'h0000028F); // 0.01 in Q16.16
        test_arctan(32'h0000051E); // 0.02
        test_arctan(32'h000007AE); // 0.03
        test_arctan(32'h00000A3D); // 0.04
        test_arctan(32'h00000CCC); // 0.05
        test_arctan(32'h00000F5C); // 0.06
        test_arctan(32'h000011EB); // 0.07
        test_arctan(32'h0000147A); // 0.08
        test_arctan(32'h0000170A); // 0.09
        
        // Test medium values (0.1 to 0.9)
        test_arctan(32'h00001999); // 0.1 in Q16.16
        test_arctan(32'h00003333); // 0.2 in Q16.16
        test_arctan(32'h00004CCD); // 0.3 in Q16.16
        test_arctan(32'h00006666); // 0.4 in Q16.16
        test_arctan(32'h00008000); // 0.5 in Q16.16
        test_arctan(32'h0000999A); // 0.6 in Q16.16
        test_arctan(32'h0000B333); // 0.7 in Q16.16
        test_arctan(32'h0000CCCD); // 0.8 in Q16.16
        test_arctan(32'h0000E666); // 0.9 in Q16.16
        
        // Test fine granularity near 1.0
        test_arctan(32'h0000F000); // 0.9375
        test_arctan(32'h0000F400); // 0.953125
        test_arctan(32'h0000F800); // 0.96875
        test_arctan(32'h0000FC00); // 0.984375
        test_arctan(32'h0000FE00); // 0.9921875
        test_arctan(32'h0000FF00); // 0.99609375
        test_arctan(32'h0000FF80); // 0.998046875
        test_arctan(32'h0000FFC0); // 0.9990234375
        test_arctan(32'h0000FFE0); // 0.99951171875
        test_arctan(32'h0000FFF0); // 0.999755859375
        test_arctan(32'h0000FFF8); // 0.9998779296875
        test_arctan(32'h0000FFFC); // 0.99993896484375
        test_arctan(32'h0000FFFE); // 0.999969482421875
        test_arctan(32'h0000FFFF); // 0.9999847412109375
        test_arctan(32'h00010000); // 1.0 in Q16.16
        
        // ===== NEW: TEST VALUES ABOVE 1.0 =====
        $display("");
        $display("--- VALUES ABOVE 1.0 ---");
        
        // Test values just above 1.0
        test_arctan(32'h00010001); // 1.000015
        test_arctan(32'h00010080); // 1.003906
        test_arctan(32'h00010100); // 1.007812
        test_arctan(32'h00010200); // 1.015625
        test_arctan(32'h00010400); // 1.03125
        test_arctan(32'h00010800); // 1.0625
        test_arctan(32'h00011000); // 1.125
        test_arctan(32'h00012000); // 1.25
        test_arctan(32'h00014000); // 1.5
        test_arctan(32'h00018000); // 2.0
        test_arctan(32'h00020000); // 4.0
        test_arctan(32'h00040000); // 8.0
        test_arctan(32'h00080000); // 16.0
        test_arctan(32'h00100000); // 32.0
        test_arctan(32'h00200000); // 64.0
        test_arctan(32'h00400000); // 128.0
        test_arctan(32'h00800000); // 256.0
        test_arctan(32'h01000000); // 512.0
        test_arctan(32'h02000000); // 1024.0
        test_arctan(32'h04000000); // 2048.0
        
        // Test very large values
        test_arctan(32'h08000000); // 4096.0
        test_arctan(32'h10000000); // 8192.0
        test_arctan(32'h20000000); // 16384.0
        test_arctan(32'h40000000); // 32768.0
        test_arctan(32'h7FFFFFFF); // ~32767.999985
        
        // ===== NEW: TEST NEGATIVE VALUES ABOVE 1.0 =====
        $display("");
        $display("--- NEGATIVE VALUES ABOVE 1.0 ---");
        
        test_arctan(32'hFFFF8000); // -2.0
        test_arctan(32'hFFFF0000); // -1.0
        test_arctan(32'hFFFE0000); // -4.0
        test_arctan(32'hFFFC0000); // -8.0
        test_arctan(32'hFFF80000); // -16.0
        test_arctan(32'hFFF00000); // -32.0
        test_arctan(32'hFFE00000); // -64.0
        test_arctan(32'hFFC00000); // -128.0
        test_arctan(32'hFF800000); // -256.0
        test_arctan(32'hFF000000); // -512.0
        test_arctan(32'hFE000000); // -1024.0
        test_arctan(32'hFC000000); // -2048.0
        test_arctan(32'hF8000000); // -4096.0
        test_arctan(32'hF0000000); // -8192.0
        test_arctan(32'hE0000000); // -16384.0
        test_arctan(32'hC0000000); // -32768.0
        test_arctan(32'h80000000); // ~-32768.0
        
        // Test negative values in the same range as original
        test_arctan(32'hFFFF0000); // -1.0
        test_arctan(32'hFFFF8000); // -0.5
        test_arctan(32'hFFFFD70A); // ~-0.41
        test_arctan(32'hFFFFE666); // -0.1
        test_arctan(32'hFFFFFD71); // ~-0.01
        
        // ===== NEW: TEST EDGE CASES =====
        $display("");
        $display("--- EDGE CASES ---");
        
        // Test values very close to 1.0 from above and below
        test_arctan(32'h0000FFFF); // 0.9999847 (just below 1.0)
        test_arctan(32'h00010000); // 1.0 (exactly)
        test_arctan(32'h00010001); // 1.000015 (just above 1.0)
        
        // Test the transition point
        test_arctan(32'h0000FFFE); // 0.999969
        test_arctan(32'h0000FFFF); // 0.999984
        test_arctan(32'h00010000); // 1.000000
        test_arctan(32'h00010001); // 1.000015
        test_arctan(32'h00010002); // 1.000030
        
        $display("\nTesting complete!");
        $finish;
    end
    
    task test_arctan;
        input signed [31:0] test_x;
        begin
            x = test_x;
            start = 1; 
            #10 start = 0;
            
            wait(done == 1); 
            #10;
            
            // Convert Q16.16 to real
            real_x = $itor(test_x) / 65536.0;
            
            // Calculate expected arctan in DEGREES
            expected_deg = $atan(real_x) * (180.0 / 3.141592653589793);
            
            // Convert actual output from Q16.16 to real and apply sign
            // Use angle output (main result) and apply the sign from negative signal
            actual_deg = $itor(uut.angle) / 65536.0;
            signed_actual_deg = uut.negative ? -actual_deg : actual_deg;
            
            error_deg = signed_actual_deg - expected_deg;
            
            $display("%f  %f  %f  %s  %e", 
                    real_x, 
                    expected_deg, 
                    signed_actual_deg,
                    uut.negative ? "NEG" : "POS",
                    error_deg);
            
            #50;
        end
    endtask
    
endmodule