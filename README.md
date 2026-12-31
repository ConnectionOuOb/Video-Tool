# Video Tool

A Flutter GUI for opening local videos and exporting selected time ranges with FFmpeg.

## Features

- Keep a local list of video files
- Play a video and mark clip sections
- Export a section to a chosen folder
- English and Traditional Chinese (繁體中文)

## Requirements

- Flutter 3.x
- Windows: bundled FFmpeg in `assets/bin/Windows_x64`
- Linux and macOS: install `ffmpeg` and keep it on `PATH`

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
flutter analyze
flutter test
```

## Branches

- `main`: production
- `dev`: preview

## License

This repository does not currently include a LICENSE file. Bundled FFmpeg binaries keep their own upstream license.

---

# 影片處理工具

以 Flutter 製作的圖形介面，可開啟本機影片，並用 FFmpeg 匯出選定的時間區段。

## 功能

- 保存本機影片清單
- 播放影片並標記剪輯區段
- 將區段匯出到指定資料夾
- 英文與繁體中文

## 需求

- Flutter 3.x
- Windows：使用 `assets/bin/Windows_x64` 內建的 FFmpeg
- Linux 與 macOS：請自行安裝 `ffmpeg`，並放在 `PATH`

## 安裝

```bash
git clone https://github.com/ConnectionOuOb/Video-Tool.git
cd Video-Tool
flutter pub get
flutter run
```

## 建置

```bash
flutter build windows
flutter build linux
flutter build macos
```

## 測試

```bash
flutter analyze
flutter test
```

## 分支

- `main`：正式版
- `dev`：預覽版

## 授權

本儲存庫目前沒有 LICENSE 檔案。內建的 FFmpeg 執行檔仍適用其上游授權。
