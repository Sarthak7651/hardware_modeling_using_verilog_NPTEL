`timescale 1ns / 1ps

module gray_binary_converter
#(parameter width = 4)(
input [width-1:0]g,
output [width-1:0]b
    );
    
    /*integer i;
    always @(*) begin
    b[width-1] = g[width-1];//for MSB handle b[3]=g[3]
    
    //this is why i start from 2nd bit
    for (i=width-2;i>=0;i=i-1)begin
    b[i]= b[i+1] ^ g[i];
    end
    end*/
    
    genvar i;
    assign b[width-1]=g[width-1];
    
    generate 
    for ( i = width-2; i>=0; i = i-1) begin
    assign b[i] = b[i+1]^g[i];
    end
    endgenerate
endmodule
