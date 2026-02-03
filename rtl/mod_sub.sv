`include "kyber_params.sv"

module mod_sub (
  input  logic [15:0] a,
  input  logic [15:0] b,
  output logic [15:0] r
);
  import kyber_params::*;

  always_comb begin
    if (a >= b) r = a - b;
    else r = a + Q - b;
  end
endmodule
