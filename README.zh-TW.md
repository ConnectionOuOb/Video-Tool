# 影片處理工具

以 Flutter 製作的圖形介面，可開啟本機影片，並用 FFmpeg 匯出選定的時間區段。

[English](README.md)

## 功能

- 保存本機影片清單
- 播放影片並標記剪輯區段
- 將區段匯出到指定資料夾；若目標檔名已存在，不會直接覆寫
- 英文與繁體中文

## 區段匯出

匯出使用 `-ss 開始時間 -copyts -i 輸入檔 -t 持續時間`，並以串流複製輸出。持續時間等於結束時間減開始時間。程式會拒絕負時間、長度為零的區段，以及開始時間沒有早於結束時間的區段。

`-ss` 放在 `-i` 之前屬於快速搜尋。`-copyts` 會讓片段時間戳對齊，使存出的長度符合標記範圍。串流複製會從最近的關鍵影格開始，因此存出的片段可能略早於標記的開始時間。本工具不會重新編碼。

若輸出資料夾已有同名檔案，程式會改寫成 `clip-2.mp4` 這類編號檔名，不會取代原檔。

## 需求

- Flutter 3.x
- Windows：使用 `assets/bin/Windows_x64` 內建的 FFmpeg
- Linux 與 macOS：請自行安裝 `ffmpeg`，並放在 `PATH`
- macOS：關閉 App Sandbox，以便讀取使用者選擇的影片並執行 `ffmpeg`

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
flutter analyze --no-fatal-infos
flutter test
```

## 分支

- `main`：正式版
- `dev`：預覽版

## 授權

本儲存庫目前沒有 LICENSE 檔案。內建的 FFmpeg 執行檔仍適用其上游授權。
