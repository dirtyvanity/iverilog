// Selects of packed struct members that are ascending or reach past the
// member, through a parameter and through a variable.
module test;
  typedef struct packed {
    logic [3:0] hi;
    logic [0:3] asc;
    logic [1:0][3:0] arr;
    logic [5:2] off;
  } item_t;
  typedef struct packed {
    logic [3:0] hi;
    logic [0:3] lo;
  } pair_t;
  localparam item_t P = 20'h5a3c9;
  localparam pair_t [1:0] A = {8'h5a, 8'hc3};
  item_t s;
  pair_t [1:0] w;
  integer k;
  reg failed = 1'b0;

  task check(input [1:0] got, input [1:0] exp_v, input integer id);
    if (got !== exp_v) begin
      $display("FAILED: case %0d got %b, expected %b", id, got, exp_v);
      failed = 1'b1;
    end
  endtask

  initial begin
    s = P;
    w = A;
    k = 1;
    #1;
    // Ascending member: asc = 4'b1010 with asc[0] the MSB.
    check(P.asc[0:1], 2'b10, 1);   check(s.asc[0:1], 2'b10, 2);
    check(P.asc[0+:2], 2'b10, 3);  check(s.asc[0+:2], 2'b10, 4);
    check(P.asc[1-:2], 2'b10, 5);  check(s.asc[1-:2], 2'b10, 6);
    check(P.asc[1+:2], 2'b01, 7);  check(s.asc[1+:2], 2'b01, 8);
    check(P.asc[3-:2], 2'b10, 9);  check(s.asc[3-:2], 2'b10, 10);
    // Out of range bits are 'bx, never a neighboring member's bits.
    check(P.asc[3+:2], 2'b0x, 11); check(s.asc[3+:2], 2'b0x, 12);
    check(P.asc[0-:2], 2'bx1, 13); check(s.asc[0-:2], 2'bx1, 14);
    check(P.arr[0][4:3], 2'bx1, 15); check(s.arr[0][4:3], 2'bx1, 16);
    check(P.arr[1][4:3], 2'bx0, 17); check(s.arr[1][4:3], 2'bx0, 18);
    check(P.arr[0][0-:2], 2'b0x, 19); check(s.arr[0][0-:2], 2'b0x, 20);
    check(P.off[6:5], 2'bx1, 21);  check(s.off[6:5], 2'bx1, 22);
    check(P.off[2-:2], 2'b1x, 23); check(s.off[2-:2], 2'b1x, 24);
    check(P.off[3+:2], 2'b00, 25); check(s.off[3+:2], 2'b00, 26);
    check(P.off[7:6], 2'bxx, 27);  check(s.off[7:6], 2'bxx, 28);
    check(P.arr[1][2:1], 2'b01, 29); check(s.arr[1][2:1], 2'b01, 30);
    // An element of a packed array of structs, by a variable index.
    check(A[k].lo[3+:2], 2'b0x, 31); check(w[k].lo[3+:2], 2'b0x, 32);
    check(A[k].lo[0+:2], 2'b10, 33); check(w[k].lo[0+:2], 2'b10, 34);
    check(A[k].hi[4:3], 2'bx0, 35);  check(w[k].hi[4:3], 2'bx0, 36);
    check(A[0].lo[-1+:2], 2'bx0, 37); check(w[0].lo[-1+:2], 2'bx0, 38);
    if (!failed)
      $display("PASSED");
  end
endmodule
