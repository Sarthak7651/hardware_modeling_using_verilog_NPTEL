`timescale 1ns / 1ps

module tristate_buffer(
input a,en,
output y
    );
    
    /*
    always @(*) begin
    if(en) y=a;
    else y=1'bz
    end
    */
    //assign y=en?a:1'bz;
    
    //bufif (output,input,control)
    bufif1(y,a,en);
endmodule
