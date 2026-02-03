`include "kyber_params.sv"

module mod_add (
  input  logic [15:0] a,
  input  logic [15:0] b,
  output logic [15:0] r
);
  import kyber_params::*;
  logic [16:0] sum;

  always_comb begin
    sum = a + b;
    if (sum >= Q) r = sum - Q;
    else r = sum[15:0];
  end
endmodule
