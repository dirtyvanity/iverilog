module test;
  typedef struct packed {
    logic [7:0] hdr;
  } cred_t;
  localparam cred_t P = 8'd8;
  initial $display(P.hdr.missing);
endmodule
