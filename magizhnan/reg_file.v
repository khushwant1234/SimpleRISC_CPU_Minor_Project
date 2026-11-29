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

module reg_file (
  input  wire        clk,
  input  wire        rst_n,
  input  wire [3:0]  rs1_addr,
  input  wire [3:0]  rs2_addr,
  input  wire [3:0]  rd_addr,
  input  wire [31:0] rd_data,
  input  wire        rd_write_en,
  output wire [31:0] rs1_data,
  output wire [31:0] rs2_data
);

  reg [31:0] regs [0:15];
  integer i;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (i = 0; i < 16; i = i + 1)
        regs[i] <= 32'b0;
    end else if (rd_write_en) begin
      regs[rd_addr] <= rd_data;
    end
  end

  assign rs1_data = (rd_write_en && (rd_addr == rs1_addr)) ? rd_data : regs[rs1_addr];
  assign rs2_data = (rd_write_en && (rd_addr == rs2_addr)) ? rd_data : regs[rs2_addr];

endmodule
