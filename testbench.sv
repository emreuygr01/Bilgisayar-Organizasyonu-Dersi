`timescale 1ns/1ps

module testbench;

  logic        clk, rst;
  logic [31:0] x1, x2, x3, x4, x5, x6, x7, mem4;

  riscv_single_cycle dut (.clk(clk), .rst(rst));

  assign x1   = dut.u_rf.regs[1];
  assign x2   = dut.u_rf.regs[2];
  assign x3   = dut.u_rf.regs[3];
  assign x4   = dut.u_rf.regs[4];
  assign x5   = dut.u_rf.regs[5];
  assign x6   = dut.u_rf.regs[6];
  assign x7   = dut.u_rf.regs[7];
  assign mem4 = dut.u_dmem.ram[1];

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, testbench);

    rst = 1;
    #8 rst = 0;
    #80;

    $display("x1=%0d x2=%0d x3=%0d x4=%0d x5=%0d x6=%0d x7=%0d RAM[4]=%0d",
             x1, x2, x3, x4, x5, x6, x7, mem4);

    if (x1 === 10 && x2 === 6 && x3 === 16 && x4 === 4 &&
        x5 === 16 && x6 === 0 && x7 === 20 && mem4 === 16)
      $display("BASARILI");
    else
      $display("HATALI");

    $finish;
  end

endmodule
