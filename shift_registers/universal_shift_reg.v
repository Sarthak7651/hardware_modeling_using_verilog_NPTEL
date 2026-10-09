module universal_shfit_reg (
input clk,
input rst,
input [1:0] mode,
input serial_left,
input serial_right,
  input [3:0] parallelin,
output reg [3:0] q);
  
  
  always @(posedge clk or posedge rst) begin
    if(rst) begin
      q <= 4'b0000;
    end else begin
      case(mode) 
        2'b00 : q <= q; //hold
        2'b01 : q <= {q[2:0],serial_left};
        2'b10 : q <= {serial_right,q[3:1]};
        2'b11 : q <= parallelin;
      endcase
    end
  end
endmodule
