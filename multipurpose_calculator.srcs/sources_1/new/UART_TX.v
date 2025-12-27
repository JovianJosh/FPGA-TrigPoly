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
              DATA = 1;
              
    reg [1:0] state = IDLE;
    reg [10:0] counter = 0;
    reg [3:0] bit_i = 0; //bit index
    reg [9:0] tempdata;
    
    always@(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            counter <= 0;
            bit_i <= 0;
            busy <= 0;
            Basys_TX <= 0;
        end else
                    
            case (state)
                IDLE: begin
                    if (start) begin
                        busy <= 1;
                        bit_i <= 0;
                        tempdata <= {1'b0, data, 1'b1}; //8N1 dataframe
                        state <= DATA;
                    end
                end
                
                DATA: begin
                    if (counter == m-1) begin
                        counter <= 0;
                        if (bit_i == 9) begin
                            busy <= 0;
                            state <= IDLE;
                        end else begin
                            Basys_TX <= tempdata[bit_i];
                            bit_i <= bit_i + 1;
                        end
                    end else begin
                        counter <= counter + 1;
                    end
                end
                
                endcase
                end        
                        
endmodule


