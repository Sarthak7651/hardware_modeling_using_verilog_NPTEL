`timescale 1ns / 1ps

module bcd_load_up_down(
input clk,rst,load,up_down,
input [3:0] din,
output reg [3:0] cnt
    );
    
    always @(posedge clk or posedge rst)
    begin
    if(rst) 
    cnt <= 4'b0000;
    
    else if (load)
    cnt <= din;
    
    else if (up_down) begin
    //up counting
    if(cnt == 4'd9)
    cnt <= 4'b0000;
    else cnt <= cnt+1'b1;
    end
    
    else begin
    //down counting
    if(cnt == 4'd0)
    cnt <= 4'd9;
    else cnt <= cnt-1'b1;
    end
    
    end
endmodule
