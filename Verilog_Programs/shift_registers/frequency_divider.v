`timescale 1ns / 1ps

module frequency_divider(
input clk_input,
input rstn,
output reg clk_output
    );
    
parameter clk_div=2;
reg [2:0] cnt;

always @(posedge clk_input or negedge rstn) begin
if(!rstn) begin
clk_output <= 1'b0;
cnt <= 3'b000;
end else begin
if (cnt == (clk_div/2)-1) begin
clk_output <= ~clk_output;
cnt <= 0;
end else begin
cnt <= cnt + 1'b1;
end
end
end 
endmodule
