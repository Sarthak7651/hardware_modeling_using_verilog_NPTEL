`timescale 1ns / 1ps

module reg_map_to_wire(
input wire a,b,c,
output reg f1,f2
    );
    always @(a or b or c)
    begin
//    f1=~(a&b);
//    f2=f1^c;
     f2=f1^f2;
     f1=~(a&b);
end
endmodule
