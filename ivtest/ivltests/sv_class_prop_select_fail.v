// Check that selects of a class property that are not supported, or not
// valid, are reported as errors, and the same for a plain variable.

module test;
  class C;
    logic [7:0] v;
    logic [3:0][7:0] a;
    logic [1:0][3:0][7:0] t;
  endclass

  C c;
  logic [7:0] v;
  logic [3:0][7:0] a;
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
    // The width of an indexed part select must be positive, and not huge.
    c.v[1 +: -1] = 21;
    c.v[k -: -2] = 21;
    y = c.v[1 +: -1];
    y = $signed(c.v[k +: 0]);
    c.v[0 +: 3000000000] = 21;
    y = c.v[0 +: 3000000000];
    c.v[2147483647:0] = 21;
    // The same selects of a variable.
    a[k +: 2] = 16'h1234;
    y = a[k -: 2];
    a[k][3:0] = 4'h1;
    a[k][0 +: 2] = 2'h1;
    v[1][1:0] = 2'h1;
    v[1 +: -1] = 21;
    y = v[k +: -1];
    v[0 +: 3000000000] = 21;
    v[2147483647:0] = 21;
  end
endmodule
