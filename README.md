# asdf-ctags

[Universal Ctags](https://github.com/universal-ctags/ctags) plugin for the
[asdf](https://asdf-vm.com) version manager.

This plugin **builds ctags from source** using the official release tags
published at <https://github.com/universal-ctags/ctags>.

## Dependencies

Universal Ctags' release tarballs ship `Makefile.am` but no generated
`./configure`, so the autotools build system is regenerated at install time.
You need the following on `PATH`:

- `autoconf`
- `automake`
- `pkg-config`
- `make`
- a C compiler (`gcc` or `clang`)

Install them with:

```shell
# macOS
brew install autoconf automake pkg-config

# Debian / Ubuntu
sudo apt-get install autoconf automake pkg-config gcc make
```

Optional libraries (e.g. `libjansson` for `--output-format=json`, `libxml2`,
`libyaml`) are auto-detected by `./configure` when present.

`curl` and `git` are required by the plugin itself.

## Install

```shell
asdf plugin add ctags https://github.com/<you>/asdf-ctags.git
```

## Usage

```shell
# List installable versions
asdf list all ctags

# Install the latest stable release
asdf install ctags latest
asdf global ctags latest

# Install a specific release
asdf install ctags 6.2.1

# Install a weekly snapshot
asdf install ctags p6.2.20260531.0

# Verify
ctags --version
```

### Versions

- **Stable releases** are exposed without the leading `v` (e.g. `6.2.1`,
  which maps to the upstream tag `v6.2.1`).
- **Weekly snapshots** are kept verbatim with their `p` prefix (e.g.
  `p6.2.20260531.0`). `asdf latest ctags` only returns stable releases.

## Configuration

| Variable                    | Purpose                                            |
| --------------------------- | -------------------------------------------------- |
| `CTAGS_CONFIGURE_OPTIONS`   | Extra flags passed to `./configure`.               |
| `GITHUB_API_TOKEN`          | Sent as a bearer token to avoid GitHub rate limits.|

Example:

```shell
CTAGS_CONFIGURE_OPTIONS="--disable-external-sort" asdf install ctags 6.2.1
```

## License

MIT — see [LICENSE](LICENSE).
