# Choioki

<p align="center">
  <img src="assets/hero.svg" alt="Choioki — a macOS menu bar shelf. Drag in, collect, drag out." width="100%">
</p>

A macOS menu bar shelf for temporarily holding files, inspired by Yoink and
Dropover. Drag files in from anywhere, collect them, then drag them out
together to a new place.

日本語版: [README.ja.md](README.ja.md)

## Features

- Lives in the menu bar with no Dock icon. Click the icon to open the shelf.
- Drag files into the shelf. They are copied to a temporary folder, so moving,
  renaming, or deleting the original never breaks the shelf.
- Drag one or several items out to Finder or another app at once. Items are
  copied out and stay on the shelf.
- QuickLook thumbnails for items.
- Multiple stacks (tabs) to keep different tasks separate.
- Delete items individually (hover and click ×, or select and press Delete),
  or clear the active stack.

## Requirements

- macOS 26 (Tahoe) or later

## Install

Download `Choioki.dmg` from the Releases page, open it, and drag Choioki into
Applications. The app is ad-hoc signed and not notarized, so on first launch
macOS Gatekeeper asks you to confirm: right-click the app and choose Open (or
allow it under System Settings > Privacy & Security). After the first launch it
opens normally.

## Build from source

Requires Xcode 26 / Swift 6.3 and [`just`](https://github.com/casey/just).

```sh
just test     # run unit tests
just build    # debug build
just run      # launch from source (resides in the menu bar; Ctrl-C to stop)
just bundle   # release build -> dist/Choioki.app (ad-hoc signed)
just dist     # also package dist/Choioki.dmg for distribution
```

Note: localization is read from the bundled `.app`, so `just run` shows the
English source strings; build with `just bundle` to see the system language.

## Usage

- Click the menu bar icon to open or close the shelf.
- Drag files onto the shelf to add them.
- Click a tile (Cmd or Shift click for several) and drag to Finder to copy them
  out.
- Hover a tile and click × to delete it, or select tiles and press Delete. The
  trash button clears the active stack.
- Use the tabs to switch stacks. The + button adds a stack; right-click a tab to
  remove it.
- Right-click the menu bar icon to quit.

## Project layout

- `Sources/ChoiokiCore` — testable logic (item store, stacks). No UI.
- `Sources/Choioki` — the AppKit and SwiftUI app (menu bar, shelf, drag and drop).
- `Tests/ChoiokiCoreTests` — unit tests.

## Status

Personal project. Items and stacks are kept in memory and a temporary folder;
they reset when the app restarts.

## License

MIT — see [LICENSE](LICENSE).
