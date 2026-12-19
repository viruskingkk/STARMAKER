# 星途製作人 STARMAKER

Godot 4.8 經紀公司經營遊戲，版本 0.8.6。

## Windows 與 macOS

[下載桌面版](https://github.com/viruskingkk/STARMAKER/releases/tag/v0.8.6-desktop)

Windows 使用 64 位元版。macOS 提供 Intel 與 Apple Silicon 通用版。解壓縮後執行遊戲。macOS 版本未經 Apple 公證。

## Web 版

[開啟 STARMAKER 網頁版](https://viruskingkk.github.io/STARMAKER/docs/)

首次載入需下載約 65 MB。需要支援 WebGL 2 的瀏覽器。存檔保存在瀏覽器本機，可在遊戲內匯出及匯入 JSON。

## 本版更新

- 藝人檔案新增「全部作品」，可查看作品名稱、評分、成果指標與酬勞。公司最多保留最近 2,000 筆作品。
- 藝人檔案可修改本名與藝名，保留原有作品和養成進度。
- 葛萊美獎、奧斯卡及日間艾美獎顯示美國。國際獎項仍可接受各地作品。
- 商店新增四款人氣商品，提供粉絲與主職人氣。每位藝人每天可使用一件道具。
- 公司財務新增收入、支出與淨額，可按週、月、年切換並查看分類。遊戲採每週 7 天、每月 30 天、每年 360 天。
- 舊存檔的歷史收支僅能依保留的日誌回補，介面會提示。

## 開發

`godot/` 為 Godot 專案、素材與測試。以 Godot 4.8 匯入並執行。Web 匯出需要相同版本的匯出範本。

```bash
godot --headless --path godot --editor --import --quit
godot --headless --path godot --script res://tests/test_reports_archive.gd
godot --headless --path godot --export-release Web
python3 scripts/build_pages.py build/web docs
```

`docs/` 是 GitHub Pages 網頁版。Pages 來源為 main 分支根目錄，根頁會導向 docs/。大型遊戲檔分段下載並在瀏覽器組合。

`art-source/` 保留典禮舞台原始圖與生成提示。根目錄的舊版 HTML/JavaScript 原型保留供參考。
