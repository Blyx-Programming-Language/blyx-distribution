# Inspect a native Blyx program

This local prototype targets the self-hosted x86-64 Linux backend in Blyx 0.6.0. Install the [release archive](https://github.com/Rahulchaube1/blyxxxx/releases/tag/v0.6.0) including its sibling compiler executables. Put its directory on PATH. Python 3, Bash, GNU coreutils and GNU binutils are required.

```sh
bash inspect.sh square.blyx
```

The example computes the square of 7. The script checks and compiles a local file, then disassembles the executable load segment starting at the entry point. The output has no section table. Ordinary `objdump -d` therefore finds no instructions. The printed range can include runtime code, padding and literal data. It has no source-line attribution. The script never runs the generated binary.

Use trusted examples only. A timeout, memory and output limits bound this demonstration. A public service would also require its own isolated compiler sandbox, restricted filesystem and network access, and validation of all flags. This demonstration runs locally. It does not register a compiler on godbolt.org.
