```text
VELVET
+-- provider pack
```

# Velvet Provider Pack

[![License: MIT](https://img.shields.io/badge/license-MIT-5C1420.svg)](LICENSE)
[![ABI: MoonBit WIT v1/v2](https://img.shields.io/badge/ABI-MoonBit%20WIT%20v1%2Fv2-1C1815.svg)](wit/velvet-provider-v2.wit)

Optional companion scraper and debrid plugins for [Velvet Brain](https://github.com/getvelvet/velvet). Core Velvet ships TMDb, Trakt, and AniList. Install this pack alongside them, then connect your debrid account in Velvet's setup sheet or CLI.

| Plugins | Role | What they do |
| --- | --- | --- |
| `torrentio`, `comet`, `torz` | Scraper (`v1`) | Find streams for movies and TV |
| `seadex`, `nyaa` | Scraper (`v2`) | Find anime releases and community curation picks |
| `realdebrid`, `premiumize`, `torbox` | Debrid (`v2`) | Check cache availability and resolve a file for playback |

## Install in Velvet Brain

Run this on the Brain host with the same config and user as the service:

```sh
velvet-brain plugin install https://github.com/getvelvet/provider-pack/releases/latest/download/velvet-provider-pack.tar.gz
```

Velvet fetches the sibling `SHA256SUMS.txt` automatically, verifies the archive in constant time before extracting anything, pre-validates every component in a zero-network Wasmtime host, installs them into `brain.plugins_dir`, and hot-reloads a running local Brain when its admin token is available.

Useful variations:

- **Specific config:** add `--config /path/to/velvet.toml` if your service uses a non-default config file.
- **Docker:** run `docker compose exec velvet velvet plugin install https://github.com/getvelvet/provider-pack/releases/latest/download/velvet-provider-pack.tar.gz`.
- **Single plugin:** pass an individual `.component.wasm` URL (for example `.../releases/latest/download/realdebrid.component.wasm`).
- **Local archive or explicit digest:** pass a local file path (`dist/velvet-provider-pack.tar.gz`) and optionally `--sha256 <HEX>`.
- **Inspect or remove:** `velvet-brain plugin list --json` shows installed and loaded plugins; `velvet-brain plugin remove <id>` removes one by filename stem.

Provider credentials are managed separately in Velvet's setup sheet (`velvet-brain setup-url`) or device-code CLI (`velvet-brain auth realdebrid`).

## Build from source

Install `moon`, `wit-bindgen` (with MoonBit support), and `wasm-tools`. Exact pinned toolchain versions and SHA-256 digests are in [`.github/workflows/ci.yml`](.github/workflows/ci.yml).

```sh
./build.sh
./package.sh
```

- `./build.sh` compiles the eight shipping components into `dist/` and two frozen v1 compatibility test builds (`realdebrid-v1`, `premiumize-v1`) into `dist/v1/`.
- `./build.sh --prod-only` builds only the eight shipping components.
- `./package.sh` creates `dist/velvet-provider-pack.tar.gz` (the eight components plus `LICENSE`) and `dist/SHA256SUMS.txt` (checksums for every component and the archive).
- Builds are size-budgeted and cached by a SHA-256 fingerprint of the sources and toolchain.

## Running Velvet integration tests against this pack

From a `getvelvet/velvet` checkout, point `VELVET_PROVIDER_PACK_DIR` at this repo's built `dist/` directory:

```sh
VELVET_PROVIDER_PACK_DIR=/path/to/provider-pack/dist \
VELVET_REQUIRE_PROVIDER_PACK=1 \
  cargo test -p velvet-plugins
```

## Syncing Velvet's WIT contract and shared helpers

This repository is standalone and ships its own MIT-licensed copies of `wit/`, `common/`, and `build-component.sh`. When Velvet updates `wit/` or `plugins/common/`, sync or check parity from a local `velvet` checkout:

```sh
./scripts/sync-velvet-abi.sh --check /path/to/velvet
./scripts/sync-velvet-abi.sh /path/to/velvet
./build.sh && ./package.sh
```

## License

All files in this repository are licensed under the [MIT License](LICENSE).
