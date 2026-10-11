`timescale 1ns / 1ps

module synchronous_FIFO 
#(parameter  WIDTH = 8,
  parameter DEPTH = 16)(
  input clk,
  input rstn,
  
  input wr_en,
  input [WIDTH-1:0] wr_data,
  
  input rd_en,
  output reg [WIDTH-1:0] rd_data,
  
  output full,
  output empty);
  
  localparam ADDR_WIDTH = $clog2(DEPTH);
  
  reg [WIDTH-1:0] mem [0:DEPTH-1];
  
  reg [ADDR_WIDTH:0] wr_ptr;
  reg [ADDR_WIDTH:0] rd_ptr;
  
  assign empty = (wr_ptr == rd_ptr);
  
  assign full = (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]) &&
                (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]);
                
 always @(posedge clk) begin
 if(!rstn) begin
 wr_ptr <= 0;
 rd_ptr <= 0;
 rd_data <= 0;
 end else begin
 
 //write operation
 if(wr_en && !full) begin
 mem[wr_ptr[ADDR_WIDTH-1:0]] <= wr_data;
 wr_ptr <= wr_ptr + 1'b1;
 end
 
//read operation
if(rd_en && !empty) begin
rd_data <= mem[rd_ptr[ADDR_WIDTH-1:0]];
rd_ptr <= rd_ptr + 1'b1;
end
end
end
endmodule
