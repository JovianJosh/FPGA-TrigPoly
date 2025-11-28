`timescale 1ns/1ps

module tb_sin_taylor;
    reg clk;
    reg rst;
    reg start;
    reg [15:0] degrees;
    wire signed [31:0] sin_out;
    wire done;
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Instantiate DUT
    sin_taylor uut(
        .clk(clk),
        .rst(rst),
        .start(start),
        .degrees(degrees),
        .sin_out(sin_out),
        .done(done)
    );
    
    parameter p = 65536.0;
    
    initial begin
        clk = 0;
        rst = 1;
        start = 0;
        degrees = 0;
        
        #100 rst = 0;
        #100;
        
        $display("Deg  Expected   Actual     Error");
        $display("---  --------   ------     -----");
        
        // Test 0 degrees
        degrees = 0; start = 1; #10 start = 0; 
        @(posedge done); #10;
        $display("0    0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // Test 30 degrees
        degrees = 30; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("30   0.500000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.5);
        #50;
        
        // Test 45 degrees
        degrees = 45; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("45   0.707107  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.707107);
        #50;
        
        // Test 60 degrees
        degrees = 60; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("60   0.866025  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.866025);
        #50;
        
        // Test 90 degrees
        degrees = 90; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("90   1.000000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 1.0);
        #50;
        
        // Test 120 degrees
        degrees = 120; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("120  0.866025  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.866025);
        #50;
        
        // Test 135 degrees
        degrees = 135; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("135  0.707107  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.707107);
        #50;
        
        // Test 150 degrees
        degrees = 150; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("150  0.500000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.5);
        #50;
        
        // Test 180 degrees
        degrees = 180; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("180  0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // --- ADDED TEST CASES ---
        
        // Angles over 180
        degrees = 210; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("210  -0.500000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-0.5));
        #50;
        
        degrees = 225; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("225  -0.707107  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-0.707107));
        #50;
        
        degrees = 270; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("270  -1.000000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-1.0));
        #50;
        
        // Angles over 360
        degrees = 390; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("390  0.500000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.5);
        #50;
        
        degrees = 450; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("450  1.000000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 1.0);
        #50;
        
        // Negative angles
        degrees = 16'hFFD3; // -45 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-45  -0.707107  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-0.707107));
        #50;
        
        degrees = 16'hFF38; // -200 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-200  0.342020  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.342020);
        #50;
        
        // Random angles
        degrees = 23; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("23   0.390731  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.390731);
        #50;
        
        degrees = 167; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("167  0.224951  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.224951);
        #50;
        
        degrees = 289; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("289  -0.945519  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-0.945519));
        #50;
        
        // --- NEW TEST CASES: ANGLES ? 720° AND THEIR NEGATIVES ---
        $display("");
        $display("--- EXTREME ANGLE TEST CASES ---");
        $display("Deg  Expected   Actual     Error");
        $display("---  --------   ------     -----");
        
        // 720 degrees (2 full rotations)
        degrees = 720; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("720  0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // -720 degrees
        degrees = 16'hFD30; // -720 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-720 0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // 750 degrees (720 + 30 = 2 full rotations + 30°)
        degrees = 750; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("750  0.500000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.5);
        #50;
        
        // -750 degrees
        degrees = 16'hFD12; // -750 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-750 -0.500000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-0.5));
        #50;
        
        // 765 degrees (720 + 45 = 2 full rotations + 45°)
        degrees = 765; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("765  0.707107  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.707107);
        #50;
        
        // -765 degrees
        degrees = 16'hFD03; // -765 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-765 -0.707107  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-0.707107));
        #50;
        
        // 810 degrees (720 + 90 = 2 full rotations + 90°)
        degrees = 810; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("810  1.000000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 1.0);
        #50;
        
        // -810 degrees
        degrees = 16'hFCD6; // -810 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-810 -1.000000  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-1.0));
        #50;
        
        // 900 degrees (720 + 180 = 2 full rotations + 180°)
        degrees = 900; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("900  0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // -900 degrees
        degrees = 16'hFC7C; // -900 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-900 0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // 1080 degrees (3 full rotations)
        degrees = 1080; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("1080 0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // -1080 degrees
        degrees = 16'hFBC8; // -1080 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-10800.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // 1125 degrees (1080 + 45 = 3 full rotations + 45°)
        degrees = 1125; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("1125 0.707107  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - 0.707107);
        #50;
        
        // -1125 degrees
        degrees = 16'hFB9B; // -1125 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-1125-0.707107  %f  %f", $itor(sin_out)/p, ($itor(sin_out)/p) - (-0.707107));
        #50;
        
        // 1440 degrees (4 full rotations)
        degrees = 1440; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("1440 0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // -1440 degrees
        degrees = 16'hFA60; // -1440 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-14400.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // Very large positive angle (multiple of 360)
        degrees = 3600; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("3600 0.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        // Very large negative angle (multiple of 360)
        degrees = 16'hF1F0; // -3600 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-3600.000000  %f  %f", $itor(sin_out)/p, $itor(sin_out)/p);
        #50;
        
        $finish;
    end
    
endmodule