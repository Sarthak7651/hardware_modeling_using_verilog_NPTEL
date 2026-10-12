module single_port_ram(
  input [9:0] addr,
  input clk,rd,wr,cs,
  inout [7:0] data);
  
  reg [7:0] mem [1023:0];
  reg [7:0] d_out;
  
  assign data = (cs && rd) ? d_out : 8'hz;
  
  always @(posedge clk)
    if(cs && wr && !rd) 
      mem[addr] = data;
  
  always @(posedge clk)
    if(cs && !wr && rd)
      d_out = mem[addr];
  
endmodule
