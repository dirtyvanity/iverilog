// Check that a parameter whose value needs a function that cannot be
// evaluated at compile time is an error, and does not stop the compiler.
package pkg;
  int v = 1;
endpackage

module test;
  int r;
  int arr[2];

  function int write_var();
    r = 1;
    return 1;
  endfunction

  function int write_word();
    arr[1] = 1;
    return 1;
  endfunction

  function int select_of_var();
    return pkg::v[0];
  endfunction

  function int select_by_var();
    logic [3:0] a;
    a = 4'h1;
    return a[pkg::v];
  endfunction

  function int choose();
    logic x;
    return x ? pkg::v : 0;
  endfunction

  function int next(input int x);
    return x + 1;
  endfunction

  function int argument();
    return next(pkg::v);
  endfunction

  function int copy_array();
    int a[2];
    int b[2];
    a[1] = 1;
    b = a;
    return b[1];
  endfunction

  function int compare_string();
    string s;
    s = "ab";
    return s == "ab";
  endfunction

  function int case_string();
    string s;
    s = "ab";
    case (s)
      "ab": return 1;
      default: return 0;
    endcase
  endfunction

  function int three_arguments();
    logic [3:0] a;
    a = 4'h1;
    return $countbits(a, 1'b1, 1'bx);
  endfunction

  task other_task();
  endtask

  function int disable_other();
    disable other_task;
    return 1;
  endfunction

  localparam P1 = write_var();
  localparam P2 = write_word();
  localparam P3 = select_of_var();
  localparam P4 = select_by_var();
  localparam P5 = choose();
  localparam P6 = argument();
  localparam P7 = copy_array();
  localparam P8 = compare_string();
  localparam P9 = case_string();
  localparam P10 = three_arguments();
  localparam P11 = disable_other();
endmodule
