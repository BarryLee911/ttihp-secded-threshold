# SECDED threshold decoder

A one-tile Tiny Tapeout IHP design for a 22-bit extended Hamming word with a 16-bit unsigned payload. A host sends the received word and a threshold. After a double-error indication, the chip reports whether every compatible payload is at or above the threshold, every payload is below, or both answers are possible.

The interface accepts five bytes. The result is available one clock after the final byte is accepted. The design assumes at most two flipped bits across data and check positions. See the [pin protocol and worked example](docs/info.md) and the [RTL simulation instructions](test/README.md).

Based on the [official ttihp Verilog template](https://github.com/TinyTapeout/ttihp-verilog-template/tree/3b87b05b738e62103995470f655c4d218d6407fb). The configured 50 MHz is the implementation target.
