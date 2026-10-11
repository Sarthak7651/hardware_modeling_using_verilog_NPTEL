`timescale 1ns / 1ns
module example(
    input a,b,c,d,e,f,
    output y
);
wire t1,t2,t3;
nand #1 g1 (t1,a,b);
and #2 g2 (t2,c,~b,d);
nor #1 g3 (t3,e,f);
nand #4 g4(y,t1,t2,t3);
endmodule