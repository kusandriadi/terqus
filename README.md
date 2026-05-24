# terqus

An iPhone SSH client built to run **Claude Code** on a remote machine from your
phone. It opens a real interactive shell over SSH (with a full xterm terminal
emulator) and adds a one-tap **claude** button plus a mobile-friendly key bar
(esc, tab, ctrl, arrows) so the Claude Code TUI is usable on a touchscreen.

Built with Flutter.

## Features

- Full terminal emulator over SSH (PTY-backed interactive shell) via `xterm` + `dartssh2`.
- Saved host profiles with **password** *or* **private key** auth.
- Secrets stored in the platform secure store — **iOS Keychain** (and Android
  EncryptedSharedPreferences) — through `flutter_secure_storage`.
- Quick-key bar for keys an iOS soft keyboard lacks, including a `ctrl` modifier
  and arrow keys.
- One-tap `claude` launcher to start Claude Code on the connected host.

## Project layout

```
lib/
  main.dart                     App entry + theme
  models/ssh_host.dart          Host profile model (+ JSON)
  services/host_store.dart      Keychain-backed persistence
  services/terminal_session.dart SSH connection <-> xterm bridge
  screens/hosts_screen.dart     Saved-hosts list
  screens/host_edit_screen.dart Add/edit host form
  screens/terminal_screen.dart  Terminal view + quick-key bar
test/ssh_host_test.dart         Model unit tests
```

## Requirements

- Flutter SDK (3.44+ / Dart 3.12+ recommended).
- **To build and run on a real iPhone you need a Mac with Xcode** — iOS apps
  cannot be compiled on Linux/Windows. The Dart code, tests, and analysis run on
  any platform.

## Getting started

```bash
flutter pub get
flutter analyze
flutter test
```

Run on a connected device / simulator:

```bash
flutter run                 # pick your device
flutter run -d <deviceId>   # e.g. an iPhone or the iOS simulator (macOS only)
```

To produce an iOS build on macOS, open `ios/Runner.xcworkspace` in Xcode, set
your signing team, then run, or:

```bash
flutter build ios
```

## How it works

1. Add a host (label, host, port, username, and either a password or a pasted
   PEM private key + optional passphrase). It's saved to the Keychain.
2. Tap a host to open the terminal. `terqus` opens an SSH session with a PTY and
   streams it into the xterm view, resizing the remote PTY to match the screen.
3. Tap **claude** to run `claude` on the remote host, then drive the Claude Code
   TUI using the on-screen keyboard plus the quick-key bar.

## Notes

- `claude` (Claude Code) must already be installed and on `PATH` on the remote
  host. The app just launches it over the shell.
- On iOS 14+, connecting to LAN hosts triggers the local-network permission
  prompt; the usage string lives in `ios/Runner/Info.plist`.
