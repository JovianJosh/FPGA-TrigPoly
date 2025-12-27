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
    output Basys_TX,
    output reg done,
    output reg [9:2] leds
);

    reg rx_sync1, rx_sync2;
    always @(posedge basys_clock) begin
        if (rst) begin
            rx_sync1 <= 1;
            rx_sync2 <= 1;
        end else begin
            rx_sync1 <= Basys_RX;
            rx_sync2 <= rx_sync1;
        end
    end
    
    wire Basys_RX_sync = rx_sync2;
    wire [7:0] rx_data;
    wire rx_done;
    wire rx_error;
    
    UART_RX receiver(
        .clk(basys_clock),
        .rst(rst),
        .Basys_RX(Basys_RX_sync),
        .data(rx_data),
        .rx_done(rx_done),
        .rx_error(rx_error)
    );
    
    reg tx_start;
    reg [7:0] tx_data;
    wire tx_busy;
    
    UART_TX transmitter(
        .clk(basys_clock),
        .rst(rst),
        .start(tx_start),
        .data(tx_data),
        .busy(tx_busy),
        .Basys_TX(Basys_TX)
    );
    
    
    always @(posedge basys_clock) begin
        if (rst) begin
            tx_start <= 0;
            tx_data <= 0;
            done <= 0;
        end else begin
            tx_start <= 0;
            
            if (rx_done && !tx_busy) begin
                tx_data <= rx_data;
                tx_start <= 1;
            end
            done <= rx_done;
        end
     end
     
     always @(posedge basys_clock) begin
        if (rst) begin
            leds <= 8'b00000000;
        end else begin
            if (rx_done) begin
                leds[9:2] <= rx_data;
            end
        end
    end
        
endmodule
