`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.10.2025 21:16:29
// Design Name: 
// Module Name: clock_divider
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


module clock_divider(
    input basys_clock,
    input [31:0] m,
    output reg clk = 0
    );
    
    reg [31:0] count = 0;
    always @ (posedge basys_clock)
    begin
        count <= (count == m) ? 0 : count + 1;
        clk <= (count == 0) ? ~clk : clk;
    end
endmodule
