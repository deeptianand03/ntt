// Kyber/ML-KEM parameter definitions and twiddle generation helpers.
// SystemVerilog is used for array initialization and functions.

`ifndef KYBER_PARAMS_SV
`define KYBER_PARAMS_SV

package kyber_params;
  // Prime modulus and NTT size for Kyber/ML-KEM.
  localparam int Q = 3329;
  localparam int N = 256;

  // Primitive 256th root of unity modulo Q.
  localparam int ROOT = 17;

  // Barrett reduction constant v = floor(2^26 / Q).
  localparam int V = 20159;

  // Compute pow(base, exp) mod Q.
  function automatic int pow_mod(input int base, input int exp);
    int result;
    int b;
    int e;
    begin
      result = 1;
      b = base % Q;
      e = exp;
      while (e > 0) begin
        if (e & 1) begin
          result = (result * b) % Q;
        end
        b = (b * b) % Q;
        e = e >> 1;
      end
      return result;
    end
  endfunction

  function automatic int mod_inv(input int a);
    begin
      // Fermat's little theorem for inverse since Q is prime.
      return pow_mod(a, Q - 2);
    end
  endfunction
endpackage

`endif
