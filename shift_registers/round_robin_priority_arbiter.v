`timescale 1ns / 1ps


module round_robin_priority_arbiter(
input clk,
input rstn,
input [3:0] req,
output reg [3:0] grant
    );
    
    reg [1:0] ptr;
    reg [1:0] next_ptr;
    
    always @(posedge clk or negedge rstn) begin
    if(!rstn) ptr <= 2'd0;
    else ptr <= next_ptr;
    end
    
    always @(*) begin
    grant = 4'b0000;
    next_ptr = ptr;
    
    case(ptr) 
         //priority 0 -> 1 -> 2 ->3
         2'd0 : begin
         if(req[0]) begin
         grant = 4'b0001;
         next_ptr = 2'd1;
         end
         
         else if (req[1]) begin
         grant = 4'b0010;
         next_ptr = 2'd2;
         end
         
         else if (req[2]) begin
         grant = 4'b0100;
         next_ptr = 2'd3;
         end
         
         else if (req[3]) begin
         grant = 4'b1000;
         next_ptr = 2'd0;
         end
         end
         
         //priority 1 -> 2 ->3 ->0
         2'd1 : begin
         if(req[1]) begin
         grant = 4'b0010;
         next_ptr = 2'd2;
         end
         
         else if (req[2]) begin
         grant = 4'b0100;
         next_ptr = 2'd3;
         end
         
         else if (req[3]) begin
         grant = 4'b1000;
         next_ptr = 2'd0;
         end
         
         else if (req[0]) begin
         grant = 4'b0001;
         next_ptr = 2'd1;
         end
         end
         
         //priority 2 ->3 ->0 -> 1
         2'd2 : begin
         if(req[2]) begin
         grant = 4'b0100;
         next_ptr = 2'd3;
         end
         
         else if (req[3]) begin
         grant = 4'b1000;
         next_ptr = 2'd0;
         end
         
         else if (req[0]) begin
         grant = 4'b0001;
         next_ptr = 2'd1;
         end
         
         else if (req[1]) begin
         grant = 4'b0010;
         next_ptr = 2'd2;
         end
         end
         
         //priority 3 ->0 -> 1 ->2
         2'd3 : begin
         if(req[3]) begin
         grant = 4'b1000;
         next_ptr = 2'd0;
         end
         
         else if (req[0]) begin
         grant = 4'b0001;
         next_ptr = 2'd1;
         end
         
         else if (req[1]) begin
         grant = 4'b0010;
         next_ptr = 2'd2;
         end
         
         else if (req[2]) begin
         grant = 4'b0100;
         next_ptr = 2'd3;
         end
         end
         
         
         endcase
         end
endmodule
