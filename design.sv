`timescale 1ns/1ps

module program_counter (
  input  logic        clk, rst, pc_src,
  input  logic [31:0] imm_ext,
  output logic [31:0] pc
);

  always_ff @(posedge clk or posedge rst)
    if (rst)         pc <= 32'd0;
    else if (pc_src) pc <= pc + imm_ext;
    else             pc <= pc + 32'd4;

endmodule


module instruction_memory (
  input  logic [31:0] addr,
  output logic [31:0] instruction
);

  logic [31:0] rom [0:255];

  initial $readmemh("program.mem", rom);

  assign instruction = rom[addr[9:2]];

endmodule


module register_file (
  input  logic        clk, rst, reg_write,
  input  logic [4:0]  a1, a2, a3,
  input  logic [31:0] wd3,
  output logic [31:0] rd1, rd2
);

  logic [31:0] regs [0:31];

  always_ff @(posedge clk or posedge rst)
    if (rst)
      for (int i = 0; i < 32; i++) regs[i] <= 32'd0;
    else if (reg_write && a3 != 5'd0)
      regs[a3] <= wd3;

  assign rd1 = (a1 == 5'd0) ? 32'd0 : regs[a1];
  assign rd2 = (a2 == 5'd0) ? 32'd0 : regs[a2];

endmodule


module imm_gen (
  input  logic [31:0] instr,
  output logic [31:0] imm_ext
);

  logic [31:0] imm_i, imm_s, imm_b;

  assign imm_i = {{20{instr[31]}}, instr[31:20]};
  assign imm_s = {{20{instr[31]}}, instr[31:25], instr[11:7]};
  assign imm_b = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};

  assign imm_ext = (instr[6:0] == 7'b0100011) ? imm_s :
                   (instr[6:0] == 7'b1100011) ? imm_b : imm_i;

endmodule


module control_unit (
  input  logic [6:0] opcode,
  input  logic [2:0] funct3,
  input  logic       funct7_5,
  output logic       reg_write, alu_src, mem_read, mem_write, result_src, branch,
  output logic [2:0] alu_control
);

  logic [8:0] controls;

  assign {reg_write, alu_src, mem_read, mem_write, result_src, branch, alu_control} = controls;

  always_comb
    case (opcode)
      7'b0110011:
        case ({funct7_5, funct3})
          4'b0_000: controls = 9'b1_0_0_0_0_0_000;
          4'b1_000: controls = 9'b1_0_0_0_0_0_001;
          4'b0_111: controls = 9'b1_0_0_0_0_0_010;
          4'b0_110: controls = 9'b1_0_0_0_0_0_011;
          default:  controls = 9'b0;
        endcase
      7'b0010011: controls = 9'b1_1_0_0_0_0_000;
      7'b0000011: controls = 9'b1_1_1_0_1_0_000;
      7'b0100011: controls = 9'b0_1_0_1_0_0_000;
      7'b1100011: controls = 9'b0_0_0_0_0_1_001;
      default:    controls = 9'b0;
    endcase

endmodule


module alu_32bit (
  input  logic [31:0] a, b,
  input  logic [2:0]  alu_control,
  output logic [31:0] result,
  output logic        zero
);

  always_comb
    case (alu_control)
      3'b000:  result = a + b;
      3'b001:  result = a - b;
      3'b010:  result = a & b;
      3'b011:  result = a | b;
      default: result = 32'd0;
    endcase

  assign zero = (result == 32'd0);

endmodule


module data_memory (
  input  logic        clk, mem_read, mem_write,
  input  logic [31:0] addr, wd,
  output logic [31:0] rd
);

  logic [31:0] ram [0:255];

  always_ff @(posedge clk)
    if (mem_write) ram[addr[9:2]] <= wd;

  assign rd = mem_read ? ram[addr[9:2]] : 32'd0;

endmodule


module riscv_single_cycle (
  input logic clk, rst
);

  logic [31:0] pc, instr, imm_ext, rd1, rd2, alu_b, alu_result, read_data, wd3;
  logic        reg_write, alu_src, mem_read, mem_write, result_src, branch, zero, pc_src;
  logic [2:0]  alu_control;

  assign pc_src = branch & zero;
  assign alu_b  = alu_src    ? imm_ext   : rd2;
  assign wd3    = result_src ? read_data : alu_result;

  program_counter u_pc (
    .clk(clk), .rst(rst), .pc_src(pc_src), .imm_ext(imm_ext), .pc(pc)
  );

  instruction_memory u_imem (
    .addr(pc), .instruction(instr)
  );

  control_unit u_ctrl (
    .opcode(instr[6:0]), .funct3(instr[14:12]), .funct7_5(instr[30]),
    .reg_write(reg_write), .alu_src(alu_src), .mem_read(mem_read), .mem_write(mem_write),
    .result_src(result_src), .branch(branch), .alu_control(alu_control)
  );

  register_file u_rf (
    .clk(clk), .rst(rst), .reg_write(reg_write),
    .a1(instr[19:15]), .a2(instr[24:20]), .a3(instr[11:7]),
    .wd3(wd3), .rd1(rd1), .rd2(rd2)
  );

  imm_gen u_imm (
    .instr(instr), .imm_ext(imm_ext)
  );

  alu_32bit u_alu (
    .a(rd1), .b(alu_b), .alu_control(alu_control), .result(alu_result), .zero(zero)
  );

  data_memory u_dmem (
    .clk(clk), .mem_read(mem_read), .mem_write(mem_write),
    .addr(alu_result), .wd(rd2), .rd(read_data)
  );

endmodule
