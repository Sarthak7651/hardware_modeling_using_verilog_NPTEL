module pipeline_alu(
  input clk,
  input rst,
  input [3:0]a,b,
  input [2:0] alu_sel,
  output reg [3:0]alu_out);
  
  
  reg [3:0]a_reg,b_reg;
  reg [2:0] sel_reg;
  
  //stage 1 : input register
  always @(posedge clk or posedge rst) begin
    if(rst) begin
      a_reg <= 4'b0000;
      b_reg <= 4'b0000;
      sel_reg <= 3'b000;
    end
    else begin
      a_reg <= a;
      b_reg <= b;
      sel_reg <= alu_sel;
    end
  end
  
  //alu operation and output register
  always @(posedge clk or posedge rst) begin
    if(rst) alu_out <= 4'b0000;
    else begin
      case(sel_reg)
      3'b000 : alu_out <= ~a;
      3'b001 : alu_out <= a&b;
      3'b010 : alu_out <= a|b;
      3'b011 : alu_out <= a^b;
      3'b100 : alu_out <= a+b;
      3'b101 : alu_out <= a-b;
      3'b110 : alu_out <= a << 1;
      3'b111 : alu_out <= a >> 1;
      default : alu_out <=  4'b0000;
    endcase
  end
end
  
endmodule      

module tb_alu;
  
  reg clk;
  reg rst;
  reg [3:0]a,b;
  reg [2:0] alu_sel;
  wire [3:0] alu_out;
  
  pipeline_alu dut (.clk(clk),.rst(rst),.a(a),.b(b),.alu_sel(alu_sel),.alu_out(alu_out));
  
  initial begin
    clk=0;
    forever #5 clk=~clk;
  end
  
  initial begin
    rst=1;
    a=4'b0000;
    b=4'b0000;
    alu_sel=3'b000;
    
    
    $monitor("time = %0.3f , clk=%0b , rst=%0b , a=%4b , b=%4b , alu_sel=%3b , alu_out=%3b",$realtime,clk,rst,a,b,alu_sel,alu_out);    
    
    
    #12 rst=0;
    
    @(posedge clk)
    a=4'b1010; b=4'b0110; alu_sel=3'b000;
    
    @(posedge clk)
    alu_sel = 3'b001;
    
    @(posedge clk)
    alu_sel = 3'b010;
    
    @(posedge clk)
    alu_sel = 3'b011;
    
    @(posedge clk)
    alu_sel = 3'b100;
    
    @(posedge clk)
    alu_sel = 3'b101;
    
    @(posedge clk)
    alu_sel = 3'b110;
    
    @(posedge clk)
    alu_sel = 3'b111;
    
    repeat(2) @(posedge clk)
      $finish;
  end
    
endmodule

