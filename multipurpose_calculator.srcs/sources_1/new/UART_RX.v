`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.11.2025 21:11:54
// Design Name: 
// Module Name: UART_RX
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


module UART_RX(
input clk, rst, start, Basys_RX,
output reg [7:0] data,
output reg rx_done,
output reg rx_error 
    );
    
    //baud rate 115200
    //clk 100mhz
    //oversample x16
    //clock divider = clk/(baud * oversample)
    parameter clk_divider = 54;
     
    reg [1:0] state;
    reg [3:0] oversample;
    reg [15:0] baud_counter;
    
    parameter IDLE = 0,
              START = 1,
              DATA = 2,
              STOP = 3;
              
    function error_vote;
        input a,b,c;
        begin
            error_vote = (a&b)|(b&c)|(a&c);
        end
    endfunction
    
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            oversample <= 0;
            baud_counter <= 0;
            rx_done <= 0;
            rx_error <= 0;
        else begin
            
        
endmodule
