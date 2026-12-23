# Changelog

All notable changes to `hlgrep` are documented in this file.

## [Unreleased]

### Added
- Initial pure-H (`--no-gc`, `@[nogc]`) ripgrep-compatible search utility (`src/main.hln`).
- `Simd[U8, 32]` vectorized two-byte literal matcher, ASCII case-insensitive SIMD scanner, and vectorized newline counter.
- Linear-time `@[nogc]` Thompson NFA regex engine with automatic required-literal prefix acceleration.
- 256 KiB chunked streaming file reader, multi-threaded POSIX directory walker and worker pool, `.gitignore`/hidden/binary filtering, and ripgrep-compatible CLI flags and exit codes.
- Regression test suite (`tests/hlgrep_test.hln`).
