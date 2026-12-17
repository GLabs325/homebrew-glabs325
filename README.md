# Homebrew tap for GLabs325

Mac apps for developers, published by [GLabs325](https://glabs325.com).

| App | What it does | Install |
| --- | --- | --- |
| [Ramille](https://ramille.app) | A Git client for Mac that shows what you are about to push and the conflicts to expect, before you do it. | `brew install --cask glabs325/glabs325/ramille` |
| [LocalePilot](https://localepilot.app) | A Mac app that translates your app's ARB, i18next JSON and String Catalog files and checks placeholders and plurals before export. | `brew install --cask glabs325/glabs325/localepilot` |
| [LocalePilot CLI](https://localepilot.app) | A free command-line check for localization files (placeholders, plurals, missing keys), on Mac (Apple silicon) and Linux. | `brew install glabs325/glabs325/localepilot-cli` |

Both apps are commercial software with a free 14-day trial (14 days of use, no credit card). Prices, licenses and requirements are on each app's website.

## Requirements

- [Homebrew](https://brew.sh) on a Mac.
- Ramille needs macOS 12 or later. LocalePilot needs macOS 13 or later.

## Trust (Homebrew 6 and later)

Homebrew asks you to trust third-party taps. Installing by full name, as in the table above, trusts only that cask. If you add the tap first with `brew tap glabs325/glabs325`, trust the cask you want before installing it:

```sh
brew trust --cask glabs325/glabs325/ramille
brew trust --cask glabs325/glabs325/localepilot
```

## Updates

Both apps update themselves through Sparkle. Homebrew also tracks new versions: `brew upgrade --cask ramille` or `brew upgrade --cask localepilot` installs the latest release announced by each app's update feed.

## Uninstall

```sh
brew uninstall --cask ramille
brew uninstall --cask localepilot
```

Add `--zap` to also remove the app's local data.

## Where the downloads come from

The casks download the signed and notarized disk images from [ramille.app](https://ramille.app) and [localepilot.app](https://localepilot.app). The CLI archives come from localepilot.app too. This repository contains only the cask and formula files.

## For maintainers

The casks follow the releases automatically. Twice a day, a GitHub Action (`.github/workflows/update-casks.yml`) runs `scripts/check-updates.sh`. It reads each app's update feed (the Sparkle appcast) and changes a cask when the feed announces a newer stable version. If the minimum macOS version changes, it stops with an error and asks for a manual review.

The same workflow then runs `scripts/check-cli.sh` for the `localepilot-cli` formula. The CLI shares the app's version but is released separately: the formula changes only once its three archives are online.

You can run the same check by hand, or update one cask yourself:

```sh
scripts/check-updates.sh
scripts/update-cask.sh ramille 1.0.1 1000123   # version, then build number (tag v1.0.1-b1000123)
scripts/update-cask.sh localepilot 1.0.1       # tag v1.0.1
scripts/check-cli.sh
scripts/update-cli.sh 1.1.1
```

The scripts need a Mac. They download the published files, check that the disk images and the macOS CLI are signed by GLabs325 and notarized by Apple, compute the SHA-256 and rewrite the version and checksum lines. The Linux archives are not signed: only their checksum is computed. The scripts never run what they download and never commit by hand: review `git diff` before committing.

If the Actions tab shows the workflow as disabled (GitHub does that after 60 days without activity in a public repository), enable it again there.

## Contact

[ramille@glabs325.com](mailto:ramille@glabs325.com) · [localepilot@glabs325.com](mailto:localepilot@glabs325.com)
