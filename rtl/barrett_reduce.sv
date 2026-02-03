`include "kyber_params.sv"

module barrett_reduce (
  input  logic [31:0] a,
  output logic [15:0] r
);
  import kyber_params::*;

  integer t;
  integer rr;

  always_comb begin
    // Barrett reduction for Q = 3329 with v = floor(2^26 / Q).
    t = (a * V) >> 26;
    rr = a - t * Q;
    if (rr >= Q) rr = rr - Q;
    if (rr >= Q) rr = rr - Q;
    if (rr < 0) rr = rr + Q;
    r = rr[15:0];
  end
endmodule
