# 星途製作人 STARMAKER

Godot 4.8 經紀公司經營遊戲，版本 0.8.5。支援歌手、電影演員、電視劇演員與主持人。

## Web 遊玩

[開啟 STARMAKER 網頁版](https://viruskingkk.github.io/STARMAKER/docs/)

首次載入需下載約 65 MB 的遊戲資料。建議使用啟用 WebGL 2 的 Chrome、Edge 或 Safari。遊戲進度儲存在瀏覽器本機，亦可從遊戲內匯出及匯入 JSON 存檔。

## 本版內容

- 12 座頒獎舞台，具獨立美術、移動燈光與星光動畫。
- 入圍後可安排典禮出席。高人氣藝人有機會收到嘉賓邀請，具主持職涯的藝人也可能接到主持通告。
- 典禮與工作、練習共用檔期限制。主持費與能力經驗在完成後結算。
- 16 項成就與可切換稱號，解鎖後永久保存。
- 四種職涯各有可選工作企劃。歌手可選作詞、作曲、錄音或舞台演出，影視與主持有多種虛構片名及節目名。
- 工作仍依簽約金與實績分潤結算，能力每累積 100% 提升 1 點。

典禮名稱沿用現實獎項，場景、邀約機率、評選規則與日期均為遊戲化設計。舞台美術為原創示意。

## 原始碼與開發

- `godot/` 是 Godot 專案、素材與測試。
- `docs/` 是可部署至 GitHub Pages 的 Web 版本。
- `scripts/build_pages.py` 將 Godot Web 匯出檔轉為 Pages 檔案。大型資料分段下載並在瀏覽器組合。
- 根目錄的舊版 HTML/JavaScript 遊戲檔案保留供參考。

以 Godot 4.8 開啟 `godot/project.godot`，匯入素材後執行。安裝相同版本的匯出範本後，可以執行 Web 匯出。

```bash
godot --headless --path godot --editor --import --quit
godot --headless --path godot --script res://tests/test_showbiz.gd
godot --headless --path godot --export-release Web
python3 scripts/build_pages.py build/web docs
```

Web 匯出路徑由 `godot/export_presets.cfg` 指向 `build/web/index.html`。目前透過 GitHub Pages 的 main 分支根目錄發佈。根頁會導向 docs/。如需重新設定，請在 GitHub Settings → Pages 選擇 Deploy from a branch、main、/(root)。

## 驗證

九組既有測試與新增的典禮測試均已執行。瀏覽器已驗證分段載入、工作簽約及舞台畫面。
