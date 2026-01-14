`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.11.2025 21:12:18
// Design Name: 
// Module Name: UART_TX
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

module UART_TX(
    input clk,
    input rst,
    input start,
    input [7:0] data,
    output reg busy,
    output reg Basys_TX
);
    
    parameter m = 868; // 100mhz / 115200 = 868;
    
    parameter IDLE = 0,
              START = 1,
              DATA = 2,
              STOP = 3;
              
    reg [1:0] state = IDLE;
    reg [10:0] counter = 0;
    reg [3:0] bit_i = 0;
    reg [7:0] tx_data;
    
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            counter <= 0;
            bit_i <= 0;
            busy <= 0;
            Basys_TX <= 1'b1;
        end else begin
            case (state)
                IDLE: begin
                    Basys_TX <= 1'b1;
                    busy <= 0;
                    if (start) begin
                        busy <= 1;
                        tx_data <= data;
                        counter <= 0;
                        bit_i <= 0;
                        state <= START;
                    end
                end
                
                START: begin
                    Basys_TX <= 1'b0;
                    if (counter == m-1) begin
                        counter <= 0;
                        state <= DATA;
                    end else begin
                        counter <= counter + 1;
                    end
                end
                
                DATA: begin
                    Basys_TX <= tx_data[bit_i];
                    if (counter == m-1) begin
                        counter <= 0;
                        if (bit_i == 7) begin
                            bit_i <= 0;
                            state <= STOP;
                        end else begin
                            bit_i <= bit_i + 1;
                        end
                    end else begin
                        counter <= counter + 1;
                    end
                end
                
                STOP: begin
                    Basys_TX <= 1'b1;
                    if (counter == m-1) begin
                        counter <= 0;
                        state <= IDLE;
                    end else begin
                        counter <= counter + 1;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end
    
endmodule


