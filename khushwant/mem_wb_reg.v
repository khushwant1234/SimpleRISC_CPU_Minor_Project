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

module mem_wb_reg (
  input  wire               clk,
  input  wire               rst_n,

  input  wire [31:0]        pc_in,
  input  wire [31:0]        alu_result_in,
  input  wire [31:0]        ld_result_in,
  input  wire [3:0]         rd_addr_in,
  input  wire [`CTRL_W-1:0] ctrl_in,

  output reg  [31:0]        pc_out,
  output reg  [31:0]        alu_result_out,
  output reg  [31:0]        ld_result_out,
  output reg  [3:0]         rd_addr_out,
  output reg  [`CTRL_W-1:0] ctrl_out
);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      pc_out         <= 32'b0;
      alu_result_out <= 32'b0;
      ld_result_out  <= 32'b0;
      rd_addr_out    <= 4'b0;
      ctrl_out       <= `CTRL_BUBBLE;
    end else begin
      pc_out         <= pc_in;
      alu_result_out <= alu_result_in;
      ld_result_out  <= ld_result_in;
      rd_addr_out    <= rd_addr_in;
      ctrl_out       <= ctrl_in;
    end
  end

endmodule
