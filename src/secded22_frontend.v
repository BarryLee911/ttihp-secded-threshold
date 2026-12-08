// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module bl911_secded22_frontend (
    input  wire [21:0] word,
    output wire [15:0] payload,
    output wire [4:0] due_syndrome
);
  // Column zero is overall parity. Columns 1, 2, 4, 8 and 16 are checks.
  assign payload = {word[21:17], word[15:9], word[7:5], word[3]};

  integer column;
  reg [4:0] syndrome;
  always @* begin
    syndrome = 5'd0;
    for (column = 1; column < 22; column = column + 1)
      syndrome = syndrome ^ (column[4:0] & {5{word[column]}});
  end

  // The predicate's zero-syndrome entry returns 00 for non-DUE reads.
  assign due_syndrome = (^word) ? 5'd0 : syndrome;
endmodule
