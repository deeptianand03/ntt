// Top-level wrapper for Kyber radix-2 NTT core.

module kyber_ntt_top (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        start,
  input  logic        mode, // 0 forward, 1 inverse
  input  logic        we,
  input  logic [7:0]  waddr,
  input  logic [15:0] wdata,
  input  logic [7:0]  raddr,
  output logic [15:0] rdata,
  output logic        busy,
  output logic        done
);
  ntt_radix2 u_ntt(
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .mode(mode),
    .we(we),
    .waddr(waddr),
    .wdata(wdata),
    .raddr(raddr),
    .rdata(rdata),
    .busy(busy),
    .done(done)
  );
endmodule
