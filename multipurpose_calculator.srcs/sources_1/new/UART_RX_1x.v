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
    input  clk,
    input  rst,
    input  Basys_RX,
    output reg [7:0] data,
    output reg rx_done,
    output reg rx_error
);

    // 100 MHz / 115200 baud
    parameter m = 868;

    parameter IDLE = 0,
              START = 1,
              DATA = 2,
              STOP = 3;

    reg [1:0] state = IDLE;
    reg [10:0] counter = 0; //counter
    reg [2:0] bit_i = 0; //bit index
    reg [7:0] tempdata = 0; //store data before bit by bit before assigning to data output

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            counter <= 0;
            bit_i <= 0;
            data <= 0;
            rx_done <= 0;
            rx_error <= 0;
        end else begin
            rx_done <= 0;
            rx_error <= 0;

            case (state)
                IDLE: begin
                    bit_i <= 0;
                    if (!Basys_RX) begin
                        state <= START;
                        counter <= 0;
                    end
                end

                START: begin
                    if (counter == 434) begin // m/2 = 434
                        if (!Basys_RX) begin
                            state <= DATA;
                            counter <= 0;
                            bit_i <= 0;
                        end else begin
                            rx_error <= 1;
                            state <= IDLE;
                        end
                    end else begin
                        counter <= counter + 1;
                    end
                end

                DATA: begin
                    if (counter == m-1) begin
                        tempdata[bit_i] <= Basys_RX;
                        counter <= 0;

                        if (bit_i == 7)
                            state <= STOP;
                        else
                            bit_i <= bit_i + 1; //sample until 8 bits
                    end else begin
                        counter <= counter + 1;
                    end
                end

                STOP: begin
                    if (counter == m-1) begin
                        if (Basys_RX) begin
                            data <= tempdata;
                            rx_done <= 1;
                        end else begin
                            rx_error <= 1;
                        end
                        state <= IDLE;
                        counter <= 0;
                    end else begin
                        counter <= counter + 1;
                    end
                end

            endcase
        end
    end

endmodule
