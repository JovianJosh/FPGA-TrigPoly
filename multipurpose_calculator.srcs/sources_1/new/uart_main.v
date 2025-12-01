`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2025 02:46:03
// Design Name: 
// Module Name: uart_main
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


module uart_main(
    input basys_clock,
    input rst,
    input Basys_RX,
    output reg done,
    output reg [7:0] leds = 8'b1111_1111
    );
    wire [7:0] data;
    wire receive_done;
    wire receive_error;
    UART_RX receiver_instance(
        .clk(basys_clock),
        .rst(rst),
        .Basys_RX(Basys_RX),
        .data(data),
        .rx_done(receive_done),
        .rx_error(receive_error)
    );
    
    always @ (posedge basys_clock)
    begin
        leds <= data;
        done <= receive_done;
    end
        
endmodule
