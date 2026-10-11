`timescale 1ns / 1ps

module D_latch_async_rst(
input Din,
input en,
input rst,
output reg Qn
    );
    
    always @(*)
    begin
    if(rst)Qn<=1'b0;
    else if (en) Qn<=Din;
    end
    
endmodule
