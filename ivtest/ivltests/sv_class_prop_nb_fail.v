// Check that a nonblocking assignment to a class property that is not
// static, or to a part of it, is reported as unsupported.

module test;
  class C;
    logic [7:0] v;
    logic [0:0] one;
    int a[2];
    real r;
    string s;
    static logic [7:0] st;
  endclass

  C c;
  logic x;

  initial begin
    c = new;
    c.v[3] <= 1'b1;
    c.v[7:0] <= 8'h01;
    c.v[0 +: 8] <= 8'h01;
    {x, c.v[7:4]} <= 5'h15;
    {x, c.v[7:0]} <= 9'h15;
    c.one[0] <= 1'b1;
    c.v <= 8'h01;
    c.a[1] <= 1;
    c.r <= 1.5;
    c.s <= "a";
    // A static property is an ordinary variable, so these are fine.
    c.st <= 8'h01;
    c.st[3:0] <= 4'h1;
  end
endmodule
