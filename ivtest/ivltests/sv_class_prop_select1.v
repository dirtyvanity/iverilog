// Bit, part and indexed part selects of vector class properties. Every
// property is written and read in the same way as a plain variable of the
// same type, and the two are compared.

module test;

  typedef struct packed {
    logic [3:0] hi;
    logic [7:0] lo;
  } pair_t;

  class Base;
    bit [15:0] v;
  endclass

  class C extends Base;
    logic [15:0]     l;
    logic [11:4]     o;
    logic [0:7]      u;
    logic [-1:-8]    n;
    logic [1:0][3:0] m;
    int              i;
    byte             b;
    pair_t           s;
    static bit [7:0] st;
    Base             nest;

    function new;
      nest = new;
    endfunction

    // The name of the property alone, as in the body of a method.
    function void put(int idx, bit [3:0] val);
      l[idx +: 4] = val;
    endfunction

    function logic [3:0] get(int idx);
      return l[idx +: 4];
    endfunction

    function logic get_self();
      return l[l[1:0]];
    endfunction
  endclass

  C c;
  Base nest;

  bit [15:0]       v;
  logic [15:0]     l;
  logic [11:4]     o;
  logic [0:7]      u;
  logic [-1:-8]    n;
  logic [1:0][3:0] m;
  int              i;
  byte             b;
  pair_t           s;
  bit [7:0]        st;
  bit [15:0]       nv;

  int  k;
  logic [3:0] x;
  bit [3:0] ca, cb;
  int  calls = 0;
  bit  failed = 0;

  `define CHK(val, exp) \
    if ((val) !== (exp)) begin \
      $display("FAILED line %0d: got %b, expected %b", `__LINE__, val, exp); \
      failed = 1; \
    end

  // Run the same statement on the property and on the variable.
  `define BOTH(name, sel, op) \
    c.name sel op; name sel op; \
    `CHK(c.name, name)

  `define READ(name, sel) `CHK(c.name sel, name sel)

  function int idx();
    calls += 1;
    return 2;
  endfunction

  initial begin
    c = new;

    c.v = 16'h1234; v = 16'h1234;
    c.l = 16'hx5a0; l = 16'hx5a0;
    c.o = 8'h81;    o = 8'h81;
    c.u = 8'h1e;    u = 8'h1e;
    c.n = 8'hc5;    n = 8'hc5;
    c.m = 8'h5a;    m = 8'h5a;
    c.i = -5;       i = -5;
    c.b = 8'h93;    b = 8'h93;
    c.s = 12'habc;  s = 12'habc;

    // Constant selects.
    `READ(v, [4]) `READ(v, [7:4]) `READ(v, [4 +: 8]) `READ(v, [11 -: 8])
    `READ(v, [15:0])
    `READ(o, [4]) `READ(o, [11]) `READ(o, [7:4]) `READ(o, [5 +: 3])
    `READ(u, [0]) `READ(u, [7]) `READ(u, [0:3]) `READ(u, [2 +: 3])
    `READ(n, [-1]) `READ(n, [-8]) `READ(n, [-2:-4])
    `READ(m, [0]) `READ(m, [1]) `READ(m, [1][2]) `READ(m, [0][2:1])
    `READ(i, [31]) `READ(i, [7:0]) `READ(b, [7]) `READ(s, [11:8])

    // Variable selects, in range and out of range.
    for (k = -10; k < 20; k += 1) begin
      `READ(v, [k]) `READ(l, [k]) `READ(o, [k]) `READ(u, [k]) `READ(n, [k])
      `READ(i, [k]) `READ(b, [k]) `READ(s, [k])
      `READ(v, [k +: 4]) `READ(l, [k -: 4]) `READ(o, [k +: 3])
      `READ(u, [k +: 3]) `READ(u, [k -: 3]) `READ(n, [k -: 2])
    end
    for (k = 0; k < 2; k += 1) begin
      `READ(m, [k]) `READ(m, [1][k]) `READ(m, [0][k +: 2])
    end
    k = 'x;
    `READ(l, [x]) `READ(l, [x +: 4])

    // Constant writes.
    `BOTH(v, [3], = 1)
    `BOTH(v, [11:8], = 4'h9)
    `BOTH(v, [4 +: 4], = 4'hc)
    `BOTH(l, [15 -: 4], = 4'b10xz)
    `BOTH(o, [4], = 0)
    `BOTH(o, [11:9], = 3'b010)
    `BOTH(u, [0], = 1)
    `BOTH(u, [5:7], = 3'b001)
    `BOTH(n, [-8], = 0)
    `BOTH(m, [1], = 4'h3)
    `BOTH(m, [0][2:1], = 2'b10)
    `BOTH(i, [31], = 0)
    `BOTH(b, [6:4], = 3'b110)
    `BOTH(s, [9:6], = 4'b0110)
    `BOTH(v, [15:0], = 16'hbeef)
    // Unknown bits become zero in a two state property.
    `BOTH(v, [7:4], = 4'b1x1z)

    // Variable writes, in range, partly in range and out of range.
    for (k = -10; k < 20; k += 1) begin
      `BOTH(v, [k], = ~v[2])
      `BOTH(l, [k], = k[0])
      `BOTH(o, [k], = ~o[5])
      `BOTH(u, [k], = k[1])
      `BOTH(n, [k], = k[0])
      `BOTH(i, [k], = 1)
      `BOTH(b, [k], = k[0])
      `BOTH(v, [k +: 4], = 4'b1001)
      `BOTH(l, [k -: 4], = 4'b01x0)
      `BOTH(u, [k +: 3], = 3'b101)
      `BOTH(n, [k -: 2], = 2'b10)
    end
    for (k = 0; k < 2; k += 1) begin
      `BOTH(m, [k], = 4'h6 + k)
      `BOTH(m, [1][k], = 0)
    end

    // An undefined index writes nothing.
    `BOTH(v, [x], = 1)
    `BOTH(l, [x +: 4], = 4'h5)
    `BOTH(l, [x], += 1)

    // Compound assignments.
    c.v = 16'h1234; v = 16'h1234;
    `BOTH(v, [7:4], += 4'he)
    `BOTH(v, [3:0], *= 3)
    `BOTH(v, [2], ^= 1)
    `BOTH(o, [11:8], -= 1)
    `BOTH(m, [1], |= 4'h9)
    `BOTH(u, [0:3], <<= 1)
    `BOTH(s, [3:0], ++)
    `BOTH(v, [15:0], += 1)
    for (k = -3; k < 17; k += 1) begin
      `BOTH(v, [k +: 4], += 3)
      `BOTH(v, [k], ^= 1)
      `BOTH(l, [k -: 4], |= 4'h2)
    end
    // The index is evaluated once.
    c.v[idx()] ^= 1;
    v[2] ^= 1;
    `CHK(calls, 1)
    `CHK(c.v, v)

    // Selects in a concatenation.
    {c.v[k-13 +: 4], c.o[7:4], ca} = 12'h5a3;
    {v[k-13 +: 4], o[7:4], cb} = 12'h5a3;
    `CHK(c.v, v)
    `CHK(c.o, o)
    `CHK(ca, cb)

    // Methods, a static property and a property of a nested object.
    c.l = 16'h0002;
    c.put(8, 4'hd);
    `CHK(c.l, 16'h0d02)
    `CHK(c.get(8), 4'hd)
    `CHK(c.get_self(), 1'b0)
    c.l[2:0] = 3'b101;
    c.l[1] = 1;
    `CHK(c.get_self(), 1'b0)
    `CHK(c.l, 16'h0d07)
    `BOTH(st, [5:2], = 4'hf)
    k = 6;
    c.nest.v[k] = 1;      nv[k] = 1;
    c.nest.v[15:12] = 7;  nv[15:12] = 7;
    c.nest.v[k +: 4] += 9; nv[k +: 4] += 9;
    nest = c.nest;
    `CHK(nest.v, nv)

    if (!failed)
      $display("PASSED");
  end
endmodule
