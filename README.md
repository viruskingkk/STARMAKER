# 星途製作人 STARMAKER

Godot 4.8 經紀公司經營遊戲，版本 0.8.11。

## Windows 與 macOS

[下載桌面版](https://github.com/viruskingkk/STARMAKER/releases/tag/v0.8.11-desktop)

Windows 提供 x64 版，macOS 提供 Intel 與 Apple Silicon 通用版。解壓縮後執行。macOS 版本未經 Apple 公證。

## Web 版

[開啟 STARMAKER 網頁版](https://viruskingkk.github.io/STARMAKER/docs/)

首次載入需下載約 65 MB。需要支援 WebGL 2 的瀏覽器。存檔保存在瀏覽器本機，可在遊戲內匯出及匯入 JSON。

## 本版更新

- 旗下藝人卡片顯示目前行程、剩餘時間、待命或今日完成狀態。
- 藝人檔案提供上一位與下一位切換，支援跨頁循環瀏覽。

- 轉會可提出簽約金與 1–5 年合約，顯示轉會費、總額與接受機率。到期可續約。
- 團體可全員訓練、休息、演唱會、見面會及節目活動。演唱會另結算周邊收入、成本與分潤。
- 新增見面會與演唱會場景。男性造型新增八款髮型。
- 藝人檔案與培訓頁可委託指定能力訓練 1、3 或 7 次。
- 作品完成後自動放映。企劃中心與作品紀錄提供 20 首、每首 24 秒的原創器樂試聽。


- 修正休息期間被計入忙碌疲勞的問題。休息保留能力與經驗，並在完成時恢復疲勞與心情。
- 在藝人檔案的作品與成績中點選「觀看作品」，可播放 16 秒動畫與原創器樂預覽，支援暫停、跳段、拖曳及靜音。
- 修復八項能力的經驗與天賦欄位長度，讀取舊存檔時會補齊缺少的欄位。

- 星探人才庫可直接查看或移除候選人。評估、轉會與培訓入口分區顯示。
- 企劃中心的粉絲商務可安排個人或團體見面會、團體舞台、綜藝與專訪。
- 自家歌手或團體可與旗下主持人同場錄影，所有參與者都會預留檔期。
- 周邊商品可選種類、數量與售價。每日依粉絲規模及售價結算銷量、收入與藝人分潤。
- 團體可共同訓練歌唱、舞蹈或舞台默契。三種默契分開累積，並可安排多種團體活動。

## 開發

`godot/` 為 Godot 專案、素材與測試。以 Godot 4.8 匯入並執行。匯出需相同版本的範本。

```bash
godot --headless --path godot --editor --import --quit
godot --headless --path godot --script res://tests/test_projects.gd
godot --headless --path godot --export-release Web
python3 scripts/build_pages.py build/web docs
```

`docs/` 是 GitHub Pages 網頁版。大型遊戲檔分段下載並在瀏覽器組合。
