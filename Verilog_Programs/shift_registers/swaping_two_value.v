`timescale 1ns / 1ps

module swaping_two_value;
reg [3:0] a,b;
//reg [3:0] temp;

/*initial
begin
a=4'd5;
b=4'd10;
$display("value before swap a:%0d and b:%0d",a,b);

temp=a;
a=b;
b=temp;
$display("value after swap a:%0d and b:%0d",a,b);
*/

//without using "temp" register

initial
begin
a=4'd5;
b=4'd10;
$display("value before swap a:%0d and b:%0d",a,b);

a=a^b;
b=a^b;
a=a^b;
$display("value after swap a:%0d and b:%0d",a,b);

end 
endmodule
