`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2025 02:06:39
// Design Name: 
// Module Name: sqrt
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


module sqrt(
    input clk, rst, start,
    input signed [31:0] x,  // Q16.16 input
    output reg signed [31:0] sqrt_out = 0,
    output reg done = 0
);
    
    parameter idle = 0,
              computing = 1, 
              computing2 = 2, 
              computing3 = 3, 
              finish = 4;
              
    reg [2:0] state = idle;
    reg [4:0] iteration;
    reg [31:0] low, high, mid;
    reg [31:0] x_reg;
    reg [63:0] mid_squared;
    
    function automatic signed [31:0] qmul;
        input signed [31:0] a;
        input signed [31:0] b;
        reg signed [63:0] p;
        reg signed [63:0] rounded;
        begin
            p = a * b;
            rounded = p + (1 << 15);
            qmul = rounded[47:16];
        end
    endfunction
    
    always@(posedge clk) begin
        if (rst) begin
            state <= idle;
            done <= 0;
            sqrt_out <= 0;
        end else begin
            case(state)
                idle: begin
                    done <= 0;
                    if (start) begin
                        x_reg <= x;     
                        if (x == 0) begin
                            x_reg <= 0;
                            state <= finish;
                        end else begin
                            low <= 0;
                            high <= 1 << 24;
                            iteration <= 0;
                            state <= computing;
                        end
                    end
                end
                
                computing: begin
                    mid <= (low + high) >> 1;
                    state <= computing2;
                end
                
                computing2: begin
                    mid_squared <= qmul(mid, mid);
                    state <= computing3;
                end    
                
                computing3: begin
                    if (mid_squared <= x_reg) begin
                        low <= mid;
                    end else begin
                        high <= mid;
                    end
                    
                    if (iteration == 16) begin
                        state <= finish;
                    end else begin
                        iteration <= iteration + 1;
                        state <= computing;
                    end
                end
                
                finish: begin
                    sqrt_out <= (x_reg == 0) ? 0 : low;
                    done <= 1;
                    state <= idle;
                end
            endcase
            end
            end
endmodule
