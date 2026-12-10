`timescale 1ns / 1ps

module mux_4_to1(
input [3:0]i,
input [1:0]sel,
output reg  y
    );
    //assign y = i[sel];
    always @(*)
    begin
    case(sel)
    2'b00 : y=i[0];
    2'b01 : y=i[1];
    2'b10 : y=i[2];
    2'b11 : y=i[3];
    default : y=i[0];
    endcase
    end
    
    /*always @(*)
    begin
    if(sel == 2'b00) 
    y=i[0];
    else if ( sel == 2'b01)
    y=i[1];
    else if ( sel == 2'b10)
    y=i[2];
    else y=i[3];
    end*/

endmodule
