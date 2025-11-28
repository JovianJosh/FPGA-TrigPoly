`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.10.2025 20:49:49
// Design Name: 
// Module Name: button_debouncer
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


module button_debouncer(
    input clk,
    input btn_in,
    output reg btn_out
    );
    reg [7:0] counter = 0;
    reg locked = 0;
    reg btn_state = 0;
    
    always @ (posedge clk)
    begin
        if (!locked && (btn_in != btn_state)) begin
            btn_state <= btn_in;
            btn_out <= btn_in;
            locked <= 1;
            counter <= 0;
        end
        else if (locked) begin
            if (counter >= 200) begin
                locked <= 0;
            end
            else begin
                counter <= counter + 1;
            end
        end
    end
endmodule
