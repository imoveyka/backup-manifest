# backup-manifest

Checksum manifests for a home directory, so a restore can be checked before
anything is copied back. Written for the csv-exports backup routine: point it
at a directory, keep the manifest next to the archive, verify later.

## What it does

- walks the root and hashes every regular file with sha256 (or sha1)
- writes `<digest>  <relative path>` lines, one per file, sorted by path
- skips directory names and glob patterns listed under `exclude`
- `verify` recomputes hashes and exits 1 when files changed or vanished
- usage errors exit 2, so a cron wrapper can tell them apart
- summaries print as text, json, or csv for the nightly log scrape

## Usage

```
bin/manifest generate --root ~/exports --config manifest.toml --manifest exports.sha256
bin/manifest verify --root ~/exports --manifest exports.sha256 --format json
```

Sample config:

```toml
algorithm = "sha256"
exclude = [".cache", "*.tmp", "Downloads"]
```

## Caveats

- only regular files are tracked; symlinks and empty dirs are ignored
- the config parser is line based, so keep one key per line and avoid `#`
  inside values
- sha256sum or shasum must be on PATH
- a manifest written with one algorithm will not verify under another

## Tests

```
tests/run_tests.sh
```

Runs the generator against a temp home, tampers with a file, and checks the
drift and missing-file exit codes.
