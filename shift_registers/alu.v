module alu(
  input [3:0]a,b,
  input [2:0] alu_sel,
  output reg [3:0]alu_out,
  output zero);
  
  always @(*) begin
    case(alu_sel)
      3'b000 : alu_out = ~a;
      3'b001 : alu_out = a&b;
      3'b010 : alu_out = a|b;
      3'b011 : alu_out = a^b;
      3'b100 : alu_out = a+b;
      3'b101 : alu_out = a-b;
      3'b110 : alu_out = a << 1;
      3'b111 : alu_out = a >> 1;
      default : alu_out =  8'b0000;
    endcase
  end
  
  assign zero = (alu_out == 8'b0000);
endmodule      
