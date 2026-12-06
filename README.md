# TextPeek

**English** | [繁體中文](README.zh-TW.md)

Press Space in Finder (Quick Look) to preview:

- **Markdown**: full GFM rendering (tables, task lists, strikethrough, footnotes, autolinks), YAML / TOML front matter, syntax-highlighted code blocks, **Mermaid diagrams**, **math** (`$…$`, `$$…$$`, ```` ```math ````, via KaTeX), and GitHub **alerts** (`> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`)
- **YAML / TOML / INI / .env**: syntax highlighting + line numbers
- **Most text files**: JSON, XML, Shell, Python, JS/TS, Swift, Go, Rust, C family, SQL, Lua, CSS, logs…
- Follows the system light / dark appearance
- Binary files fall back to the default system preview

## Install

```sh
brew tap zoechou/tap
brew trust zoechou/tap        # Homebrew 7+ only loads casks from taps you trust
brew install --cask textpeek
open -a TextPeek              # open once to register the Quick Look extension
```

If pressing Space still does nothing:

1. System Settings → General → Login Items & Extensions → Quick Look → enable **TextPeek**
2. Run `qlmanage -r && qlmanage -r cache`

> When several Quick Look extensions handle the same file type (e.g. QLMarkdown, Pique), macOS uses only one of them.
> To use TextPeek, uncheck the other extensions in the settings pane above.

## Build from source

Only the Command Line Tools are needed — **no Xcode**:

```sh
make app        # → dist/TextPeek.app, dist/TextPeek-<version>.zip
make install    # install to ~/Applications and register the Quick Look extension
make render FILE=samples/README.md   # render to HTML and open in a browser, bypassing Quick Look
```

## Publishing to Homebrew

1. Update `VERSION`, then push a tag: `git tag v0.1.0 && git push --tags`.
   GitHub Actions (`.github/workflows/release.yml`) builds the app and uploads the zip to a Release.
2. Create the tap repo `zoechou/homebrew-tap`, put `Casks/textpeek.rb` in its `Casks/` directory,
   and set `sha256` to the release zip's checksum (locally: `make app && scripts/update-cask.sh`).

The app is ad-hoc signed and not notarized, so the cask removes the quarantine attribute in `postflight`.
With an Apple Developer ID you can sign properly via `SIGN_IDENTITY="Developer ID Application: …" scripts/build-app.sh`,
notarize, and drop the postflight step.

## Architecture

| Path | Purpose |
|------|---------|
| `Sources/TextPeekCore` | Rendering core: cmark-gfm (Markdown), lightweight syntax highlighter, HTML/CSS theme |
| `Sources/TextPeekPreview` | Quick Look extension (view-based, hosts a `WKWebView` so Mermaid and KaTeX can run) |
| `Sources/TextPeekApp` | Host app that carries the extension |
| `Sources/textpeek-render` | Test CLI: `textpeek-render <file> [out.html]` |
| `Resources/vendor` | Bundled [Mermaid](https://mermaid.js.org) 11.17.2 and [KaTeX](https://katex.org) 0.16.47 (both MIT, fonts inlined), added only to pages that use them. Refresh with `scripts/vendor.sh` |
| `Resources/*.plist` | Info.plist templates; the UTI declarations decide which extensions go to TextPeek |

To support a new file extension, add it to `UTImportedTypeDeclarations` in `Resources/App-Info.plist`,
then map it to a language in `Sources/TextPeekCore/Language.swift`.

## Known limitations

- **Files without an extension** (`Makefile`, `LICENSE`, …) have the UTI `public.data`, which macOS doesn't let third-party extensions handle.
- Syntax highlighting is generated in Swift and is approximate.
- Relative image paths in Markdown are inlined when possible, but the Quick Look sandbox usually only allows reading the previewed file, so images may not show.
- Files larger than 2 MB show only the first 2 MB.
