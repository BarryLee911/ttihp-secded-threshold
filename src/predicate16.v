// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module bl911_predicate16 (
    input wire [15:0] y, t,
    input wire [4:0] s,
    output wire [1:0] result
);
  reg [16:0] group_info;
  wire [15:0] leaders = group_info[15:0];
  wire parity_only = group_info[16];
  // Bit 16 marks a parity-only pair. Bits 15:0 mark candidate leaders.
  always @* begin
    case (s)
      5'h1: group_info = 17'h1ad5b;
      5'h2: group_info = 17'h1366d;
      5'h3: group_info = 17'h1366d;
      5'h4: group_info = 17'h1c78e;
      5'h5: group_info = 17'h1c78e;
      5'h6: group_info = 17'h1c78e;
      5'h7: group_info = 17'hc78f;
      5'h8: group_info = 17'h107f0;
      5'h9: group_info = 17'h107f0;
      5'ha: group_info = 17'h107f0;
      5'hb: group_info = 17'h7f1;
      5'hc: group_info = 17'h107f0;
      5'hd: group_info = 17'h7f2;
      5'he: group_info = 17'h7f4;
      5'hf: group_info = 17'h7f8;
      5'h10: group_info = 17'h1f800;
      5'h11: group_info = 17'h1f800;
      5'h12: group_info = 17'h1f800;
      5'h13: group_info = 17'hf801;
      5'h14: group_info = 17'h1f800;
      5'h15: group_info = 17'hf802;
      5'h16: group_info = 17'hf804;
      5'h17: group_info = 17'hf808;
      5'h18: group_info = 17'h1f800;
      5'h19: group_info = 17'hf810;
      5'h1a: group_info = 17'hf820;
      5'h1b: group_info = 17'hf840;
      5'h1c: group_info = 17'hf880;
      5'h1d: group_info = 17'hf900;
      5'h1e: group_info = 17'hfa00;
      5'h1f: group_info = 17'hfc00;
      default: group_info = 17'h0;
    endcase
  end
  // Only the candidate led by the highest differing bit needs its partner.
  wire [15:0] diff = y ^ t;
  wire [15:0] prior_diff, at_first, prefix_equal;
  assign prior_diff[0] = |diff[15:1];
  assign prior_diff[1] = |diff[15:2];
  assign prior_diff[2] = |diff[15:3];
  assign prior_diff[3] = |diff[15:4];
  assign prior_diff[4] = |diff[15:5];
  assign prior_diff[5] = |diff[15:6];
  assign prior_diff[6] = |diff[15:7];
  assign prior_diff[7] = |diff[15:8];
  assign prior_diff[8] = |diff[15:9];
  assign prior_diff[9] = |diff[15:10];
  assign prior_diff[10] = |diff[15:11];
  assign prior_diff[11] = |diff[15:12];
  assign prior_diff[12] = |diff[15:13];
  assign prior_diff[13] = |diff[15:14];
  assign prior_diff[14] = |diff[15:15];
  assign prior_diff[15] = 1'b0;
  assign at_first = diff & ~prior_diff;
  assign prefix_equal = ~(prior_diff | diff);
  wire [4:0] first_label;
  assign first_label[0] = at_first[0] | at_first[1] | at_first[3] | at_first[4] | at_first[6] | at_first[8] | at_first[10] | at_first[11] | at_first[13] | at_first[15];
  assign first_label[1] = at_first[0] | at_first[2] | at_first[3] | at_first[5] | at_first[6] | at_first[9] | at_first[10] | at_first[12] | at_first[13];
  assign first_label[2] = at_first[1] | at_first[2] | at_first[3] | at_first[7] | at_first[8] | at_first[9] | at_first[10] | at_first[14] | at_first[15];
  assign first_label[3] = at_first[4] | at_first[5] | at_first[6] | at_first[7] | at_first[8] | at_first[9] | at_first[10];
  assign first_label[4] = at_first[11] | at_first[12] | at_first[13] | at_first[14] | at_first[15];
  wire [4:0] partner_label = first_label ^ s;
  wire [15:0] partner_mask;
  assign partner_mask[0] = (partner_label == 5'h3);
  assign partner_mask[1] = (partner_label == 5'h5);
  assign partner_mask[2] = (partner_label == 5'h6);
  assign partner_mask[3] = (partner_label == 5'h7);
  assign partner_mask[4] = (partner_label == 5'h9);
  assign partner_mask[5] = (partner_label == 5'ha);
  assign partner_mask[6] = (partner_label == 5'hb);
  assign partner_mask[7] = (partner_label == 5'hc);
  assign partner_mask[8] = (partner_label == 5'hd);
  assign partner_mask[9] = (partner_label == 5'he);
  assign partner_mask[10] = (partner_label == 5'hf);
  assign partner_mask[11] = (partner_label == 5'h11);
  assign partner_mask[12] = (partner_label == 5'h12);
  assign partner_mask[13] = (partner_label == 5'h13);
  assign partner_mask[14] = (partner_label == 5'h14);
  assign partner_mask[15] = (partner_label == 5'h15);
  wire ordinary = parity_only | (|(leaders & prior_diff));
  wire base_ge = ~(|(at_first & t));
  wire special = |(leaders & at_first);
  wire special_ge = ((y ^ at_first ^ partner_mask) >= t);
  assign result[1] = (|(leaders & prefix_equal & ~y)) | (ordinary & base_ge) | (special & special_ge);
  assign result[0] = (|(leaders & prefix_equal &  y)) | (ordinary & ~base_ge) | (special & ~special_ge);
endmodule
