<p align="center">
  <img src="assets/icon.png" width="128" height="128" alt="Diskey icon">
</p>

<h1 align="center">Diskey</h1>

<p align="center">
  A free, open source storage cleaner and app uninstaller for macOS.<br>
  See what is using your disk, decide what goes, and get it back if you change your mind.
</p>

<p align="center">
  <a href="https://github.com/choudharykarann/Diskey/actions/workflows/diskey-engine.yml"><img src="https://github.com/choudharykarann/Diskey/actions/workflows/diskey-engine.yml/badge.svg" alt="Build status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/macOS-13%2B-lightgrey.svg" alt="macOS 13 or later">
  <img src="https://img.shields.io/badge/Swift-5.9-orange.svg" alt="Swift 5.9">
  <img src="https://img.shields.io/badge/Rust-2024%20edition-brown.svg" alt="Rust 2024 edition">
</p>

<p align="center">
  <img src="assets/screenshots/overview.png" width="820" alt="Diskey overview: one button to scan the Mac, with summary cards for cleanup, system data and applications">
</p>

> [!IMPORTANT]
> Diskey is early software. There is no signed, notarized download yet, so for now you build it from source. It moves files on your Mac, so read [How Diskey keeps your files safe](#how-diskey-keeps-your-files-safe) and [Known limits](#known-limits) before you rely on it.

## Why Diskey

Mac cleaners tend to be expensive, closed, and vague about what they remove. Diskey is the opposite on purpose:

- **Nothing leaves your Mac.** Diskey makes no network connections. There is no account, telemetry, or update check.
- **Nothing is removed without you.** Scanning only reads. Every removal goes through a review that shows the exact paths.
- **Removals are reversible.** Caches and uninstalled apps move to a recovery area first, and from there to the macOS Trash. The engine has no permanent delete.
- **The code is all here.** A native SwiftUI app on top of a Rust engine with no `unsafe` code, which you can read, build, and test yourself.

## What it does

| | |
| --- | --- |
| <img src="assets/screenshots/cleanup.png" width="460" alt="Cleanup screen listing cache folders with sizes"> | **Cleanup**<br>Finds caches from apps and developer tools that can be recreated. Each one is checked against a curated rule, the app that owns it, and whether that app is running. **Select Safe Items** picks only what Diskey can move and restore. |
| <img src="assets/screenshots/applications.png" width="460" alt="Applications screen listing installed apps"> | **Applications**<br>Uninstalls an app together with the files that provably belong to it. Settings and data are yours to tick; files shared with other apps, and matches by name only, are kept. Apps built into macOS are protected. |
| <img src="assets/screenshots/space-explorer.png" width="460" alt="Space Explorer showing folders with size bars"> | **Space Explorer**<br>Browse any folder by size, with a bar showing each item's share. After the first scan, only folders that changed are scanned again. |
| <img src="assets/screenshots/system-data.png" width="460" alt="System Data screen breaking storage into groups"> | **System Data**<br>Breaks down the storage macOS lumps together as "System Data": caches, logs, app support, developer folders, and containers. |

More tools in the sidebar:

- **Leftovers** finds files left behind by apps you already removed.
- **Project Builds** lists folders your coding projects can recreate, such as `node_modules`, Rust `target`, Swift `.build`, `.next`, CocoaPods `Pods`, and Python virtual environments. Your code is never touched.
- **Large Items** surfaces old installers, AI models, backups, and virtual machines. Nothing is selected for you.
- **Duplicate Files** groups identical files by size, a hash, and then a byte-by-byte comparison. At least one copy in each group is always kept.
- **File Search** uses Spotlight to find files and apps by name, with a deeper folder search when you ask for one.
- **Trash** reviews your Trash and permanently deletes the items you confirm.

## How Diskey keeps your files safe

A cleaner earns trust by what it refuses to do. These rules are enforced in the engine and covered by its tests:

- **Finding, measuring, reviewing, and moving are separate steps.** A scan report, a saved result, or a search hit can never authorize a removal by itself.
- **Everything is checked again right before a move:** the location, who owns it, that the file is the same one that was scanned, and whether its app is running.
- **Review plans are single use and expire** after ten minutes. An old approval cannot be replayed.
- **Symbolic links are not followed** into unrelated data, and files that were swapped after the scan are rejected.
- **Unclear ownership means keep.** Shared containers, app groups, and name-only matches are shown but not removed.
- **Running apps block removal** of their own files.
- **Moves are journaled.** Recovery records survive a crash or restart, and restoring never overwrites an existing file.
- **No root helper.** Diskey never asks for an administrator password and never runs an app's uninstall scripts. Apps that need their vendor's uninstaller are pointed there.

The one place files are permanently deleted is the **Trash** screen, which is separate from the engine, shows the path, and asks you to confirm each time.

Sizes are reported honestly. Diskey tells you when a measurement is incomplete, and items in Recovery or Trash still use disk space until you empty the Trash.

## Privacy

Diskey reads file names, sizes, and app metadata on your Mac and keeps the results on your Mac.

- Scan results are saved in `~/Library/Application Support/Diskey/Snapshots` so the app opens with your last results. Turn this off, or clear it, in Settings.
- Recovery data lives in `~/Library/Application Support/DiskeyEngine`.
- Diskey works without extra permissions, but macOS hides the Trash and files in Downloads, Desktop, and Documents from apps without **Full Disk Access**. Grant it in System Settings → Privacy & Security → Full Disk Access if you want the Trash screen and complete search results.

## Build and run

You need:

- macOS 13 or later
- Xcode 15 or later (the Swift tests need full Xcode, not only the Command Line Tools)
- A current stable [Rust toolchain](https://rustup.rs) (1.85 or later)

```sh
git clone https://github.com/choudharykarann/Diskey.git
cd Diskey
sh run-diskey.sh
```

The script builds the Swift app and the Rust engine, assembles `Diskey.app` in `~/Applications`, signs it, and opens it. Set `DISKEY_APP_DIR` to stage it somewhere else.

**Signing.** macOS ties permissions such as Full Disk Access to an app's signature. The script signs with the first "Apple Development" certificate in your keychain, or with the identity named in `DISKEY_SIGN_IDENTITY`. Without a certificate it falls back to an ad hoc signature, which works but makes macOS forget granted permissions on every rebuild. A free Apple ID can create a development certificate in Xcode → Settings → Accounts → Manage Certificates.

Diskey is developed and tested on Apple silicon. Building on Intel Macs should work but is not tested.

## Tests

```sh
cargo test --workspace --locked
cargo fmt --all -- --check
cargo clippy --workspace --all-targets --locked -- -D warnings
swift test --disable-sandbox --jobs 2
```

The tests create temporary fixture folders and apps. They never touch your installed apps or personal files, and contributions must keep it that way.

## How it is built

```text
Sources/Diskey              SwiftUI app: screens, navigation, saved results
Sources/DiskeyCore          Shared Swift logic: engine client, search, folder scanning, Trash
Sources/DiskeyNativeBridge  Small helper for macOS-only facts: signatures, running apps, native Trash
DiskeyEngine                Rust engine: discovery, ownership, review plans, recovery, uninstall
DiskeyEngine/rules          The curated cache rules the Cleanup screen relies on
```

The app talks to the engine as a separate process over JSON lines, so the part that moves files is small, has no user interface, and can be tested on its own. The engine also works as a command line tool; see [DiskeyEngine/README.md](DiskeyEngine/README.md).

## Known limits

- No prebuilt download, automatic updates, or Mac App Store version.
- The uninstaller finds files through bundle identifiers, containers, app groups, and registration data. Apps that store data in unusual places will leave files behind, and Diskey will not guess.
- Privileged helpers, system extensions, and other users' data are reported for manual removal, not removed.
- Uninstalling an app that lives on a different volume from your home folder is not supported.
- Cleanup rules cover common apps and developer tools, not everything.
- Only macOS is supported.
- Diskey has not been benchmarked against other cleaners, and we make no claim that it finds more or is safer than any of them.

## Contributing

Bug reports, new cleanup rules, and fixes are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md). Please report anything that could remove the wrong file through the private channel described in [SECURITY.md](SECURITY.md).

## License

Diskey is free software, released under the [GNU General Public License v3.0](LICENSE). You may use, study, share, and change it; if you distribute a changed version, you must share its source under the same license. It comes with no warranty.
