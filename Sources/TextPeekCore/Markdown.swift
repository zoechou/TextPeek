import Foundation
import cmark_gfm
import cmark_gfm_extensions

/// GitHub Flavored Markdown → HTML using cmark-gfm.
enum Markdown {
    private static let extensionNames = ["table", "strikethrough", "autolink", "tagfilter", "tasklist"]

    static func toHTML(_ source: String) -> String {
        cmark_gfm_core_extensions_ensure_registered()

        let options = CMARK_OPT_UNSAFE        // allow inline HTML (<details>, <img>, …); tagfilter strips <script> etc.
            | CMARK_OPT_FOOTNOTES
            | CMARK_OPT_SMART

        guard let parser = cmark_parser_new(options) else { return "<pre>\(HTML.escape(source))</pre>" }
        defer { cmark_parser_free(parser) }

        for name in extensionNames {
            if let ext = cmark_find_syntax_extension(name) {
                cmark_parser_attach_syntax_extension(parser, ext)
            }
        }

        source.withCString { ptr in
            cmark_parser_feed(parser, ptr, strlen(ptr))
        }
        guard let doc = cmark_parser_finish(parser) else { return "" }
        defer { cmark_node_free(doc) }

        guard let cString = cmark_render_html(doc, options, cmark_parser_get_syntax_extensions(parser)) else { return "" }
        defer { free(cString) }
        return String(cString: cString)
    }

    /// Splits off YAML (`---`) or TOML (`+++`) front matter at the top of a document.
    static func splitFrontMatter(_ text: String) -> (frontMatter: String?, language: Language?, body: String) {
        let lines = text.components(separatedBy: "\n")
        guard let first = lines.first?.trimmingCharacters(in: .whitespaces) else { return (nil, nil, text) }
        let fence: String
        let lang: Language
        switch first {
        case "---": fence = "---"; lang = .yaml
        case "+++": fence = "+++"; lang = .toml
        default: return (nil, nil, text)
        }
        for i in 1..<lines.count {
            let l = lines[i].trimmingCharacters(in: .whitespaces)
            if l == fence || (fence == "---" && l == "...") {
                let fm = lines[1..<i].joined(separator: "\n")
                let body = lines[(i + 1)...].joined(separator: "\n")
                return (fm, lang, body)
            }
        }
        return (nil, nil, text)
    }

    /// Re-highlights fenced code blocks emitted by cmark (`<pre><code class="language-x">`).
    static func highlightCodeBlocks(_ html: String) -> String {
        let pattern = #"<pre><code class="language-([^"]+)">([\s\S]*?)</code></pre>"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return html }
        let ns = html as NSString
        var result = ""
        var last = 0
        for m in regex.matches(in: html, range: NSRange(location: 0, length: ns.length)) {
            result += ns.substring(with: NSRange(location: last, length: m.range.location - last))
            let langName = ns.substring(with: m.range(at: 1))
            let escaped = ns.substring(with: m.range(at: 2))
            if langName.lowercased() == "math" {
                result += "<div class=\"math math-display\">\(escaped)</div>"
            } else if langName.lowercased() == "mermaid" {
                // Rendered client-side by mermaid.js; the source stays visible if scripts can't run.
                result += "<pre class=\"mermaid\">\(escaped)</pre>"
            } else if let lang = Language.fromFenceName(langName) {
                let code = HTML.unescape(escaped)
                let body = Highlighter.highlight(code, language: lang).joined(separator: "\n")
                result += "<pre class=\"hl\"><code class=\"language-\(HTML.escape(langName))\">\(body)</code></pre>"
            } else {
                result += ns.substring(with: m.range)
            }
            last = m.range.location + m.range.length
        }
        result += ns.substring(from: last)
        return result
    }

    /// Inlines images referenced by relative path as data: URIs (only works when the sandbox allows reading them).
    static func inlineLocalImages(_ html: String, baseURL: URL) -> String {
        let pattern = #"<img([^>]*?)\ssrc="([^"]+)""#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return html }
        let ns = html as NSString
        var result = ""
        var last = 0
        for m in regex.matches(in: html, range: NSRange(location: 0, length: ns.length)) {
            let src = HTML.unescape(ns.substring(with: m.range(at: 2)))
            result += ns.substring(with: NSRange(location: last, length: m.range.location - last))
            last = m.range.location + m.range.length
            let original = ns.substring(with: m.range)
            if src.contains("://") || src.hasPrefix("data:") || src.hasPrefix("#") {
                result += original
                continue
            }
            let path = src.removingPercentEncoding ?? src
            let fileURL = path.hasPrefix("/") ? URL(fileURLWithPath: path) : baseURL.appendingPathComponent(path)
            guard let data = try? Data(contentsOf: fileURL), data.count < 8_000_000 else {
                result += original
                continue
            }
            let mime = mimeType(forExtension: fileURL.pathExtension.lowercased())
            result += "<img\(ns.substring(with: m.range(at: 1))) src=\"data:\(mime);base64,\(data.base64EncodedString())\""
        }
        result += ns.substring(from: last)
        return result
    }

    private static func mimeType(forExtension ext: String) -> String {
        switch ext {
        case "png": return "image/png"
        case "jpg", "jpeg": return "image/jpeg"
        case "gif": return "image/gif"
        case "svg": return "image/svg+xml"
        case "webp": return "image/webp"
        case "heic": return "image/heic"
        default: return "application/octet-stream"
        }
    }
}
