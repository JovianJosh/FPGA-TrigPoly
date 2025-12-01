module UART_RX(
input clk, rst, start, Basys_RX, 
output reg [7:0] data,
output reg rx_done,
output reg rx_error
    );
    
    //baud rate 115200
    //clk 100mhz
    //oversample x16
    //clock divider = clk/(baud * oversample) = 54
    wire baud_clk;
    clock_divider baud_clk_module(clk, 54, baud_clk);
    
    parameter IDLE = 0,
              START = 1,
              DATA = 2,
              STOP = 3,
              FINISH = 4;
   
    reg [1:0] state = FINISH;
    reg [3:0] oversample = 0;
    reg [15:0] samples = 0;
    reg [15:0] baud_counter = 0;
    reg [2:0] data_count = 0;
              
    function majority_vote;
        input a,b,c;
        begin
            majority_vote = (a&b)|(b&c)|(a&c);
        end
    endfunction
    
    always @(posedge baud_clk) begin
        if (rst) begin
            state <= IDLE;
            oversample <= 0;
            baud_counter <= 0;
            rx_done <= 0;
            rx_error <= 0;
        end
        else begin
	case(state)
		IDLE: begin
			if (Basys_RX == 0) begin // Detecting falling edge
				state <= START;
				samples[oversample] <= Basys_RX;
				oversample <= 1;
			end
		end
		START: begin 
			oversample <= oversample + 1;
			if (oversample == 16) begin
				if (!majority_vote(samples[7], samples[8], samples[9])) begin
					oversample <= 0;
					state <= DATA;
				end
				else begin
					oversample <= 0;
					rx_error <= 1;
					state <= IDLE;
				end
			end
			else begin
				if (oversample == 7 || oversample == 8 || oversample == 9)
				begin
                    samples[oversample] <= Basys_RX;
                end
			end
		end
		DATA: begin
            oversample <= oversample + 1;
			if (oversample == 16) begin
				data[data_count] <= majority_vote(samples[7], samples[8], samples[9]);
				data_count <= data_count + 1;
				oversample <= 0;
				if (data_count == 7) begin
					state <= STOP;
				end
				else begin
				state <= DATA;
			end
			end
			else begin
				if (oversample == 7 || oversample == 8 || oversample == 9)
				begin
                    samples[oversample] <= Basys_RX;
                    state <= DATA;
                end
			end
		end
		STOP: begin
			oversample <= oversample + 1;
			if (oversample == 16) begin
				if (majority_vote(samples[7], samples[8], samples[9])) begin
					oversample <= 0;
					rx_done <= 1;
				end
				else rx_error <= 1;
				state <= FINISH;
			end
			else begin
				if (oversample == 7 || oversample == 8 || oversample == 9)
				begin
                    samples[oversample] <= Basys_RX;
                end
			end
		end
		FINISH:
			if (!rx_error) begin
				rx_done <= 1;
			end
		default: state <= FINISH;
	endcase			
        end
        end
        
endmodule
