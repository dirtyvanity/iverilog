// Check that a call to a function that is not constant is reported as an
// error where a select needs a constant, both for a class property and for a
// variable, and that it does not stop the compiler.
module test;

  class C;
    logic [1:0][3:0] m;
    logic [7:0] v;
  endclass

  C c;
  logic [1:0][3:0] pm;
  logic [7:0] pv;
  int r = 1;
  int arr[2];
  int q[$];
  event ev;

  // Reads a variable of the module.
  function int row();
    return r;
  endfunction

  // Writes a variable of the module.
  function int set_r();
    r = 1;
    return 1;
  endfunction

  function int set_part();
    r[1:0] = 1;
    return 1;
  endfunction

  function int set_word();
    arr[1] = 1;
    return 1;
  endfunction

  // Calls a function that is not built in.
  function int rnd();
    return $urandom;
  endfunction

  // Uses its own result where a constant is needed.
  function int self();
    c.m[self()][3] = 1'b1;
    return 1;
  endfunction

  initial begin
    c = new;

    c.m[row()][3] = 1'b1;
    c.m[row():0] = 1;
    c.m[0 +: row()] = 1;
    $display("%b", c.m[row()][3]);
    $display("%b", c.v[row():0]);
    pm[row()][3] = 1'b1;
    $display("%b", pm[row()][3]);

    c.m[set_r()][3] = 1'b1;
    $display("%b", c.m[set_r()][3]);
    c.v[0 +: set_part()] = 1;
    c.v[set_word():0] = 1;
    pv[set_r():0] = 1;
    $display("%b", pm[set_r()][3]);

    c.m[rnd()][3] = 1'b1;
    pm[rnd()][3] = 1'b1;

    c.m[$][3] = 1'b1;
    pm[$][3] = 1'b1;
    c.m[1][q] = 1'b1;
    pm[1][q] = 1'b1;
    c.v[q +: 2] = 2'b11;
    $display("%b", c.v[q +: 2]);
    c.m[1][ev] = 1'b1;
    $display("%b", pm[1][ev]);
  end

endmodule
