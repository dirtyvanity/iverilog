// Check that the index of a class property select can be a call to a constant
// function where a constant is needed, and an element of a queue or a dynamic
// array where it is not.
module test;

  class C;
    logic [1:0][3:0] m;
    logic [7:0] v;
  endclass

  C c;
  int q[$];
  int d[];
  bit failed = 1'b0;

  // The compound assignment is to a variable that has no value yet.
  function int one();
    int i;
    i += 1;
    return i;
  endfunction

  function automatic int low(input int n);
    logic [7:0] t;
    t = 8'h00;
    for (int i = 0; i < n; i++) t[i] = 1'b1;
    return t;
  endfunction

`define check(val, exp) \
  if ((val) !== (exp)) begin \
    $display("FAILED(%0d): got %b, expected %b", `__LINE__, val, exp); \
    failed = 1'b1; \
  end

  initial begin
    c = new;
    q.push_back(2);
    q.push_back(5);
    d = new[2];
    d[0] = 1;
    d[1] = 6;

    c.m = 8'h5a;
    `check(c.m[one()][3], 1'b0)
    `check(c.m[one()][2], 1'b1)
    `check(c.m[one() - 1][3], 1'b1)
    `check(c.m[low(1):0], 8'h5a)
    c.m[one()][3] = 1'b1;
    `check(c.m, 8'hda)
    c.m[low(1)][1:0] = 2'b11;
    `check(c.m, 8'hfa)
    c.v = 8'h00;
    c.v[low(2):one()] = 3'b101;
    `check(c.v, 8'h0a)
    c.v[4 +: low(2)] = 3'b111;
    `check(c.v, 8'h7a)

    c.m = 8'h00;
    c.m[1][q[0]] = 1'b1;
    `check(c.m, 8'h40)
    c.m[0][d[0]] = 1'b1;
    `check(c.m, 8'h42)
    c.m[d[0]] = 4'h9;
    `check(c.m, 8'h92)
    `check(c.m[1][q[0]], 1'b0)
    `check(c.m[1][d[0] + 2], 1'b1)
    c.v = 8'h00;
    c.v[q[$]] = 1'b1;
    `check(c.v, 8'h20)
    c.v[d[1] -: 2] = 2'b10;
    `check(c.v, 8'h40)
    c.v[q[0] +: 3] = 3'b101;
    `check(c.v, 8'h54)
    `check(c.v[q[0] +: 3], 3'b101)

    if (!failed) $display("PASSED");
  end

endmodule
