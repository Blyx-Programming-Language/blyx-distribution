#!/usr/bin/env bash
set -euo pipefail
export CARGO_PROFILE_RELEASE_STRIP=symbols
cargo install --locked --no-track --root "$PREFIX" --path . --bins
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
