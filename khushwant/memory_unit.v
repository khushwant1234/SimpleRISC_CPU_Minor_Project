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

module memory_unit (
  input  wire [`CTRL_W-1:0] ctrl,
  input  wire [31:0]        alu_result,
  input  wire [31:0]        op2,

  output wire [31:0]        mem_addr,
  output wire [31:0]        mem_wdata,
  output wire               mem_we,
  output wire               mem_re,
  input  wire [31:0]        mem_rdata,

  output wire [31:0]        ld_result
);

  assign mem_addr  = alu_result;
  assign mem_wdata = op2;
  assign mem_we    = ctrl[`C_MEM_WRITE];
  assign mem_re    = ctrl[`C_MEM_READ];

  assign ld_result = ctrl[`C_MEM_READ] ? mem_rdata : 32'b0;

endmodule
