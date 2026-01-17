#!/usr/bin/env python3
"""
encode.py
---------
Tiny helper to turn a very small pseudo-assembly into hex words suitable for
$readmemh and the modular-mips-core.

This is *not* a full assembler. It only supports a few patterns and is meant
to be readable during an interview, not production-ready.

Example input (pseudo_asm.txt):

    # addi $1,$0,5
    addi 1,0,5
    # add $3,$1,$2
    add 3,1,2
    # beq $0,$0,-1
    beq 0,0,-1

Run:
    python3 scripts/encode.py pseudo_asm.txt > programs/custom.mem
"""

import sys


def encode_addi(rt, rs, imm):
    opcode = 0b001000
    imm16 = imm & 0xFFFF
    return (opcode << 26) | (rs << 21) | (rt << 16) | imm16


def encode_r(opcode, rs, rt, rd, shamt, funct):
    return (opcode << 26) | (rs << 21) | (rt << 16) | (rd << 11) | (shamt << 6) | funct


def encode_beq(rs, rt, imm):
    opcode = 0b000100
    imm16 = imm & 0xFFFF
    return (opcode << 26) | (rs << 21) | (rt << 16) | imm16


def encode_lw(rt, rs, imm):
    opcode = 0b100011
    imm16 = imm & 0xFFFF
    return (opcode << 26) | (rs << 21) | (rt << 16) | imm16


def encode_sw(rt, rs, imm):
    opcode = 0b101011
    imm16 = imm & 0xFFFF
    return (opcode << 26) | (rs << 21) | (rt << 16) | imm16


def assemble_line(tokens):
    op = tokens[0]
    if op == "addi":
        rt, rs, imm = map(int, tokens[1].split(",")) if len(tokens) == 2 else map(int, tokens[1:])
        return encode_addi(rt, rs, imm)
    if op == "add":
        # add rd,rs,rt  (R-type)
        rd, rs, rt = map(int, tokens[1].split(",")) if len(tokens) == 2 else map(int, tokens[1:])
        return encode_r(0, rs, rt, rd, 0, 0b100000)
    if op == "sub":
        rd, rs, rt = map(int, tokens[1].split(",")) if len(tokens) == 2 else map(int, tokens[1:])
        return encode_r(0, rs, rt, rd, 0, 0b100010)
    if op == "and":
        rd, rs, rt = map(int, tokens[1].split(",")) if len(tokens) == 2 else map(int, tokens[1:])
        return encode_r(0, rs, rt, rd, 0, 0b100100)
    if op == "or":
        rd, rs, rt = map(int, tokens[1].split(",")) if len(tokens) == 2 else map(int, tokens[1:])
        return encode_r(0, rs, rt, rd, 0, 0b100101)
    if op == "slt":
        rd, rs, rt = map(int, tokens[1].split(",")) if len(tokens) == 2 else map(int, tokens[1:])
        return encode_r(0, rs, rt, rd, 0, 0b101010)
    if op == "beq":
        rs, rt, imm = map(int, tokens[1].split(",")) if len(tokens) == 2 else map(int, tokens[1:])
        return encode_beq(rs, rt, imm)
    if op == "lw":
        # lw rt,offset(rs)  -> tokens: ["lw", "rt,offset(rs)"]
        if len(tokens) == 2:
            part = tokens[1]
        else:
            part = ",".join(tokens[1:])
        rt_str, rest = part.split(",")
        off_str, rs_str = rest.split("(")
        rs_str = rs_str.rstrip(")")
        rt = int(rt_str)
        rs = int(rs_str)
        imm = int(off_str)
        return encode_lw(rt, rs, imm)
    if op == "sw":
        if len(tokens) == 2:
            part = tokens[1]
        else:
            part = ",".join(tokens[1:])
        rt_str, rest = part.split(",")
        off_str, rs_str = rest.split("(")
        rs_str = rs_str.rstrip(")")
        rt = int(rt_str)
        rs = int(rs_str)
        imm = int(off_str)
        return encode_sw(rt, rs, imm)
    if op == "nop":
        return 0
    raise ValueError(f"Unsupported op: {op}")


def main():
    if len(sys.argv) != 2:
        print("Usage: encode.py input.txt", file=sys.stderr)
        sys.exit(1)

    with open(sys.argv[1]) as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            tokens = line.split()
            word = assemble_line(tokens)
            print(f"{word:08x}")


if __name__ == "__main__":
    main()















