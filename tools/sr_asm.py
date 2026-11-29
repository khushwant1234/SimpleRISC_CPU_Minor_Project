#!/usr/bin/env python3
"""
sr_asm.py - turns a SimpleRisc .s file into a .hex file for instr_mem.

The encoding itself is done by tools/interpreter.c (the SimpleRisc interpreter
from the course), using its ".encode <instruction>" directive. This script only
gets the program into a shape the interpreter accepts, runs it, and collects the
32-bit words it prints:
    - comments (@ ; // #) and blank lines are removed, because the interpreter
      counts a comment-only line as an instruction slot and the branch offsets
      would come out wrong
    - every instruction becomes one ".encode" line, labels stay where they were,
      and a ".main:" label is put at the top so the interpreter starts at line 1
    - "b ." (branch to itself) gets a label, the interpreter only knows labels
    - decimal immediates above 32767 (only legal with u / h) and hex numbers
      written with more than 4 digits are rewritten as 4 hex digits, since the
      interpreter doesn't set the modifier in .encode mode and rejects them
    - ".word 0x...." puts a raw 32-bit word in the program (for encodings the
      syntax can't write); the interpreter has no such thing, so it encodes a
      nop in that slot and the word is swapped in afterwards

The interpreter is compiled once into build/tools/ the first time it's needed.

Usage:
    python3 tools/sr_asm.py prog.s -o prog.hex [-l]     (-l prints a listing)
"""
import argparse
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SOURCE = os.path.join(HERE, "interpreter.c")
BUILD = os.path.join(HERE, "..", "build", "tools")
BINARY = os.path.join(BUILD, "interpreter")

SUFFIX_OK = {"add", "sub", "mul", "div", "mod", "cmp", "and", "or", "not", "mov"}


class AsmError(Exception):
    pass


def interpreter():
    if os.path.exists(BINARY) and os.path.getmtime(BINARY) >= os.path.getmtime(SOURCE):
        return BINARY
    os.makedirs(BUILD, exist_ok=True)
    cc = os.environ.get("CC", "cc")
    # interpreter.c uses isdigit without including ctype.h, newer compilers stop on that
    cmd = [cc, "-O2", "-w", "-include", "ctype.h", "-o", BINARY, SOURCE]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise AsmError("could not compile tools/interpreter.c:\n" + r.stderr)
    return BINARY


def strip_comment(line):
    for c in ("@", ";", "//", "#"):
        i = line.find(c)
        if i >= 0:
            line = line[:i]
    return line.strip()


def first_pass(lines):
    labels, instrs = {}, []
    for lineno, raw in enumerate(lines, 1):
        line = strip_comment(raw)
        while True:
            m = re.match(r"^([A-Za-z_]\w*)\s*:(.*)$", line)
            if not m:
                break
            name = m.group(1)
            if name in labels:
                raise AsmError(f"line {lineno}: label '{name}' defined twice")
            labels[name] = len(instrs)
            line = m.group(2).strip()
        if line:
            instrs.append((lineno, line, raw.rstrip()))
    return labels, instrs


def fix_number(tok):
    t = tok.strip()
    try:
        v = int(t, 0)
    except ValueError:
        return tok
    is_hex = t.lower().lstrip("-").startswith("0x")
    if is_hex and (t.startswith("-") or len(t.lstrip("-")) > 6):
        return f"0x{v & 0xFFFF:04x}" if -0x8000 <= v <= 0xFFFF else tok
    if not is_hex and v > 32767:
        return f"0x{v:04x}" if v <= 0xFFFF else tok
    return tok


def tidy(line):
    """one instruction, written so the interpreter's parser takes it"""
    parts = line.split(None, 1)
    op = parts[0].lower()
    if len(parts) == 1:
        return op
    args = [a.strip() for a in parts[1].split(",")]
    base = op[:-1] if op[-1:] in "uh" and op[:-1] in SUFFIX_OK else op
    if base in SUFFIX_OK or base in ("lsl", "lsr", "asr"):
        args[-1] = fix_number(args[-1])
    elif base in ("ld", "st") and len(args) == 2:
        m = re.fullmatch(r"(.*?)\s*\[(.*)\]", args[1])
        if m:
            args[1] = f"{fix_number(m.group(1)) if m.group(1) else ''}[{m.group(2).strip()}]"
    return op + " " + ", ".join(args)


def assemble(text):
    labels, instrs = first_pass(text.splitlines())
    at = {}
    for name, index in labels.items():
        at.setdefault(index, []).append(name)

    raw_words = {}
    out = ["", ".main:"]
    line_of = {}
    for index, (lineno, line, raw) in enumerate(instrs):
        for name in at.get(index, []):
            out.append(f"{name}:")
        parts = line.split(None, 1)
        if parts[0].lower() == ".word":
            if len(parts) != 2:
                raise AsmError(f"line {lineno}: '.word' expects one value  ->  {raw.strip()}")
            try:
                raw_words[index] = int(parts[1], 0) & 0xFFFFFFFF
            except ValueError:
                raise AsmError(f"line {lineno}: bad number '{parts[1]}'  ->  {raw.strip()}")
            line = "nop"
        elif len(parts) == 2 and parts[1].strip() == ".":
            here = f"here_{index}"
            while here in labels:
                here += "_"
            out.append(f"{here}:")
            line = f"{parts[0]} {here}"
        out.append(".encode " + tidy(line))
        line_of[len(out)] = (lineno, raw)

    fd, path = tempfile.mkstemp(suffix=".s", prefix="sr_asm_")
    try:
        with os.fdopen(fd, "w") as f:
            f.write("\n".join(out) + "\n")
        r = subprocess.run([interpreter(), path], capture_output=True, text=True, timeout=20)
    finally:
        os.remove(path)

    words, problems = [], []
    for got in r.stdout.splitlines():
        m = re.match(r"^(.*): (0x[0-9a-f]+|0+)$", got.strip())
        if m:
            words.append(int(m.group(2), 16))
        else:
            problems.append(got.strip())

    if problems or len(words) != len(instrs):
        msg = " / ".join(problems) or "the interpreter stopped early"
        m = re.search(r"line number (\d+)", msg)
        if m and int(m.group(1)) in line_of:
            lineno, raw = line_of[int(m.group(1))]
            raise AsmError(f"line {lineno}: interpreter says: {msg}  ->  {raw.strip()}")
        raise AsmError(f"interpreter says: {msg}")

    for index, w in raw_words.items():
        words[index] = w
    return [(w, raw) for w, (_, _, raw) in zip(words, instrs)]


def main():
    ap = argparse.ArgumentParser(description="SimpleRisc assembler (encoding done by tools/interpreter.c)")
    ap.add_argument("src")
    ap.add_argument("-o", "--out", help="output .hex (default: src with .hex)")
    ap.add_argument("-l", "--listing", action="store_true", help="print a listing")
    a = ap.parse_args()

    with open(a.src) as f:
        try:
            words = assemble(f.read())
        except AsmError as e:
            sys.exit(f"{a.src}: {e}")

    out = a.out or re.sub(r"\.\w+$", "", a.src) + ".hex"
    with open(out, "w") as f:
        for w, raw in words:
            f.write(f"{w:08x}   // {raw.strip()}\n")

    if a.listing:
        for i, (w, raw) in enumerate(words):
            print(f"{i*4:04x}:  {w:08x}   {raw.strip()}")


if __name__ == "__main__":
    main()
