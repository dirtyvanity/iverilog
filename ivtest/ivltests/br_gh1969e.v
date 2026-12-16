module test;
  typedef struct packed {
    logic [1:0][3:0] hdr;
  } cred_t;
  localparam cred_t P = 8'h10;
  cred_t v;
  integer i;
  initial begin
    i = 1;
    $display(P.hdr[i][0]);
    $display(v.hdr[i][0]);
  end
endmodule
