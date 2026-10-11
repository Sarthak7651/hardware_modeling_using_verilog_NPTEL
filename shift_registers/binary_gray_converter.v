`timescale 1ns / 1ps

module binary_gray_converter
#(parameter width = 32)(
input [width-1:0]b,
output [width-1:0]g
    );
    
   assign g = b ^ ( b >> 1);
endmodule
