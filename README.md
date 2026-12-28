# Homebrew tap

Install the latest packaged [Noxlet](https://github.com/akhmanov/noxlet) release on Apple Silicon, Linux ARM64 or Linux x86-64. The stable formula downloads one verified archive and does not require Rust.

```sh
brew install akhmanov/tap/noxlet
noxlet --version
noxlet guide
```

Update or run the offline installation test:

```sh
brew upgrade akhmanov/tap/noxlet
brew test akhmanov/tap/noxlet
```

If another installation takes precedence, check `type -a noxlet` and try `"$(brew --prefix)/bin/noxlet" --version`. To remove the Homebrew copy, run `brew uninstall akhmanov/tap/noxlet`.

For development only, `brew install --HEAD akhmanov/tap/noxlet` compiles `main` and requires Rust. Use `brew upgrade --fetch-HEAD akhmanov/tap/noxlet` to update that build.

The [refresh workflow](https://github.com/akhmanov/homebrew-tap/actions/workflows/test.yml) checks the latest stable GitHub Release daily and on manual dispatch. It verifies all three archives and their checksum files and tests installation before committing a newer version. Prereleases are excluded.
