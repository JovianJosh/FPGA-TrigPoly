`timescale 1ns / 1ps

module tb_cos_taylor;
    reg clk;
    reg rst;
    reg start;
    reg [15:0] degrees;
    wire signed [31:0] cos_out;
    wire done;
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Instantiate DUT
    cos_taylor uut(
        .clk(clk),
        .rst(rst),
        .start(start),
        .degrees(degrees),
        .cos_out(cos_out),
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
        
        // ===== COSINE NEAR ZERO TEST CASES =====
        $display("=== COSINE NEAR ZERO (90° ± ?) ===");
        
        // Exactly 90 degrees
        degrees = 90; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("90   0.000000  %f  %f", $itor(cos_out)/p, $itor(cos_out)/p);
        #50;
        
        // Just below 90 degrees
        degrees = 89; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("89   0.017452  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.017452);
        #50;
        
        degrees = 88; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("88   0.034899  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.034899);
        #50;
        
        degrees = 87; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("87   0.052336  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.052336);
        #50;
        
        // Just above 90 degrees  
        degrees = 91; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("91   -0.017452  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-0.017452));
        #50;
        
        degrees = 92; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("92   -0.034899  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-0.034899));
        #50;
        
        degrees = 93; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("93   -0.052336  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-0.052336));
        #50;
        
        $display("=== COSINE NEAR ZERO (270° ± ?) ===");
        
        // Exactly 270 degrees
        degrees = 270; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("270  0.000000  %f  %f", $itor(cos_out)/p, $itor(cos_out)/p);
        #50;
        
        // Just below 270 degrees
        degrees = 269; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("269  -0.017452  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-0.017452));
        #50;
        
        degrees = 268; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("268  -0.034899  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-0.034899));
        #50;
        
        degrees = 267; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("267  -0.052336  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-0.052336));
        #50;
        
        // Just above 270 degrees
        degrees = 271; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("271  0.017452  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.017452);
        #50;
        
        degrees = 272; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("272  0.034899  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.034899);
        #50;
        
        degrees = 273; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("273  0.052336  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.052336);
        #50;
        
        $display("=== OTHER COSINE ZERO CROSSINGS ===");
        
        // Near 450 degrees (equivalent to 90°)
        degrees = 450; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("450  0.000000  %f  %f", $itor(cos_out)/p, $itor(cos_out)/p);
        #50;
        
        degrees = 449; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("449  0.017452  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.017452);
        #50;
        
        degrees = 451; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("451  -0.017452  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-0.017452));
        #50;
        
        // Near -270 degrees (equivalent to 90°)
        degrees = 16'hFE32; // -270 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-270 0.000000  %f  %f", $itor(cos_out)/p, $itor(cos_out)/p);
        #50;
        
        degrees = 16'hFE33; // -269 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-269 -0.017452  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.017452);
        #50;
        
        $display("=== REGULAR TEST CASES (for comparison) ===");
        
        // Regular test cases for comparison
        degrees = 0; start = 1; #10 start = 0; 
        @(posedge done); #10;
        $display("0    1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        degrees = 30; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("30   0.866025  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.866025);
        #50;
        
        degrees = 60; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("60   0.500000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.5);
        #50;
        
        degrees = 120; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("120  -0.500000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-0.5));
        #50;
        
        degrees = 180; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("180  -1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-1.0));
        #50;
        
        // ===== EXTREME ANGLE TEST CASES (similar to sine version) =====
        $display("");
        $display("--- EXTREME ANGLE TEST CASES ---");
        $display("Deg  Expected   Actual     Error");
        $display("---  --------   ------     -----");
        
        // 720 degrees (2 full rotations) - cos(720°) = cos(0°) = 1.0
        degrees = 720; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("720  1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        // -720 degrees - cos(-720°) = cos(0°) = 1.0
        degrees = 16'hFD30; // -720 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-720 1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        // 750 degrees (720 + 30 = 2 full rotations + 30°) - cos(750°) = cos(30°) = 0.866025
        degrees = 750; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("750  0.866025  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.866025);
        #50;
        
        // -750 degrees - cos(-750°) = cos(30°) = 0.866025
        degrees = 16'hFD12; // -750 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-750 0.866025  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.866025);
        #50;
        
        // 765 degrees (720 + 45 = 2 full rotations + 45°) - cos(765°) = cos(45°) = 0.707107
        degrees = 765; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("765  0.707107  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.707107);
        #50;
        
        // -765 degrees - cos(-765°) = cos(45°) = 0.707107
        degrees = 16'hFD03; // -765 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-765 0.707107  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.707107);
        #50;
        
        // 810 degrees (720 + 90 = 2 full rotations + 90°) - cos(810°) = cos(90°) = 0.0
        degrees = 810; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("810  0.000000  %f  %f", $itor(cos_out)/p, $itor(cos_out)/p);
        #50;
        
        // -810 degrees - cos(-810°) = cos(90°) = 0.0
        degrees = 16'hFCD6; // -810 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-810 0.000000  %f  %f", $itor(cos_out)/p, $itor(cos_out)/p);
        #50;
        
        // 900 degrees (720 + 180 = 2 full rotations + 180°) - cos(900°) = cos(180°) = -1.0
        degrees = 900; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("900  -1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-1.0));
        #50;
        
        // -900 degrees - cos(-900°) = cos(180°) = -1.0
        degrees = 16'hFC7C; // -900 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-900 -1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - (-1.0));
        #50;
        
        // 1080 degrees (3 full rotations) - cos(1080°) = cos(0°) = 1.0
        degrees = 1080; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("1080 1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        // -1080 degrees - cos(-1080°) = cos(0°) = 1.0
        degrees = 16'hFBC8; // -1080 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-10801.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        // 1125 degrees (1080 + 45 = 3 full rotations + 45°) - cos(1125°) = cos(45°) = 0.707107
        degrees = 1125; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("1125 0.707107  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.707107);
        #50;
        
        // -1125 degrees - cos(-1125°) = cos(45°) = 0.707107
        degrees = 16'hFB9B; // -1125 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-11250.707107  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 0.707107);
        #50;
        
        // 1440 degrees (4 full rotations) - cos(1440°) = cos(0°) = 1.0
        degrees = 1440; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("1440 1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        // -1440 degrees - cos(-1440°) = cos(0°) = 1.0
        degrees = 16'hFA60; // -1440 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-14401.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        // Very large positive angle (multiple of 360) - cos(3600°) = cos(0°) = 1.0
        degrees = 3600; start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("3600 1.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        // Very large negative angle (multiple of 360) - cos(-3600°) = cos(0°) = 1.0
        degrees = 16'hF1F0; // -3600 degrees
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("-36001.000000  %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        #50;
        
        degrees = 0;
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("0 1.000000 %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) - 1.0);
        
        degrees = 179;
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("180 -1.000000 %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) + 1.0);
        #50;
        
        degrees = 180;
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("180 -1.000000 %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) + 1.0);
        #50;
        
        degrees = 181;
        start = 1; #10 start = 0;
        @(posedge done); #10;
        $display("180 -1.000000 %f  %f", $itor(cos_out)/p, ($itor(cos_out)/p) + 1.0);
        #50;
        
        $finish;
    end
    
endmodule