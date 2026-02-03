// Twiddle ROM for Kyber NTT (forward/inverse) using radix-2.
// The tables are generated at elaboration time for a standard Cooley-Tukey NTT.

`include "kyber_params.sv"

module twiddle_rom (
  output logic [15:0] fwd_zetas [0:127],
  output logic [15:0] inv_zetas [0:127],
  output logic [15:0] n_inv
);
  import kyber_params::*;

  integer k;
  integer len;
  integer j;
  integer start;
  integer w_m;
  integer w;
  integer idx;

  initial begin
    // Forward zetas in the same order as the iterative radix-2 loops.
    k = 0;
    for (len = N/2; len >= 1; len = len >> 1) begin
      w_m = pow_mod(ROOT, N / (2 * len));
      for (start = 0; start < N; start = start + (2 * len)) begin
        w = 1;
        for (j = 0; j < len; j = j + 1) begin
          fwd_zetas[k] = w[15:0];
          k = k + 1;
          w = (w * w_m) % Q;
        end
      end
    end

    // Inverse zetas in the same order as inverse loops (len increasing).
    k = 0;
    for (len = 1; len <= N/2; len = len << 1) begin
      w_m = pow_mod(mod_inv(ROOT), N / (2 * len));
      for (start = 0; start < N; start = start + (2 * len)) begin
        w = 1;
        for (j = 0; j < len; j = j + 1) begin
          inv_zetas[k] = w[15:0];
          k = k + 1;
          w = (w * w_m) % Q;
        end
      end
    end

    // Inverse of N for final scaling in inverse NTT.
    n_inv = mod_inv(N)[15:0];
  end
endmodule
