# 星途製作人 STARMAKER

Godot 4.8 經紀公司經營遊戲，版本 0.8.12。

## Windows 與 macOS

[下載桌面版](https://github.com/viruskingkk/STARMAKER/releases/tag/v0.8.12-desktop)

Windows 提供 x64 版，macOS 提供 Intel 與 Apple Silicon 通用版。解壓縮後執行。macOS 版本未經 Apple 公證。

## Web 版

[開啟 STARMAKER 網頁版](https://viruskingkk.github.io/STARMAKER/docs/)

首次載入需下載約 65 MB。需要支援 WebGL 2 的瀏覽器。存檔保存在瀏覽器本機，可在遊戲內匯出及匯入 JSON。

## 本版更新

- 歌唱團體支援 2 至 10 人，可在企劃中心調整成員，保留既有演出紀錄。
- 作品完成、團體成立及藝人簽約後，可選擇舉辦或略過發布會。發布會需預算與檔期，完成後增加人氣。
- 轉會藝人保留加盟前作品、成績與原經紀公司資料，並收到簽約發布會邀請。
- 舊存檔可繼續讀取，既有團體與作品紀錄保留。

## 開發

`godot/` 為 Godot 專案、素材與測試。以 Godot 4.8 匯入並執行。匯出需相同版本的範本。

```bash
godot --headless --path godot --editor --import --quit
godot --headless --path godot --script res://tests/test_projects.gd
godot --headless --path godot --export-release Web
python3 scripts/build_pages.py build/web docs
```

`docs/` 是 GitHub Pages 網頁版。大型遊戲檔分段下載並在瀏覽器組合。
