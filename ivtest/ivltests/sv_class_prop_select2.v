// Check selects of a class property that use an index from a virtual
// interface in a wait condition, and very large constant indices.

interface I;
  int idx = 1;
endinterface

module test;
  I i();

  class C;
    virtual I vif;
    logic [7:0] v;
    logic [0:7] u;
    string s;
    int woken = 0;

    task wait_bit;
      wait (v[vif.idx]);
      woken++;
    endtask

    task wait_part;
      wait (v[vif.idx +: 2] == 2'b11);
      woken++;
    endtask

    task wait_two;
      wait (u[vif.idx] && v[vif.idx]);
      woken++;
    endtask

    task wait_char;
      wait (s[vif.idx] == "b");
      woken++;
    endtask
  endclass

  C c;
  logic [7:0] v;
  bit failed = 1'b0;

  `define check(expr, val) \
    if ((expr) !== (val)) begin \
      $display("FAILED(%0d): %s, expected %h, got %h", `__LINE__, \
               `"expr`", (val), (expr)); \
      failed = 1'b1; \
    end

  initial begin
    c = new;
    c.vif = i;
    c.v = 8'b0000_1100;
    c.u = 8'b0010_0000;
    c.s = "aab";

    fork
      c.wait_bit;
      c.wait_part;
      c.wait_two;
      c.wait_char;
    join_none

    #1 `check(c.woken, 0)
    i.idx = 2;
    #1 `check(c.woken, 4)

    // These are outside the vector. Writes do nothing.
    c.v = 8'h5a;
    c.v[2147483647] = 1'b1;
    c.v[-2147483647] = 1'b1;
    c.v[2147483640 +: 2] = 2'b11;
    c.v[-2147483640 -: 2] = 2'b11;
    `check(c.v, 8'h5a)

    // An index that needs more than 32 bits. Compare with a variable,
    // because the compiler truncates it if it has a 32 bit long.
    v = 8'h5a;
    c.v[2147483648] = 1'b1;
    `check(c.v, (v[2147483648] === 1'bx ? 8'h5a : 8'h5b))
    c.v = 8'h5a;
    `check(c.v[2147483648], v[2147483648])
    `check(c.v[33'h100000000], v[33'h100000000])
    `check(c.v[2147483648 +: 2], v[2147483648 +: 2])
    `check(c.v[2147483649:2147483648], v[2147483649:2147483648])

    if (!failed) begin
      $display("PASSED");
    end
  end
endmodule
