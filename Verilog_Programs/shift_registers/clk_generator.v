`timescale 1ns / 1ps

module clk_generator;
reg clk;
initial begin
clk = 0;
forever #5 clk = ~clk;
end
endmodule
