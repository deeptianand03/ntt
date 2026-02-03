module butterfly (
  input  logic [15:0] a,
  input  logic [15:0] b,
  input  logic [15:0] twiddle,
  output logic [15:0] a_out,
  output logic [15:0] b_out
);
  logic [15:0] t;
  logic [15:0] add_r;
  logic [15:0] sub_r;

  mod_mul u_mul(
    .a(b),
    .b(twiddle),
    .r(t)
  );

  mod_add u_add(
    .a(a),
    .b(t),
    .r(add_r)
  );

  mod_sub u_sub(
    .a(a),
    .b(t),
    .r(sub_r)
  );

  always_comb begin
    a_out = add_r;
    b_out = sub_r;
  end
endmodule
