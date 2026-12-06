import Foundation

public enum RenderError: Error {
    case binaryFile
    case unreadable
}

public struct RenderedPreview {
    public let html: String
    public let title: String
    public let language: Language
}

public enum Renderer {
    /// Files larger than this are truncated in the preview.
    public static let maxBytes = 2 * 1024 * 1024

    public static func render(fileURL url: URL) throws -> RenderedPreview {
        let handle: FileHandle
        do { handle = try FileHandle(forReadingFrom: url) } catch { throw RenderError.unreadable }
        defer { try? handle.close() }

        let data = handle.readData(ofLength: maxBytes + 1)
        let truncated = data.count > maxBytes
        let payload = truncated ? data.prefix(maxBytes) : data

        if looksBinary(payload) { throw RenderError.binaryFile }

        let fileSize = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? data.count
        let text = decode(payload)
        let language = Language.detect(for: url)
        let html = render(text: text, language: language, fileName: url.lastPathComponent, fileSize: fileSize,
                          truncated: truncated, baseURL: url.deletingLastPathComponent())
        return RenderedPreview(html: html, title: url.lastPathComponent, language: language)
    }

    public static func render(text: String, language: Language, fileName: String, fileSize: Int,
                              truncated: Bool = false, baseURL: URL? = nil) -> String {
        let normalized = text.replacingOccurrences(of: "\r\n", with: "\n")
        var body = ""
        let notice = truncated
            ? "<div class=\"notice\">File is larger than \(formatBytes(maxBytes)); only the beginning is shown.</div>"
            : ""

        if language == .markdown {
            let (frontMatter, fmLang, content) = Markdown.splitFrontMatter(normalized)
            var math = MathExtractor()
            var html = Markdown.toHTML(math.extract(content))
            html = Markdown.highlightCodeBlocks(html)
            html = math.restore(in: html)
            html = Alerts.apply(html)
            if let baseURL { html = Markdown.inlineLocalImages(html, baseURL: baseURL) }
            var fm = ""
            if let frontMatter, let fmLang {
                let lines = Highlighter.highlight(frontMatter, language: fmLang).joined(separator: "\n")
                fm = "<details class=\"front-matter\" open><summary>Front matter</summary><pre class=\"hl\"><code>\(lines)</code></pre></details>"
            }
            body = "\(notice)<article class=\"markdown-body\">\(fm)\(html)</article>"
            if html.contains("<pre class=\"mermaid\">") { body += Assets.mermaidBootstrap() }
            if html.contains("class=\"math math-") { body += Assets.katexBootstrap() }
        } else {
            var lines = Highlighter.highlight(normalized, language: language)
            if lines.count > 1, lines.last == "" { lines.removeLast() }   // trailing newline
            let lineCount = lines.count
            let code = lines.map { "<span class=\"line\">\($0)</span>" }.joined()
            let gutter = max(2, String(lineCount).count)
            body = """
            <header class="file-header">
              <span class="name">\(HTML.escape(fileName))</span>
              <span class="meta">\(language.displayName) · \(lineCount) lines · \(formatBytes(fileSize))</span>
            </header>
            \(notice)
            <pre class="code hl" style="--gutter: \(gutter)ch"><code>\(code)</code></pre>
            """
        }

        return """
        <!doctype html>
        <html>
        <head>
        <meta charset="utf-8">
        <meta name="color-scheme" content="light dark">
        <title>\(HTML.escape(fileName))</title>
        <style>\(Theme.css)</style>
        </head>
        <body class="\(language == .markdown ? "md" : "src")">
        \(body)
        </body>
        </html>
        """
    }

    // MARK: - Helpers

    /// Heuristic used by git & friends: a NUL byte in the first 8 KB means binary.
    /// UTF-16 files (BOM) are treated as text.
    static func looksBinary(_ data: Data) -> Bool {
        if data.starts(with: [0xFF, 0xFE]) || data.starts(with: [0xFE, 0xFF]) { return false }
        return data.prefix(8192).contains(0)
    }

    static func decode(_ data: Data) -> String {
        if let s = String(data: data, encoding: .utf8) { return s.hasPrefix("\u{FEFF}") ? String(s.dropFirst()) : s }
        // A truncated read may cut a multi-byte UTF-8 sequence; drop up to 3 trailing bytes and retry.
        for cut in 1...3 where data.count > cut {
            if let s = String(data: data.dropLast(cut), encoding: .utf8) { return s }
        }
        var converted: NSString?
        let enc = NSString.stringEncoding(for: data, encodingOptions: nil, convertedString: &converted, usedLossyConversion: nil)
        if enc != 0, let converted { return converted as String }
        return String(decoding: data, as: UTF8.self)
    }

    static func formatBytes(_ n: Int) -> String {
        ByteCountFormatter.string(fromByteCount: Int64(n), countStyle: .file)
    }
}
