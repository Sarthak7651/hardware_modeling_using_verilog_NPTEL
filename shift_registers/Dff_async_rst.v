`timescale 1ns / 1ps

module Dff_async_rst(
input clk,
input din,
input rst,
output reg Qn
    );
    
    always @(posedge clk or posedge rst)
    begin
    if(rst) Qn <= 1'b0;
    else Qn <= din;
    end
     
endmodule
