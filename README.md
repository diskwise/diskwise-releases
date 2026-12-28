# diskwise

**Know what's safe to delete.** diskwise finds disk space you can get back on your Mac, tells you why each item is safe to remove, and moves only what you pick to the Trash.

Free to use. macOS only, for Apple Silicon and Intel. Built in Rust.

**[See the website](https://diskwise.github.io/)** for the video, a small demo and more screens.

<a href="https://diskwise.github.io/"><picture><source media="(prefers-color-scheme: dark)" srcset="https://diskwise.github.io/assets/report-dark.jpg"><img src="https://diskwise.github.io/assets/report.jpg" alt="The diskwise report screen: items grouped by label, with sizes and reasons. Demo data." width="720"></picture></a>

## Install

```sh
/usr/bin/curl -fsSL https://raw.githubusercontent.com/diskwise/diskwise-releases/HEAD/install.sh | sh
```

This downloads the latest release, verifies its checksum and puts one file, `diskwise`, in `~/.local/bin`. It doesn't use sudo. If that folder isn't on your PATH, the installer prints the line to add. You can [read the script](install.sh) first.

Run the same command again to update.

**If it fails with a certificate or "download failed" error:** the command uses the macOS `curl` on purpose, because other copies (Anaconda, Homebrew) often don't trust the certificates that antivirus or company VPNs add. If it still fails, turn the VPN or web-shield off for a minute and run it again, or download the `.tar.gz` for your chip from the [releases page](https://github.com/diskwise/diskwise-releases/releases/latest), unpack it, and copy `diskwise` anywhere on your PATH. Never use `curl -k`.

## Use

```sh
diskwise ui
```

This prints a local address. Open it in your browser, choose a folder to scan, review the results, and move what you pick to the Trash.

If you prefer the terminal:

```sh
diskwise report ~/Downloads            # show what could go, and why
diskwise clean ~/Downloads --dry-run   # list what would move, change nothing
diskwise clean ~/Downloads             # review, type yes, items go to the Trash
diskwise restore                       # list what was moved; add numbers or --all to put items back
```

## What the labels mean

| Label | Meaning |
| --- | --- |
| **Safe** | Can be rebuilt or downloaded again, such as caches, build output and old installers |
| **Check** | Might matter to you, such as Xcode archives, AI models and data exports. Look before you remove it |
| **Keep** | Leave it alone |

It looks for leftovers from Xcode, Homebrew, npm, pnpm, pip, uv, Gradle, Rust, Playwright and Puppeteer, as well as app caches, old installers and duplicate downloads.

## What it will not do

- **Read your files.** It looks at names, sizes and dates only, never file contents.
- **Go online.** It sends nothing over the network. The browser screen is served from your own Mac.
- **Delete for good.** Items go to the Trash, and diskwise never empties it. The space comes back when you empty the Trash yourself.

## Download by hand

Not comfortable with the terminal? [Download for Mac](https://github.com/diskwise/diskwise-releases/releases/latest/download/Diskwise-mac.zip), unzip it, drag **Diskwise** to your Applications folder and double-click it. Your browser opens with diskwise; press **Quit** (top right) when you are done, or just close the tab and it stops after a few minutes. It includes both Apple Silicon and Intel builds. The first time, macOS may ask you to choose **Open Anyway** in System Settings > Privacy & Security.

Or get just the program:

Get the file for your Mac from the [latest release](https://github.com/diskwise/diskwise-releases/releases/latest): `aarch64` for Apple Silicon, `x86_64` for Intel. Each has a `.sha256` file for checking the download.

diskwise isn't signed with an Apple developer certificate yet, so macOS may block a copy you downloaded in a browser. If it does, go to System Settings > Privacy & Security and choose **Open Anyway**.

## Uninstall

```sh
rm ~/.local/bin/diskwise
```

The list of items it moved is kept in `~/Library/Application Support/diskwise`. You can delete that folder too, but `diskwise restore` needs it.

## Problems and licence

Found a problem? [Open an issue](https://github.com/diskwise/diskwise-releases/issues).

Free for personal and internal business use, not to be redistributed. The full licence is inside each download. The source code is private.
