#!/usr/bin/env bash
# Single-shot verification gate for the acativa workspace: format, lint, test.
set -euo pipefail
cd "$(dirname "$0")/.."

cargo fmt --all --check
cargo clippy --locked --workspace --all-targets --all-features -- -D warnings
cargo clippy --locked --workspace --lib --bins --all-features -- -D warnings -D clippy::panic -D clippy::let_underscore_must_use -D clippy::undocumented_unsafe_blocks
for target in native wasm32-unknown-unknown; do
  args=(--locked --no-default-features -p acativa -p acativa-wasm)
  if [[ "$target" != native ]]; then args+=(--target "$target"); fi
  cargo check "${args[@]}"
  cargo clippy "${args[@]}" -- -D warnings
done
cargo test --locked --workspace --all-targets
