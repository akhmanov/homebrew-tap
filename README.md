# Homebrew tap

Install the current development branch of [Noxlet](https://github.com/akhmanov/noxlet) on macOS. Homebrew installs Rust as a build dependency and compiles the CLI from source.

```sh
brew install --HEAD akhmanov/tap/noxlet
noxlet --version
noxlet guide
```

Update the development build or run the offline installation test:

```sh
brew upgrade --fetch-HEAD akhmanov/tap/noxlet
brew test --HEAD akhmanov/tap/noxlet
```

If another installation takes precedence, check `type -a noxlet` and try `"$(brew --prefix)/bin/noxlet" --version`. To remove the Homebrew copy, run `brew uninstall akhmanov/tap/noxlet`.
