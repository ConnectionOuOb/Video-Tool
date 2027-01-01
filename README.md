# Video Tool

A Flutter GUI for opening local videos and exporting selected time ranges with FFmpeg.

[繁體中文](README.zh-TW.md)

## Features

- Keep a local list of video files
- Play a video and mark clip sections
- Export a section to a chosen folder without silently overwriting an existing file
- English and Traditional Chinese (繁體中文)

## Clip export

Export uses `-ss START -copyts -i INPUT -t DURATION` with stream copy. Duration is `end - start`. The app rejects a negative timestamp, a zero-length range, and a start time that is not earlier than the end time.

`-ss` before `-i` is a fast seek. `-copyts` keeps the clip timestamps aligned so the saved duration matches the marked range. Stream copy starts on the nearest keyframe, so the saved clip can begin slightly earlier than the marked start. Re-encoding is not used.

If the chosen folder already contains the target file name, the app writes a numbered sibling such as `clip-2.mp4` instead of replacing the original.

## Requirements

- Flutter 3.x
- Windows: bundled FFmpeg in `assets/bin/Windows_x64`
- Linux and macOS: install `ffmpeg` and keep it on `PATH`
- macOS: App Sandbox is disabled so the app can read user-selected videos and run `ffmpeg`

## Setup

```bash
git clone https://github.com/ConnectionOuOb/Video-Tool.git
cd Video-Tool
flutter pub get
flutter run
```

## Build

```bash
flutter build windows
flutter build linux
flutter build macos
```

## Tests

```bash
flutter analyze --no-fatal-infos
flutter test
```

## Branches

- `main`: production
- `dev`: preview

## License

This repository does not currently include a LICENSE file. Bundled FFmpeg binaries keep their own upstream license.
