module piso(
  input [3:0]parallelin,
  output serialout,
  input clk,
  input rst,
  input load);
  
  reg [3:0] q;
  
  always @(posedge clk or posedge rst) begin
    if(rst)
      q <= 4'b0000;
    else if (load)
      q <= parallelin;
    else 
      q <= {1'b0,q[3:1]};
    end
  end
  
  assign serialout = q[0];
endmodule
  
