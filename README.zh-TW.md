# TextPeek

[English](README.md) | **繁體中文**

在 Finder 按空白鍵（Quick Look）就能預覽：

- **Markdown**：完整 GFM 渲染（表格、待辦清單、刪除線、腳註、自動連結），支援 YAML / TOML front matter，程式碼區塊有語法高亮，可以畫 **Mermaid 圖表**，支援**數學公式**（`$…$`、`$$…$$`、```` ```math ````，使用 KaTeX）和 GitHub **提示區塊**（`> [!NOTE]`、`[!TIP]`、`[!IMPORTANT]`、`[!WARNING]`、`[!CAUTION]`）
- **YAML / TOML / INI / .env**：語法高亮 + 行號
- **大多數文字檔**：JSON、XML、Shell、Python、JS/TS、Swift、Go、Rust、C 家族、SQL、Lua、CSS、log……
- 自動跟隨系統深色 / 淺色模式
- Binary 檔會自動交回系統預設的預覽

## 安裝

```sh
brew tap zoechou/tap
brew trust zoechou/tap        # Homebrew 7 以上只會載入你信任的第三方 tap
brew install --cask textpeek
open -a TextPeek              # 打開一次，Quick Look 延伸功能才會註冊
```

如果按空白鍵還是沒有反應：

1. 系統設定 → 一般 → 登入項目與延伸功能 → Quick Look → 勾選 **TextPeek**
2. 執行 `qlmanage -r && qlmanage -r cache`

> 同一種檔案如果有好幾個 Quick Look 延伸功能（例如 QLMarkdown、Pique），macOS 只會用其中一個。
> 想讓 TextPeek 生效，請在上面的設定頁取消勾選其他的延伸功能。

## 從原始碼建置

只需要 Command Line Tools，**不需要 Xcode**：

```sh
make app        # → dist/TextPeek.app、dist/TextPeek-<version>.zip
make install    # 安裝到 ~/Applications 並註冊 Quick Look 延伸功能
make render FILE=samples/README.md   # 不經過 Quick Look，直接在瀏覽器看渲染結果
```

## 發佈到 Homebrew

1. 修改 `VERSION`，推送 tag：`git tag v0.1.0 && git push --tags`
   GitHub Actions（`.github/workflows/release.yml`）會建置 app，並把 zip 上傳到 Release。
2. 建立 tap repo `zoechou/homebrew-tap`，把 `Casks/textpeek.rb` 放進它的 `Casks/` 目錄，
   並把 `sha256` 換成 release zip 的值（本機可用 `make app && scripts/update-cask.sh`）。

App 只有 ad-hoc 簽章、沒有經過 notarize，所以 cask 會在 `postflight` 移除 quarantine 屬性。
如果之後有 Apple Developer ID，可以用 `SIGN_IDENTITY="Developer ID Application: …" scripts/build-app.sh` 正式簽章，
再加上 notarize，就可以拿掉 postflight 這一步。

## 架構

| 路徑 | 用途 |
|------|------|
| `Sources/TextPeekCore` | 渲染核心：cmark-gfm（Markdown）、輕量語法高亮器、HTML/CSS 主題 |
| `Sources/TextPeekPreview` | Quick Look 延伸功能（view-based，內含 `WKWebView`，讓 Mermaid 和 KaTeX 可以執行） |
| `Sources/TextPeekApp` | 承載延伸功能的 host app |
| `Sources/textpeek-render` | 測試用 CLI，用法：`textpeek-render <file> [out.html]` |
| `Resources/vendor` | 內建的 [Mermaid](https://mermaid.js.org) 11.17.2 和 [KaTeX](https://katex.org) 0.16.47（皆為 MIT 授權，字型已內嵌），只有用到的頁面才會載入。可用 `scripts/vendor.sh` 更新 |
| `Resources/*.plist` | Info.plist 範本，裡面的 UTI 宣告決定哪些副檔名會交給 TextPeek |

想支援新的副檔名：把它加進 `Resources/App-Info.plist` 的 `UTImportedTypeDeclarations`，
再到 `Sources/TextPeekCore/Language.swift` 對應語言。

## 已知限制

- **沒有副檔名的檔案**（`Makefile`、`LICENSE` 等）的 UTI 是 `public.data`，macOS 不讓第三方延伸功能接手這類檔案。
- 語法高亮是在 Swift 端產生的，屬於近似的高亮。
- Markdown 裡的相對路徑圖片會嘗試內嵌，但 Quick Look sandbox 通常只允許讀取正在預覽的那個檔案，所以圖片可能顯示不出來。
- 超過 2 MB 的檔案只會顯示前 2 MB。
