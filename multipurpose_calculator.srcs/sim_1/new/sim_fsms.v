`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench for Calculus Calculator (main.v)
// Tests both differentiation and integration modules
// Uses fixed-point Q4.12 format (1 = 4096)
//////////////////////////////////////////////////////////////////////////////////

module tb_main();

    // Inputs
    reg clk;
    reg rst;
    reg start;
    reg [15:0] sw;

    // Outputs
    wire [15:0] led;

    // Instantiate the main module
    main DUT (
        .clk(clk),
        .rst(rst),
        .start(start),
        .sw(sw),
        .led(led)
    );

    //------------------------------------------
    // Clock generation (100 MHz)
    //------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;   // 10ns period ? 100 MHz

    //------------------------------------------
    // Helper task for printing
    //------------------------------------------
    task print_result;
        input [31:0] val;
        begin
            $display("Raw Q4.12 = %d | Real = %f", val, $itor(val) / 4096.0);
        end
    endtask

    //------------------------------------------
    // Test sequence
    //------------------------------------------
    initial begin
        $display("\n=== Starting FPGA Calculus Simulation ===");
        rst = 1; start = 0; sw = 16'b0;
        #50;
        rst = 0;
        #50;

        //------------------------------------------
        // ? Test 1: Differentiation of f(x)=x^2 at x=2
        //------------------------------------------
        $display("\n[TEST 1] Differentiation of x^2 at x=2 (expected ? 4)");
        sw[1:0]   = 2'b01;       // op_mode = 01 ? Differentiation
        sw[7:4]   = 4'd2;        // x_in = 2
        #10 start = 1;           // start pulse
        #10 start = 0;
        #200;                    // allow FSM time to complete

        print_result(DUT.diff_res);

        //------------------------------------------
        // ? Test 2: Integration of f(x)=x^2 from a=0 to b=1
        //------------------------------------------
        $display("\n[TEST 2] Integration of x^2 from 0?1 (expected ? 0.3333)");
        sw[1:0]   = 2'b10;       // op_mode = 10 ? Integration
        sw[15:12] = 4'd1;        // b_in = 1
        sw[11:8]  = 4'd0;        // a_in = 0
        #10 start = 1;
        #10 start = 0;

        // ? Wait until FSM signals done, then give it a few cycles to settle
        wait (DUT.int_done === 1'b1);
        #100;

        print_result(DUT.int_res);

        //------------------------------------------
        // ? End simulation
        //------------------------------------------
        $display("\n=== Simulation Finished ===");
        #100;
        $stop;
    end
endmodule
