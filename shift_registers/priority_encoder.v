`timescale 1ns / 1ps

module priority_encoder(
input [3:0]i,
input v,
output reg [1:0]y
    );
    
    always @(*)
    begin
    if(v) begin
    casez(i)
    4'b1???:  y = 2'b11;  // i[3] priority
    4'b01??:  y = 2'b10;  // i[2]
    4'b001?:  y = 2'b01;  // i[1]
    4'b0001:  y = 2'b00;  // i[0]
    default:  y = 2'b00;
    endcase
    end
    else y=2'bxx;
    end
endmodule
