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

module flags (
  input  wire        clk,
  input  wire        rst_n,
  input  wire        write_en,
  input  wire [31:0] a,
  input  wire [31:0] b,
  output reg         flag_e,
  output reg         flag_gt
);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      flag_e  <= 1'b0;
      flag_gt <= 1'b0;
    end else if (write_en) begin
      flag_e  <= (a == b);
      flag_gt <= ($signed(a) > $signed(b));
    end
  end

endmodule
