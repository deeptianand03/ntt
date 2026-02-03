`include "kyber_params.sv"

module ntt_radix2 (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        start,
  input  logic        mode, // 0 = forward, 1 = inverse
  input  logic        we,
  input  logic [7:0]  waddr,
  input  logic [15:0] wdata,
  input  logic [7:0]  raddr,
  output logic [15:0] rdata,
  output logic        busy,
  output logic        done
);
  import kyber_params::*;

  typedef enum logic [1:0] {
    IDLE,
    RUN,
    SCALE,
    DONE
  } state_t;

  state_t state;

  logic [15:0] mem [0:N-1];

  logic [15:0] fwd_zetas [0:127];
  logic [15:0] inv_zetas [0:127];
  logic [15:0] n_inv;

  twiddle_rom u_twiddles(
    .fwd_zetas(fwd_zetas),
    .inv_zetas(inv_zetas),
    .n_inv(n_inv)
  );

  integer len;
  integer start_idx;
  integer j_idx;
  integer k_idx;
  integer scale_idx;

  logic [7:0] addr_a;
  logic [7:0] addr_b;
  logic [15:0] a_val;
  logic [15:0] b_val;
  logic [15:0] twiddle;
  logic [15:0] a_out;
  logic [15:0] b_out;

  logic [15:0] scale_out;

  butterfly u_butterfly(
    .a(a_val),
    .b(b_val),
    .twiddle(twiddle),
    .a_out(a_out),
    .b_out(b_out)
  );

  mod_mul u_scale(
    .a(mem[scale_idx[7:0]]),
    .b(n_inv),
    .r(scale_out)
  );

  assign addr_a = start_idx[7:0] + j_idx[7:0];
  assign addr_b = start_idx[7:0] + j_idx[7:0] + len[7:0];
  assign a_val = mem[addr_a];
  assign b_val = mem[addr_b];
  assign twiddle = mode ? inv_zetas[k_idx] : fwd_zetas[k_idx];

  assign rdata = mem[raddr];

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state <= IDLE;
      len <= 0;
      start_idx <= 0;
      j_idx <= 0;
      k_idx <= 0;
      scale_idx <= 0;
      busy <= 1'b0;
      done <= 1'b0;
    end else begin
      done <= 1'b0;

      if (we && state == IDLE) begin
        mem[waddr] <= wdata;
      end

      case (state)
        IDLE: begin
          busy <= 1'b0;
          if (start) begin
            busy <= 1'b1;
            k_idx <= 0;
            start_idx <= 0;
            j_idx <= 0;
            if (!mode) begin
              len <= N/2;
            end else begin
              len <= 1;
            end
            state <= RUN;
          end
        end

        RUN: begin
          // Perform one butterfly per cycle.
          mem[addr_a] <= a_out;
          mem[addr_b] <= b_out;

          k_idx <= k_idx + 1;

          if (j_idx + 1 >= len) begin
            j_idx <= 0;
            if (start_idx + 2 * len >= N) begin
              start_idx <= 0;
              if (!mode) begin
                len <= len >> 1;
                if (len == 1) begin
                  state <= DONE;
                end
              end else begin
                len <= len << 1;
                if (len == N/2) begin
                  scale_idx <= 0;
                  state <= SCALE;
                end
              end
            end else begin
              start_idx <= start_idx + 2 * len;
            end
          end else begin
            j_idx <= j_idx + 1;
          end
        end

        SCALE: begin
          mem[scale_idx[7:0]] <= scale_out;
          if (scale_idx + 1 >= N) begin
            state <= DONE;
          end else begin
            scale_idx <= scale_idx + 1;
          end
        end

        DONE: begin
          busy <= 1'b0;
          done <= 1'b1;
          state <= IDLE;
        end
      endcase
    end
  end
endmodule
