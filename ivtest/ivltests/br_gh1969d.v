module test;
  typedef struct packed {
    logic [7:0] hdr;
  } cred_t;
  localparam cred_t P = 8'd8;
  cred_t v;
  initial begin
    $display(P.hdr[0].missing);
    $display(P.hdr[3:0].missing);
    $display(v.hdr[0].missing);
  end
endmodule
