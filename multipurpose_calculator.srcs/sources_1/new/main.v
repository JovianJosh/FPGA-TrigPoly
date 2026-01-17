`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.10.2025 21:15:19
// Design Name: 
// Module Name: main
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

module main(
    input basys_clock,
    input rst,
    input btnU,
    input btnD,
    input btnC,
    input btnL,
    input btnR,
    input Basys_RX,
    output Basys_TX,
    output [7:0] JA,
    output [7:0] JB,
    output [7:0] leds
    );
    
    // Sync RX 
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
        end else begin
            tx_start <= 0;
            
            if (rx_done && !tx_busy) begin
                tx_data <= rx_data;
                tx_start <= 1;
            end
        end
     end
    
    display_main display_instance(
        .basys_clock(basys_clock),
        .btnU(btnU),
        .btnD(btnD),
        .btnC(btnC),
        .btnL(btnL),
        .btnR(btnR),
        .uart_message(rx_data),
        .JA(JA),
        .JB(JB),
        .leds(leds),
        .uart_done(rx_done)
    );
    
endmodule
