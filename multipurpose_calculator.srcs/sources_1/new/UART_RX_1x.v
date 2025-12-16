`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2025 00:02:19
// Design Name: 
// Module Name: UART_RX_1x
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
    input clk, rst, Basys_RX, 
    output reg [7:0] data,
    output reg rx_done,
    output reg rx_error
);
    
    wire baud_clk;
    clock_divider baud_clk_module(clk, 433, baud_clk);  //m = 433 for 1x sampling
    
    parameter IDLE = 0,
              START = 1,
              DATA = 2,
              STOP = 3;
   
    reg [1:0] state = IDLE;
    reg [3:0] bit_counter = 0;
    
    always @(posedge baud_clk) begin
        if (rst) begin
            state <= IDLE;
            bit_counter <= 0;
            rx_done <= 0;
            rx_error <= 0;
        end
        else begin
            rx_done <= 0;
            
            case(state)
                IDLE: begin
                    rx_error <= 0;
                    if (Basys_RX == 0) begin
                        state <= START;
                        bit_counter <= 0;
                    end
                end
                
                START: begin 
                    if (Basys_RX == 0) begin
                        state <= DATA;
                    end else begin
                        rx_error <= 1;
                        state <= IDLE;
                    end
                end
                
                DATA: begin
                    case(bit_counter)
                        0: data[0] <= Basys_RX;
                        1: data[1] <= Basys_RX;
                        2: data[2] <= Basys_RX;
                        3: data[3] <= Basys_RX;
                        4: data[4] <= Basys_RX;
                        5: data[5] <= Basys_RX;
                        6: data[6] <= Basys_RX;
                        7: data[7] <= Basys_RX;
                    endcase
                    
                    bit_counter <= bit_counter + 1;
                    if (bit_counter == 7) begin
                        state <= STOP;
                    end
                end
                
                STOP: begin
                    if (Basys_RX == 1) begin
                        rx_done <= 1;
                    end else begin
                        rx_error <= 1;
                    end
                    state <= IDLE;
                end
                
                default: state <= IDLE;
            endcase
        end
    end
        
endmodule
