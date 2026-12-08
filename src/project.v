// SPDX-License-Identifier: Apache-2.0

`default_nettype none

module tt_um_barrylee911_secded_threshold (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // selected project
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  localparam [2:0] WAIT_SOF = 0, WORD_MID = 1, WORD_HIGH = 2,
                   THRESH_LOW = 3, THRESH_HIGH = 4, EVALUATE = 5;

  reg [2:0] state;
  reg [21:0] word_buffer;
  reg [7:0] threshold_low;
  reg [15:0] sample, threshold;
  reg [4:0] syndrome;
  reg [1:0] verdict;
  reg result_valid;

  wire ready = ena && rst_n && state != EVALUATE;
  wire accept = ready && uio_in[0];
  wire [15:0] payload;
  wire [4:0] due_syndrome;
  wire [1:0] next_verdict;
  bl911_secded22_frontend frontend (.word(word_buffer), .payload(payload),
                                    .due_syndrome(due_syndrome));
  bl911_predicate16 predicate (.y(sample), .t(threshold), .s(syndrome),
                               .result(next_verdict));

  always @(posedge clk) begin
    if (!rst_n || !ena) begin
      state <= WAIT_SOF;
      result_valid <= 1'b0;
      verdict <= 2'b00;
    end else if (state == EVALUATE) begin
      verdict <= next_verdict;
      result_valid <= 1'b1;
      state <= WAIT_SOF;
    end else if (accept) begin
      if (uio_in[1]) begin
        // A new SOF also restarts a partial frame.
        word_buffer[7:0] <= ui_in;
        result_valid <= 1'b0;
        state <= WORD_MID;
      end else begin
        case (state)
          WORD_MID: begin
            word_buffer[15:8] <= ui_in;
            state <= WORD_HIGH;
          end
          WORD_HIGH: begin
            word_buffer[21:16] <= ui_in[5:0];
            state <= THRESH_LOW;
          end
          THRESH_LOW: begin
            threshold_low <= ui_in;
            state <= THRESH_HIGH;
          end
          THRESH_HIGH: begin
            sample <= payload;
            syndrome <= due_syndrome;
            threshold <= {ui_in, threshold_low};
            state <= EVALUATE;
          end
          default: state <= WAIT_SOF;
        endcase
      end
    end
  end

  assign uo_out = {4'b0, ready, result_valid, verdict};
  assign uio_oe = 8'h00;
  assign uio_out = 8'h00;
  wire _unused = &{1'b0, uio_in[7:2]};
endmodule
