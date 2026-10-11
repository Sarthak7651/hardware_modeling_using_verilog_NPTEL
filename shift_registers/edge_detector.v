`timescale 1ns / 1ps
/*Edge detector (detect both rising and falling edges of
 an asynchronous-looking single-bit signal, synchronized
 first)*/
module edge_detector(
input clk,
input rstn,
input async_in,
output detect_pos,
output detect_neg
    );
    
    reg sync_ff1;
    reg sync_ff2;
    reg prev;
    
    always @(posedge clk or negedge rstn)
    begin
    if(!rstn) begin
    sync_ff1 <= 1'b0;
    sync_ff2 <= 1'b0;
    prev <= 1'b0;
    end else begin
    sync_ff1 <= async_in;
    sync_ff2 <= sync_ff1;
    prev <= sync_ff2;
    end 
    end
    
    assign detect_pos = sync_ff2 & !prev;
    assign detect_neg = !sync_ff2 & prev;
     
    
endmodule
