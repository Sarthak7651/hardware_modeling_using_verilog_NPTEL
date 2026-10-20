module signle_ram
  #(parameter width=8,
    parameter depth=1024,
    parameter addr_width = $clog2(depth))
  (
    input clk,
    
    input wr_en,
    input rd_en,
    
    input [addr_width-1:0] addr,
    input [width-1:0] wr_data,
   
    output reg [width-1:0] rd_data);
  
  reg [width-1:0] mem [0:depth-1];
  
  always @(posedge clk) begin
    if(wr_en) begin
      mem[addr] <= wr_data;
    end
    
    if(rd_en) begin
      rd_data <= mem[addr];
    end
    
  end
endmodule
    
