#!/usr/bin/env bash
# Local demonstration for trusted, single-file examples on Linux x86-64.
# Prints disassembly only. No program execution or source-line mapping.
set -euo pipefail
[[ $# == 1 && -f "$1" ]] || { echo 'Usage: inspect.sh example.blyx' >&2; exit 2; }
compiler=$(command -v blyx)
compiler=$(realpath "$compiler")
[[ "$("$compiler" --version)" == "blyx 0.6.0" ]] || { echo 'Expected Blyx 0.6.0' >&2; exit 2; }
dir=$(mktemp -d)
trap 'rm -rf -- "$dir"' EXIT
cp -- "$1" "$dir/input.blyx"
cd "$dir"
ulimit -v 524288
ulimit -t 6
ulimit -f 8192
if ! timeout 8 "$compiler" check input.blyx >check.log 2>&1; then
    # Convert the compiler's two-line diagnostics to file:line:column: message.
    if grep -q 'input.blyx:[0-9]' check.log; then
        awk '/^error/ {msg=$0} /--> input.blyx:/ {print $2 ": " msg}' check.log >&2
    else
        cat check.log >&2
    fi
    exit 1
fi
timeout 8 "$compiler" build input.blyx --backend selfhost -o program >&2
# This backend emits PT_LOAD segments without a section table. Locate the
# instruction entry using the program headers, without assuming a fixed offset.
python3 - <<'PY'
from pathlib import Path
from struct import unpack_from
data = Path("program").read_bytes()
if data[:6] != b"\x7fELF\x02\x01" or unpack_from("<H", data, 18)[0] != 62:
    raise SystemExit("Expected a little-endian x86-64 ELF")
entry, phoff = unpack_from("<QQ", data, 24)
stride, count = unpack_from("<HH", data, 54)
for i in range(count):
    kind, flags, offset, addr, _, size = unpack_from("<IIQQQQ", data, phoff + stride * i)
    if kind == 1 and flags & 1 and addr <= entry < addr + size and offset + size <= len(data):
        Path("code").write_bytes(data[offset + entry - addr : offset + size])
        Path("addr").write_text(hex(entry))
        break
else:
    raise SystemExit("No executable segment containing the entry point")
PY
objdump -D -b binary -m i386:x86-64 -M intel --adjust-vma="$(cat addr)" code
