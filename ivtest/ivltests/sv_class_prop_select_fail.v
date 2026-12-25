// Check that selects of a class property that are not supported, or not
// valid, are reported as errors.

module test;
  class C;
    logic [7:0] v;
    logic [3:0][7:0] a;
    logic [1:0][3:0][7:0] t;
  endclass

  C c;
  logic x;
  logic [15:0] y;
  int k;

  initial begin
    c = new;
    k = 1;
    // An indexed part select of sub-arrays with a variable base.
    c.a[k +: 2] = 16'h1234;
    c.a[k -: 2] = 16'h1234;
    c.t[k +: 1] = 32'h12345678;
    c.t[0][k +: 2] = 16'h1234;
    c.a[k +: 2] += 16'h1;
    c.a[k +: 2]++;
    {x, c.a[k +: 2]} = 17'h1234;
    y = c.a[k +: 2];
    y = c.a[k -: 2];
    // An index that is not the last one must be constant.
    c.a[k][3:0] = 4'h1;
    c.a[k][0 +: 2] = 2'h1;
    // Too many indices.
    c.v[1][1:0] = 2'h1;
    c.a[1][2][0 +: 2] = 2'h1;
  end
endmodule
