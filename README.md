# 星途製作人 STARMAKER

Godot 4.8 經紀公司經營遊戲，版本 0.8.7。

## Windows 與 macOS

[下載桌面版](https://github.com/viruskingkk/STARMAKER/releases/tag/v0.8.7-desktop)

Windows 提供 x64 版，macOS 提供 Intel 與 Apple Silicon 通用版。解壓縮後執行。macOS 版本未經 Apple 公證。

## Web 版

[開啟 STARMAKER 網頁版](https://viruskingkk.github.io/STARMAKER/docs/)

首次載入需下載約 65 MB。需要支援 WebGL 2 的瀏覽器。存檔保存在瀏覽器本機，可在遊戲內匯出及匯入 JSON。

## 本版更新

- 安排休息時顯示休息中，完成後恢復體力。
- 下一天依序推進早、午、晚，每時段都有事件機會。遇事件時先處理，然後繼續當日推進。
- 新增負面事件與發表失敗。失敗會損失預算、人氣與聲望，需重做最後階段。
- 企劃中心新增作品製作。單曲需作詞、作曲、錄歌，專輯需完成兩首歌及母帶。電影、影集、節目也有前置與後製流程。
- 可自己製作或付費邀請已發掘藝人合作。自己負責可委託的階段需兩倍時間。
- 擴充作品名稱，已完成的企劃名稱會從新選項移除。角色造型增加至 12 種髮型。

## 開發

`godot/` 為 Godot 專案、素材與測試。以 Godot 4.8 匯入並執行。匯出需相同版本的範本。

```bash
godot --headless --path godot --editor --import --quit
godot --headless --path godot --script res://tests/test_projects.gd
godot --headless --path godot --export-release Web
python3 scripts/build_pages.py build/web docs
```

`docs/` 是 GitHub Pages 網頁版。大型遊戲檔分段下載並在瀏覽器組合。
