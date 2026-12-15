class C;
  typedef int word_t;
  extern function word_t f();
  extern function C::word_t g();

  function C::word_t h();
    return 6;
  endfunction
endclass

function C::word_t C::f();
  return 4;
endfunction

function C::word_t C::g();
  return 5;
endfunction

module test;
  C c = new;

  function C::word_t outside();
    return 7;
  endfunction

  initial begin
    if (c.f() !== 4 || c.g() !== 5 || c.h() !== 6 || outside() !== 7)
      $display("FAILED");
    else
      $display("PASSED");
  end
endmodule
