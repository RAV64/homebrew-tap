# Homebrew tap

This tap installs [Flectar Mail](https://github.com/flectar/mail) on macOS.
It is not an official Flectar project.

## Install

```sh
brew trust --cask rav64/tap/flectar-mail
brew install --cask rav64/tap/flectar-mail
```

## Update

```sh
brew upgrade
```

A job looks for a new release each day. It updates the cask only if these items are correct:

- the checksum
- the Apple notarization
- the developer signature
