cask "textpeek" do
  version "0.1.0"
  sha256 "78ed54e13dbbd10a6cd89724d9b2febf8859db2e427f151073aa21cff2549b43"

  url "https://github.com/zoechou/TextPeek/releases/download/v#{version}/TextPeek-#{version}.zip"
  name "TextPeek"
  desc "Quick Look previews for Markdown, YAML, TOML and other plain-text files"
  homepage "https://github.com/zoechou/TextPeek"

  depends_on arch: :arm64
  depends_on macos: :monterey

  app "TextPeek.app"

  # The app is ad-hoc signed (not notarized): drop the quarantine flag so Gatekeeper
  # does not block the Quick Look extension, then register it with the system.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/TextPeek.app"],
        must_succeed: false
    run "/usr/bin/pluginkit",
        args:         ["-a", "{{appdir}}/TextPeek.app/Contents/PlugIns/TextPeekPreview.appex"],
        must_succeed: false
    run "/usr/bin/qlmanage", args: ["-r"], must_succeed: false
  end

  uninstall quit: "com.zoechou.TextPeek"

  caveats <<~EOS
    If previews do not show up:
      1. Open TextPeek once.
      2. System Settings → General → Login Items & Extensions → Quick Look → enable TextPeek.
      3. Run: qlmanage -r && qlmanage -r cache
  EOS
end
