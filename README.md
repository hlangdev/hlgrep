# hlgrep

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

`hlgrep` is a fast, ripgrep-compatible search tool written in pure H (`--no-gc`, zero garbage collector).

It uses 32-byte SIMD (`Simd[U8, 32]`) scanning for literals and regex prefixes, a linear-time NFA regex engine, 256 KiB chunked reads, and a worker thread pool for directory trees. By default it skips hidden entries, binary files, and `.gitignore` matches.

## Usage

```sh
hlgrep 'with_arena' ./src
hlgrep -F -c 'ERROR fatal_timeout' app.log
hlgrep -i -n 'def .*-> Result' .
hlgrep --files .
```

Common flags: `-F`, `-i`, `-S`, `-w`, `-v`, `-c`, `-l`, `-n`, `-N`, `-H`, `-I`, `-q`, `-m N`, `-e PAT`, `-g GLOB`, `-.`, `-u`, `-a`, `-j N`, `--files`.

## Build & Test

Requires `hlc` (0.5.1+):

```sh
make build
make test
make install
```

Run local benchmarks against GNU `grep`:

```sh
TREE=/path/to/repo ./scripts/bench.sh
```

## License

Apache-2.0. See [LICENSE](LICENSE).
