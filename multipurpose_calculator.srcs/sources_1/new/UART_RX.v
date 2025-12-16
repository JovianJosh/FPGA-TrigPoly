module UART_RX_16x(
input clk, rst, Basys_RX, 
output reg [7:0] data,
output reg rx_done,
output reg rx_error
    );
    
    //baud rate 115200
    //clk 100mhz
    //oversample x16
    //clock divider = clk/(baud * oversample) = 54
    //m = (clock divider/2) - 1 = 26
    wire baud_clk;
    clock_divider baud_clk_module(clk, 26, baud_clk);
    
    parameter IDLE = 0,
              START = 1,
              DATA = 2,
              STOP = 3;
   
    reg [1:0] state = IDLE;
    reg [3:0] oversample = 0;
    reg [2:0] data_count = 0;
    
    reg sample6, sample7, sample8, sample9, sample10;
                  
    function reg majority_vote;
        input a,b,c,d,e;
        reg [2:0] sum;
        begin
            sum = a + b + c + d + e;
            majority_vote = (sum >= 3);
        end
    endfunction
    
    always @(posedge baud_clk) begin
        if (rst) begin
            state <= IDLE;
            oversample <= 0;
            data_count <= 0;
            rx_done <= 0;
            rx_error <= 0;
        end
        else begin
    rx_done <= 0;
	case(state)
		IDLE: begin
		    rx_error <= 0;
			if (Basys_RX == 0) begin // Detecting falling edge
				state <= START;
				oversample <= 0;
				data_count <= 0;
			end
		end
		START: begin 
		    if (oversample == 0) begin
		        sample6 <= 0;
                sample7 <= 0;
                sample8 <= 0;
                sample9 <= 0;
                sample10 <= 0;
            end
			oversample <= oversample + 1;
			if (oversample == 6) sample6 <= Basys_RX;
			if (oversample == 7) sample7 <= Basys_RX;
            if (oversample == 8) sample8 <= Basys_RX;
            if (oversample == 9) sample9 <= Basys_RX;
            if (oversample == 10) sample10 <= Basys_RX;
			if (oversample == 15) begin
				if (!majority_vote(sample6, sample7, sample8, sample9, sample10)) begin
					oversample <= 0;
					state <= DATA;
				end
				else begin
					oversample <= 0;
					rx_error <= 1;
					state <= IDLE;
				end
			end
		end
		
		DATA: begin
		    if (oversample == 0) begin
		        sample6 <= 0;
		        sample7 <= 0;
		        sample8 <= 0;
		        sample9 <= 0;
		        sample10 <= 0;
		    end
		    
            oversample <= oversample + 1;
            if (oversample == 6) sample6 <= Basys_RX;
		    if (oversample == 7) sample7 <= Basys_RX;
            if (oversample == 8) sample8 <= Basys_RX;
            if (oversample == 9) sample9 <= Basys_RX;
            if (oversample == 10) sample10 <= Basys_RX;
			if (oversample == 15) begin
				data[data_count] <= majority_vote(sample6, sample7, sample8, sample9, sample10);
				oversample <= 0;
				if (data_count == 7) begin
					state <= STOP;
				end
				else begin
                    data_count <= data_count + 1;
                    state <= DATA;
			    end
			end
		end
		STOP: begin
		    if (oversample == 0) begin
		        sample6 <= 0;
                sample7 <= 0;
                sample8 <= 0;
                sample9 <= 0;
                sample10 <= 0;
            end
			oversample <= oversample + 1;
			if (oversample == 6) sample6 <= Basys_RX;
		    if (oversample == 7) sample7 <= Basys_RX;
            if (oversample == 8) sample8 <= Basys_RX;
            if (oversample == 9) sample9 <= Basys_RX;
            if (oversample == 10) sample10 <= Basys_RX;
			if (oversample == 15) begin
				if (majority_vote(sample6, sample7, sample8, sample9, sample10)) begin
					oversample <= 0;
					rx_done <= 1;
				end
				else rx_error <= 1;
				state <= IDLE;
			end
		end
		default: state <= IDLE;
	endcase			
        end
        end
        
endmodule
