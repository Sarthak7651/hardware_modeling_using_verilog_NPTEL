`timescale 1ns / 1ps

module Tff_async_rst(
input clk,
input rst,
input Tin,
output reg Qn
    );
    
    always @(posedge clk or posedge rst)
    begin
    if(rst) Qn <= 1'b0;
    else Qn <= Tin ^ Qn;
    end
endmodule
