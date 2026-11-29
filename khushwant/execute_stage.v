/*
* Copyright (c) 2026, Shiv Nadar University, Delhi NCR, India. All Rights
* Reserved. Permission to use, copy, modify and distribute this software for
* educational, research, and not-for-profit purposes, without fee and without a
* signed license agreement, is hereby granted, provided that this paragraph and
* the following two paragraphs appear in all copies, modifications, and
* distributions.
*
* IN NO EVENT SHALL SHIV NADAR UNIVERSITY BE LIABLE TO ANY PARTY FOR DIRECT,
* INDIRECT, SPECIAL, INCIDENTAL, OR CONSEQUENTIAL DAMAGES, INCLUDING LOST
* PROFITS, ARISING OUT OF THE USE OF THIS SOFTWARE.
*
* SHIV NADAR UNIVERSITY SPECIFICALLY DISCLAIMS ANY WARRANTIES, INCLUDING, BUT
* NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A
* PARTICULAR PURPOSE. THE SOFTWARE PROVIDED HEREUNDER IS PROVIDED "AS IS". SHIV
* NADAR UNIVERSITY HAS NO OBLIGATION TO PROVIDE MAINTENANCE, SUPPORT, UPDATES,
* ENHANCEMENTS, OR MODIFICATIONS.*/

`include "defines.vh"

module execute_stage (
  input  wire               clk,
  input  wire               rst_n,

  input  wire [31:0]        pc,
  input  wire [31:0]        op1,
  input  wire [31:0]        op2,
  input  wire [31:0]        imm_ext,
  input  wire [26:0]        branch_offset,
  input  wire [`CTRL_W-1:0] ctrl,

  output wire [31:0]        alu_result,
  output wire               flag_e,
  output wire               flag_gt,
  output wire               branch_taken,
  output wire [31:0]        branch_pc
);

  wire [31:0] alu_b = ctrl[`C_ALU_SRC_IMM] ? imm_ext : op2;

  wire [31:0] branch_target = pc + {{3{branch_offset[26]}}, branch_offset, 2'b00};

  alu u_alu (
    .a      (op1),
    .b      (alu_b),
    .alu_op (ctrl[`C_ALU_OP]),
    .result (alu_result)
  );

  flags u_flags (
    .clk      (clk),
    .rst_n    (rst_n),
    .write_en (ctrl[`C_FLAGS_WRITE]),
    .a        (op1),
    .b        (alu_b),
    .flag_e   (flag_e),
    .flag_gt  (flag_gt)
  );

  branch_unit u_branch_unit (
    .jump          (ctrl[`C_JUMP]),
    .branch        (ctrl[`C_BRANCH]),
    .branch_gt     (ctrl[`C_BRANCH_GT]),
    .is_ret        (ctrl[`C_IS_RET]),
    .flag_e        (flag_e),
    .flag_gt       (flag_gt),
    .branch_target (branch_target),
    .ret_addr      (op1),
    .branch_taken  (branch_taken),
    .branch_pc     (branch_pc)
  );

endmodule
