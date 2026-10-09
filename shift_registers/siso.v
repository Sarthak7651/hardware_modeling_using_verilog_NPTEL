module siso(
  input serialin,
  output serialout,
  input clk,
  input rst);
  
  reg [3:0] q;
  
  always @(posedge clk or posedge rst) begin
    if(rst)
      q <= 4'b0000;
    else begin
      q <= {serialin,q[3:1]};
    end
  end
  
  assign serialout = q[0];
endmodule
  
