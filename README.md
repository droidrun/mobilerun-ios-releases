# mobilerun-ios

Bridge a local iPhone to the [Mobilerun](https://mobilerun.ai) cloud over a
single websocket — control real iOS devices with natural-language automation
from the mobilerun framework.

This repository hosts the release binaries for the `mobilerun-ios` CLI
(macOS and Linux, amd64/arm64). Source is developed in a private repository;
releases, checksums, and installers are published here.

## Install

Homebrew (macOS / Linux):

```sh
brew install droidrun/tap/mobilerun-ios
```

Install script:

```sh
curl -fsSL https://github.com/droidrun/mobilerun-ios-releases/releases/latest/download/install.sh | sh
```

Newest prerelease (release-candidate builds):

```sh
curl -fsSL https://raw.githubusercontent.com/droidrun/mobilerun-ios-releases/main/install-preview.sh | sh
```

Every release ships `SHA256SUMS`; the install scripts verify checksums
before installing.

## Docs

- [Connect an iPhone guide](https://docs.mobilerun.ai/guides/connect-iphone)
- [mobilerun.ai](https://mobilerun.ai)
