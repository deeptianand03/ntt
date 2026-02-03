`include "kyber_params.sv"

module mod_mul (
  input  logic [15:0] a,
  input  logic [15:0] b,
  output logic [15:0] r
);
  logic [31:0] prod;
  logic [15:0] reduced;

  barrett_reduce u_reduce(
    .a(prod),
    .r(reduced)
  );

  always_comb begin
    prod = a * b;
    r = reduced;
  end
endmodule
