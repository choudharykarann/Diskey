# Contributing to Diskey

Thanks for helping. Diskey moves files on people's Macs, so the bar for changes is "safe first, then useful".

## Getting set up

```sh
git clone https://github.com/choudharykarann/Diskey.git
cd Diskey
git config core.hooksPath .githooks   # refuses commits that would fail the formatting check
sh run-diskey.sh                      # builds and opens the app
```

Requirements are listed in the [README](README.md#build-and-run).

## Before you open a pull request

Run what CI runs:

```sh
cargo fmt --all -- --check
cargo test --workspace --locked
cargo clippy --workspace --all-targets --locked -- -D warnings
swift test --disable-sandbox --jobs 2
```

Then check that your change:

- has a test when it changes what gets found, selected, or moved;
- keeps the description honest about what was and was not verified;
- uses a commit title in the usual `type: summary` form (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `style:`).

## Rules that are not up for negotiation

These protect users' files. A change that weakens one will not be merged without a very good reason and a discussion first.

1. **Tests never touch real data.** Use temporary fixture folders and fixture apps. Never run removal, uninstall, or Trash code against installed apps or personal files, including your own.
2. **A report is not permission.** Scan reports, saved results, and search hits are evidence for display. Removal must go through a fresh review that rechecks location, ownership, file identity, and running apps.
3. **When ownership is uncertain, keep the file.** Shared containers, app groups, and name-only matches stay protected.
4. **No permanent deletion in the engine.** It moves items to recovery and to the macOS Trash.
5. **No root helper and no running of third-party uninstall scripts.**
6. **No network access.** Diskey does not connect to anything.
7. **No `unsafe` Rust.** The engine forbids it.

## Adding a cleanup rule

Rules live in [`DiskeyEngine/rules/macos.json`](DiskeyEngine/rules/macos.json). A good rule:

- names a folder the owning app or tool recreates by itself, not settings, documents, or databases;
- is as narrow as possible (a specific cache folder, not its parent);
- says in plain words what the folder is and what happens after it is removed;
- comes with a test fixture showing it matches what it should and nothing else.

Say in the pull request how you know the folder is safe to remove: the vendor's documentation, the tool's own cache command, or what you observed.

## Code style

- Swift: follow the surrounding code; native SwiftUI and AppKit controls, SF Symbols, plain wording in the interface.
- Rust: `cargo fmt` and `cargo clippy` with warnings denied.
- Comments explain a non-obvious reason or an invariant. Do not narrate what the code does.

## Other people's code

Only contribute code you wrote or have the right to submit under GPL-3.0. If you bring in code or rules from another project, say where it came from and check that its license is compatible. Do not paste code from closed source cleaners.

## Reporting bugs

Use the bug report template. For anything where Diskey selected or removed something it should not have, see [SECURITY.md](SECURITY.md) and report it privately first.

By contributing you agree that your contribution is licensed under the [GNU General Public License v3.0](LICENSE), and that you will follow the [Code of Conduct](CODE_OF_CONDUCT.md).
