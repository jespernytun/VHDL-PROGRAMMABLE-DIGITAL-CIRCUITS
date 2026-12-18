module top(input CLK, input RST, output [7:0] QB);
  Pipeline u(.CLK(CLK), .RST(RST), .QB(QB));
endmodule
