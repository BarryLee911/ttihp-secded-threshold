## How it works

The chip compares the original unsigned 16-bit payload with a threshold supplied after reading a 22-bit extended Hamming word. Column 0 holds overall parity. Columns 1, 2, 4, 8 and 16 hold Hamming parity. The remaining columns, in increasing order, carry payload bits from least to most significant.

An even word parity and nonzero syndrome indicate a possible double error. For a fixed syndrome, each possible bad bit has at most one partner. The decoder uses the highest differing payload and threshold bit to classify the compatible corrections. Its guarantee assumes at most two flipped codeword bits.

| `uo[1:0]` | Meaning when `uo[2]` is high |
|---|---|
| 10 | YES. Every compatible payload is at or above the threshold. |
| 01 | NO. Every compatible payload is below the threshold. |
| 11 | UNKNOWN. There are compatible payloads on both sides. |
| 00 | No double-error indication for this word. |

## How to test

Select the project and hold `rst_n` low through a rising clock edge. Send bytes on `ui[7:0]`. A rising edge accepts a byte when `uo[3]` (ready) and `uio[0]` (byte valid) are high. Assert `uio[1]` (start of frame) with the first byte. An accepted start restarts a partial frame. Byte-valid may be low for gaps.

Send three bytes of received codeword, least significant first, followed by two bytes of unsigned threshold, least significant first. The two highest bits of the third byte are ignored. During the clock after the fifth accepted byte, ready is low. At the next rising edge the decoder publishes the verdict and raises result valid and ready. The result stays valid until the next accepted start or reset. All bidirectional pins operate as inputs. Reset after reselecting the project.

| Five input bytes (hex) | Threshold | Verdict | `uo[7:0]` at completion |
|---|---|---|---|
| 15 65 19 20 23 | 2320 | YES | 0E |
| 15 65 19 21 23 | 2321 | UNKNOWN | 0F |
| 15 65 19 23 E3 | E323 | NO | 0D |

All three frames use the same received word, 0x196515. Flipping codeword positions 3 and 19 of the encoding of 0x4321 produces this word. Its compatible payloads range from 0x2320 to 0xE322.

## External hardware

A Tiny Tapeout demo board or another synchronous driver can provide bytes and sample the four status pins.
