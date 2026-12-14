# Blyx distribution

Platform packaging for the [Blyx Programming Language](https://www.blyx-lang.space/). Each installer retrieves an official versioned archive from the canonical compiler repository and checks its SHA-256 digest. [Compiler downloads](https://github.com/Rahulchaube1/blyxxxx/releases)

## asdf and mise

```sh
asdf plugin add blyx https://github.com/Blyx-Programming-Language/blyx-distribution.git
asdf install blyx 0.6.0
asdf set blyx 0.6.0
blyxc --version
```

The plugin lists published stable hosted compiler tags. The platform must have a matching Linux or macOS release archive. The mise configuration in `packaging/mise/mise.toml` selects exact archives, with per-platform SHA-256 pins.

## Nix and Arch Linux

With Nixpkgs available, run `nix-build -E 'with import <nixpkgs> {}; callPackage ./packaging/nix/default.nix {}'`, then `./result/bin/blyxc --version`. The Nix derivation runs a Blyx program during its install check. For Arch Linux, inspect `packaging/aur/blyx-bin/PKGBUILD` and use `makepkg -si` in that directory. These instructions install from this repository.

## Containers

Run `docker run --rm ghcr.io/blyx-programming-language/blyx:0.6.0 --version`. [Check the public image tests](https://github.com/Blyx-Programming-Language/blyx-distribution/actions/workflows/check-container.yml) for Linux x64 and ARM64.

The release workflow selects the Linux architectures present in the source release's checksum manifest. Each image builds and runs a small Blyx program and verifies the packaged Nest client. Published versioned images are listed in [GitHub Packages](https://github.com/orgs/Blyx-Programming-Language/packages). [Canonical releases and SHA-256 manifests](https://github.com/Rahulchaube1/blyxxxx/releases)

## Source builds for Conda

[The recipe](packaging/conda/recipe.yaml) builds the hosted `blyx` and `blyxc` tools from the official crate and locked dependencies. To try a local build with rattler-build, run `rattler-build build -r packaging/conda/recipe.yaml -c conda-forge -m packaging/variants/linux.yaml` on Linux. For other platforms select `macos.yaml` or `windows.yaml`. This recipe does not include the separate self-hosted compiler binary. Check the [build results](https://github.com/Blyx-Programming-Language/blyx-distribution/actions/workflows/source-distribution.yml) before relying on a platform.

## Native disassembly

[Inspect the machine code of a small example](packaging/compiler-explorer) on Linux x86-64. The test also checks that a malformed declaration reports its line and column.
