// Check that a nonblocking assignment to part of a class property is
// reported as unsupported.

module test;
  class C;
    logic [7:0] v;
  endclass

  C c;
  logic x;

  initial begin
    c = new;
    c.v[3] <= 1'b1;
    {x, c.v[7:4]} <= 5'h15;
  end
endmodule
