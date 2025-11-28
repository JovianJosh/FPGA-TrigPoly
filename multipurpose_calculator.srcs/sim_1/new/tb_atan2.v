`timescale 1ns / 1ps

module tb_atan2_taylor;
    reg clk;
    reg rst;
    reg start;
    reg signed [31:0] x;  // Q16.16
    reg signed [31:0] y;  // Q16.16
    wire signed [31:0] angle;  // Q16.16 output
    wire abs_angle;
    wire negative;
    wire undefined;
    wire done;
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Instantiate DUT
    atan2_taylor uut(
        .clk(clk),
        .rst(rst),
        .start(start),
        .x(x),
        .y(y),
        .angle(angle),
        .abs_angle(abs_angle),
        .negative(negative),
        .undefined(undefined),
        .done(done)
    );
    
    // Test variables
    real real_x, real_y, expected_deg, actual_deg, error_deg;
    real signed_actual_deg;
    
    initial begin
        clk = 0;
        rst = 1;
        start = 0;
        x = 0;
        y = 0;
        
        #100 rst = 0;
        #100;
        
        $display("====================================================================");
        $display("atan2(y, x) Test Bench");
        $display("====================================================================");
        $display("X        Y        Expected(deg)  Actual(deg)   Undef  Error(deg)");
        $display("-------- -------- -------------  -----------   -----  ----------");
        
        // ===== QUADRANT I TESTS (x>0, y>0) =====
        $display("--- QUADRANT I (x>0, y>0) ---");
        // 45 degrees line
        test_atan2(32'h00010000, 32'h00010000); // (1.0, 1.0) -> 45 
        test_atan2(32'h00008000, 32'h00008000); // (0.5, 0.5) -> 45 
        test_atan2(32'h00020000, 32'h00010000); // (2.0, 1.0) -> ~26.565 
        test_atan2(32'h00010000, 32'h00020000); // (1.0, 2.0) -> ~63.435 
        
        // Reasonable angles
        test_atan2(32'h00010000, 32'h00004000); // (1.0, 0.25) -> ~14.036 
        test_atan2(32'h00010000, 32'h00001000); // (1.0, 0.0625) -> ~3.576 
        test_atan2(32'h00004000, 32'h00010000); // (0.25, 1.0) -> ~75.964 
        
        // ===== QUADRANT II TESTS (x<0, y>0) =====
        $display("--- QUADRANT II (x<0, y>0) ---");
        test_atan2(32'hFFFF0000, 32'h00010000); // (-1.0, 1.0) -> 135 
        test_atan2(32'hFFFF8000, 32'h00008000); // (-0.5, 0.5) -> 135 
        test_atan2(32'hFFFF0000, 32'h00008000); // (-1.0, 0.5) -> ~153.435 
        test_atan2(32'hFFFF8000, 32'h00010000); // (-0.5, 1.0) -> ~116.565 
        test_atan2(32'hFFFFC000, 32'h00008000); // (-0.75, 0.5) -> ~146.310 
        
        // ===== QUADRANT III TESTS (x<0, y<0) =====
        $display("--- QUADRANT III (x<0, y<0) ---");
        test_atan2(32'hFFFF0000, 32'hFFFF0000); // (-1.0, -1.0) -> -135 
        test_atan2(32'hFFFF8000, 32'hFFFF8000); // (-0.5, -0.5) -> -135 
        test_atan2(32'hFFFF0000, 32'hFFFF8000); // (-1.0, -0.5) -> ~-153.435 
        test_atan2(32'hFFFF8000, 32'hFFFF0000); // (-0.5, -1.0) -> ~-116.565 
        test_atan2(32'hFFFFC000, 32'hFFFF8000); // (-0.75, -0.5) -> ~-146.310 
        
        // ===== QUADRANT IV TESTS (x>0, y<0) =====
        $display("--- QUADRANT IV (x>0, y<0) ---");
        test_atan2(32'h00010000, 32'hFFFF0000); // (1.0, -1.0) -> -45 
        test_atan2(32'h00008000, 32'hFFFF8000); // (0.5, -0.5) -> -45 
        test_atan2(32'h00010000, 32'hFFFF8000); // (1.0, -0.5) -> ~-26.565 
        test_atan2(32'h00008000, 32'hFFFF0000); // (0.5, -1.0) -> ~-63.435 
        test_atan2(32'h0000C000, 32'hFFFF8000); // (0.75, -0.5) -> ~-33.690 
        
        // ===== AXIS TESTS =====
        $display("--- AXIS TESTS ---");
        // Positive x-axis
        test_atan2(32'h00010000, 32'h00000000); // (1.0, 0.0) -> 0 
        test_atan2(32'h00008000, 32'h00000000); // (0.5, 0.0) -> 0 
        
        // Positive y-axis
        test_atan2(32'h00000000, 32'h00010000); // (0.0, 1.0) -> 90 
        test_atan2(32'h00000000, 32'h00008000); // (0.0, 0.5) -> 90 
        
        // Negative x-axis
        test_atan2(32'hFFFF0000, 32'h00000000); // (-1.0, 0.0) -> 180 
        test_atan2(32'hFFFF8000, 32'h00000000); // (-0.5, 0.0) -> 180 
        
        // Negative y-axis
        test_atan2(32'h00000000, 32'hFFFF0000); // (0.0, -1.0) -> -90 
        test_atan2(32'h00000000, 32'hFFFF8000); // (0.0, -0.5) -> -90 
        
        // ===== SPECIAL CASES =====
        $display("--- SPECIAL CASES ---");
        // Origin (0,0) - should be undefined
        test_atan2(32'h00000000, 32'h00000000); // (0.0, 0.0) -> undefined
        
        // Reasonable small values (not too small)
        test_atan2(32'h00001000, 32'h00001000); // (0.0625, 0.0625) -> 45 
        test_atan2(32'h00001000, 32'h00010000); // (0.0625, 1.0) -> ~86.42 
        test_atan2(32'h00010000, 32'h00001000); // (1.0, 0.0625) -> ~3.576 
        
        // Common ratios
        test_atan2(32'h00040000, 32'h00020000); // (4.0, 2.0) -> ~26.565 
        test_atan2(32'h00020000, 32'h00040000); // (2.0, 4.0) -> ~63.435 
        test_atan2(32'h00030000, 32'h00010000); // (3.0, 1.0) -> ~18.435 
        
        // ===== EDGE CASES =====
        $display("--- EDGE CASES ---");
        // Near 90 degrees (but not too close)
        test_atan2(32'h00002000, 32'h00010000); // (0.125, 1.0) -> ~82.875 
        test_atan2(32'h00004000, 32'h00010000); // (0.25, 1.0) -> ~75.964 
        
        // Near 0 degrees (but not too close)
        test_atan2(32'h00010000, 32'h00002000); // (1.0, 0.125) -> ~7.125 
        test_atan2(32'h00010000, 32'h00004000); // (1.0, 0.25) -> ~14.036 
        
        // Common angles
        test_atan2(32'h0000B505, 32'h00010000); // (~0.707, 1.0) -> ~54.736 
        test_atan2(32'h00010000, 32'h0000B505); // (1.0, ~0.707) -> ~35.264 
        
        $display("\nTesting complete!");
        $finish;
    end
    
    task test_atan2;
        input signed [31:0] test_x;
        input signed [31:0] test_y;
        begin
            x = test_x;
            y = test_y;
            start = 1; 
            #10 start = 0;
            
            wait(done == 1); 
            #10;
            
            // Convert Q16.16 to real
            real_x = $itor(test_x) / 65536.0;
            real_y = $itor(test_y) / 65536.0;
            
            // Calculate expected atan2 in DEGREES
            expected_deg = $atan2(real_y, real_x) * (180.0 / 3.141592653589793);
            
            // Handle undefined case
            if (undefined) begin
                $display("%f  %f  UNDEFINED    UNDEFINED    YES   -", 
                        real_x, real_y);
            end else begin
                // Convert actual output from Q16.16 to real
                actual_deg = $itor(angle) / 65536.0;
                error_deg = actual_deg - expected_deg;
                
                $display("%f  %f  %f  %f  NO   %e", 
                        real_x, 
                        real_y,
                        expected_deg, 
                        actual_deg,
                        error_deg);
            end
            
            #50;
        end
    endtask
    
endmodule