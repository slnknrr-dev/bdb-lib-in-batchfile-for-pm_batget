# bdb

Key=value files for banix: load and save keys by prefix, get, set, delete.

| field | value |
|---|---|
| kind | lib |
| version | 0.1.0 |
| category | lib |
| lib | `bdb` |
| license | MIT |

`:.bdb.load file prefix varprefix` loads every key that starts with `prefix` into variables; `:.bdb.save` writes them back and keeps the other keys. Values keep quotes and special characters.

As a command: `bdb file list [prefix]`, `bdb file get key`, `bdb file set key value`, `bdb file del key`.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install bdb
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).
