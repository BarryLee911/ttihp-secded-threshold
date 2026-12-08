# SPDX-License-Identifier: Apache-2.0
from itertools import combinations

import cocotb
from cocotb.triggers import Timer


async def tick(dut, byte=0, valid=False, sof=False):
    """Drive on the low phase and sample settled pins after the rising edge."""
    dut.ui_in.value = byte
    dut.uio_in.value = int(valid) | (int(sof) << 1)
    await Timer(100, unit="ns")
    dut.clk.value = 1
    await Timer(100, unit="ns")
    out = int(dut.uo_out.value)
    assert int(dut.uio_oe.value) == int(dut.uio_out.value) == 0
    assert out >> 4 == 0
    dut.clk.value = 0
    return out


async def reset(dut):
    dut.clk.value = 0
    dut.ena.value = 1
    dut.rst_n.value = 0
    assert await tick(dut) == 0
    dut.rst_n.value = 1


async def query(dut, word, threshold, expected):
    frame = word.to_bytes(3, "little") + threshold.to_bytes(2, "little")
    for index, byte in enumerate(frame):
        pins = await tick(dut, byte, valid=True, sof=(index == 0))
        assert (pins & 0b0100) == 0, "stale or premature result_valid"
        assert bool(pins & 0b1000) == (index < 4), "unexpected ready"
    # A spurious SOF on E5 must be ignored while the core is evaluating.
    pins = await tick(dut, 0xFF, valid=True, sof=True)
    assert pins == 0b1100 | expected, (frame.hex(" "), expected, pins)
    return pins


@cocotb.test()
async def three_thresholds(dut):
    await reset(dut)
    for threshold, verdict, name in [
        (0x2320, 2, "YES"), (0x2321, 3, "UNKNOWN"), (0xE323, 1, "NO")
    ]:
        pins = await query(dut, 0x196515, threshold, verdict)
        dut._log.info("word=0x196515 T=0x%04X %s pins=0x%02X", threshold, name, pins)
    assert await tick(dut) == 0x0D


@cocotb.test()
async def framing_and_non_due(dut):
    await reset(dut)
    await tick(dut, 0xAA, valid=True)  # a byte before SOF
    await tick(dut, 0x13, valid=True, sof=True)
    await tick(dut, 0x37, valid=True)
    await query(dut, 0x11651D, 0x2320, 0)  # restart half-frame, clean word
    await query(dut, 0x11651C, 0x2320, 0)  # single bad overall parity bit
    await tick(dut, 0xFF, valid=True, sof=True)
    dut.rst_n.value = 0
    assert await tick(dut) == 0
    dut.rst_n.value = 1
    for index, byte in enumerate([0x15, 0x65, 0xD9, 0x20, 0x23]):
        # An invalid byte cannot change the frame. The top two pad bits are ignored.
        assert await tick(dut, 0xAA, sof=True) == 8
        pins = await tick(dut, byte, valid=True, sof=(index == 0))
        assert (pins & 12) == (8 if index < 4 else 0)
    assert await tick(dut) == 0x0E


def encode(value):
    word = 0
    check = 0
    bit = 0
    for column in range(1, 22):
        if column & (column - 1):
            if value & (1 << bit):
                word |= 1 << column
                check ^= column
            bit += 1
    for bit in range(5):
        if check & (1 << bit):
            word |= 1 << (1 << bit)
    return word | (word.bit_count() & 1)


@cocotb.test()
async def codeword_fault_positions(dut):
    await reset(dut)
    words = {encode(x): x for x in range(65536)}
    masks = [(1 << a) | (1 << b) for a, b in combinations(range(22), 2)]
    for i, error in enumerate(masks):
        original = (0x4321 + 0x9E37 * i) & 0xFFFF
        received = encode(original) ^ error
        candidates = [words[received ^ repair] for repair in masks if (received ^ repair) in words]
        lo, hi = min(candidates), max(candidates)
        threshold = [lo, min(lo + 1, 65535), hi, min(hi + 1, 65535), 0, 65535][i % 6]
        expected = (2 if hi >= threshold else 0) | (1 if lo < threshold else 0)
        await query(dut, received, threshold, expected)
    for bit in range(22):
        await query(dut, encode(0x4321) ^ (1 << bit), 0x4321, 0)
