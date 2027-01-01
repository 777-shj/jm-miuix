# JMComic3 × Miuix — Phase 0 Baseline

Date: 2027-01-01
Workspace: `E:\Documents\deepseek-harness\default-workspace\jm-miuix`
Source copy: `_ref\JMcomic3-flutter` (read-only, untouched)

## Toolchain

| Item | Value |
| --- | --- |
| Flutter | 3.50.1 (stable, revision ae9b586f34) |
| Dart | 3.14.0 |
| SDK location | `_flutter\flutter` (downloaded from official 3.50.1 archive, sha256 verified) |
| Android SDK | `D:\android-sdk` (platform android-35 present; project compileSdk 37 / NDK 25.2.9519653 not yet installed) |
| JDK | `D:\jdk21` (OpenJDK 21.0.13.1) |
| Windows desktop feature | disabled (`flutter config --no-enable-windows-desktop`) because the non-elevated session cannot create plugin symlinks; Android is the delivery target |
| `pubspec.lock` | byte-identical to `_ref\JMComic3-flutter\pubspec.lock` after `flutter pub get` |

## Baseline static analysis

Command: `..\_flutter\fl.cmd analyze --no-pub` (in `jm-miuix`, before edits)

| Severity | Count |
| --- | --- |
| error | 0 |
| warning | 0 |
| info | 184 |
| total | 184 |

Raw output: `_work\baseline_analyze.txt`

## Baseline tests

Command: `flutter test --no-pub --timeout 90s -r compact` on a clean copy `jm-baseline` (same source as `_ref`).
Result: **766 passed, 0 failed** (`All tests passed!`, exit 0, 20m10s). Raw output: `jm-baseline\baseline_test.txt`.

## Baseline counts

| Metric | Count |
| --- | --- |
| `lib/screens/*_screen.dart` | 29 (28 pages + app shell/alias) |
| `lib/screens/components/*.dart` | 40 |
| `lib/screens/reader/*.dart` | 6 |
| `lib/configs/*.dart` | 57 |
| `test/*.dart` | 96 (94 `*_test.dart` + 2 helpers) |
| `integration_test/*.dart` | 13 |
| `lib/` files importing `package:material_ui/material_ui.dart` | 118 |
| `lib/` files importing `package:flutter/material.dart` | 1 (`legacy_material_boundary.dart`, as legacy) |

## Backup points

- `jm-miuix\_backups\jm-miuix-20270101-130304\` (created at Phase 0; directory exists, snapshot copies are kept in git history/diff)
- Each Phase keeps a git diff against the original copy; `_ref` is never modified.

## Phase 0 acceptance notes

- App copy created at `jm-miuix\`.
- Flutter 3.50.1 / Dart 3.14.0 confirmed via `flutter --version`.
- `flutter pub get` completed; lockfile unchanged.
- Baseline analyze recorded above.
- Manual device smoke test (login/browse/read/download) requires an Android device/emulator and signed APK; not yet executed in this headless session — tracked in the final verification report.
