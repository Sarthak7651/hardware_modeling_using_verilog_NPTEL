`timescale 1ns / 1ps

module detect_2_power_n
#(parameter width = 4)(
input [width-1:0]a,
output reg y
    );
    
    //assign y = (a != 4'b0) && ((a & (a-1))==0);
    
    integer i;
    always @(*) begin
    y = 1'b0;
    for ( i=0;i<width;i=i+1) begin
    if ( a == ( 1 << i)) y = 1'b1;
    end
    end
endmodule
