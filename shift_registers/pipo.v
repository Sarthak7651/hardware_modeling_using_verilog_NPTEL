module pipo(
  input [3:0]parallelin,
  output reg [3:0]parallelout,
  input clk,
  input rst);
  
  //reg [3:0] q;
  
  always @(posedge clk or posedge rst) begin
    if(rst)
      parallelout <= 4'b0000;
    else begin
      parallelout <= parallelin;
    end
  end
  
  //assign parallelout = q;
endmodule
  
