module test;
  typedef struct packed {
    logic [7:0] hdr;
    logic [11:0] data;
  } cred_t;
  localparam cred_t P = {8'd8, 12'd5};
  localparam cred_t [1:0] INIT = {8'd9, 12'd7, P};
  localparam logic [7:0] HEADER = P.hdr;
  wire [7:0] headers [1:0];

  for (genvar i = 0; i < 2; i++) begin : g
    localparam logic [7:0] H = INIT[i].hdr;
    assign headers[i] = H;
  end

  integer index;
  initial begin
    index = 1;
    #1;
    if (P.hdr !== 8 || P.data !== 5 || HEADER !== 8 ||
        $bits(P.hdr) != 8 || $bits(P.data) != 12 ||
        headers[0] !== 8 || headers[1] !== 9 || INIT[1].data !== 7 ||
        INIT[index].hdr !== 9 || INIT[index].data !== 7)
      $display("FAILED");
    else
      $display("PASSED");
  end
endmodule
