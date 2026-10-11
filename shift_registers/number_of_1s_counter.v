`timescale 1ns / 1ps

module number_of_1s_counter
#(parameter width=8)(
input [width-1:0]a,
output reg [width:0] cnt
    );
    
    integer i;
    always @(*) begin
    cnt = 0;
    for(i=0;i<=8;i=i+1) begin
    if(a[i]==1'b1) cnt=cnt+1;
    end
    end
endmodule
