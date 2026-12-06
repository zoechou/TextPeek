import Foundation

/// GitHub-style alerts: a blockquote whose first line is `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`,
/// `[!WARNING]` or `[!CAUTION]` becomes a coloured callout. Runs on cmark's HTML output.
enum Alerts {
    private static let kinds: [String: (title: String, icon: String)] = [
        "note": ("Note", #"<circle cx="8" cy="8" r="6.25" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M8 7.25v4" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/><circle cx="8" cy="4.9" r="0.95" fill="currentColor"/>"#),
        "tip": ("Tip", #"<path d="M8 1.75a4.5 4.5 0 0 0-2.7 8.1c.45.35.7.8.7 1.3V12h4v-.85c0-.5.25-.95.7-1.3A4.5 4.5 0 0 0 8 1.75Z" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/><path d="M6.25 14.25h3.5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>"#),
        "important": ("Important", #"<path d="M2.25 2.75h11.5v8.5H7.5l-3 2.75v-2.75H2.25Z" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/><path d="M8 4.75v3" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/><circle cx="8" cy="9.6" r="0.9" fill="currentColor"/>"#),
        "warning": ("Warning", #"<path d="M8 1.9 14.6 13.6H1.4Z" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/><path d="M8 6.25v3.25" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/><circle cx="8" cy="11.5" r="0.9" fill="currentColor"/>"#),
        "caution": ("Caution", #"<path d="M5.4 1.75h5.2l3.65 3.65v5.2l-3.65 3.65H5.4L1.75 10.6V5.4Z" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/><path d="M8 4.75v3.5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/><circle cx="8" cy="10.75" r="0.9" fill="currentColor"/>"#),
    ]

    static func apply(_ html: String) -> String {
        let pattern = #"<blockquote>\n<p>\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\][ \t]*(</p>\n|<br />\n|\n)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return html }
        let result = NSMutableString(string: html)

        // Work backwards so earlier ranges stay valid while we edit.
        for m in regex.matches(in: html, range: NSRange(location: 0, length: (html as NSString).length)).reversed() {
            let kind = result.substring(with: m.range(at: 1)).lowercased()
            guard let info = kinds[kind],
                  let close = matchingClose(in: result, from: m.range.location + "<blockquote>".utf16.count) else { continue }

            let titleOnly = result.substring(with: m.range(at: 2)) == "</p>\n"
            let open = """
            <div class="markdown-alert markdown-alert-\(kind)"><p class="markdown-alert-title">\
            <svg viewBox="0 0 16 16" width="16" height="16" aria-hidden="true">\(info.icon)</svg>\(info.title)</p>
            \(titleOnly ? "" : "<p>")
            """
            result.replaceCharacters(in: close, with: "</div>")
            result.replaceCharacters(in: m.range, with: open)
        }
        return result as String
    }

    /// Finds the `</blockquote>` that closes the blockquote opened just before `start`, honouring nesting.
    private static func matchingClose(in s: NSMutableString, from start: Int) -> NSRange? {
        var depth = 1
        var pos = start
        let length = s.length
        while pos < length {
            let rest = NSRange(location: pos, length: length - pos)
            let nextOpen = s.range(of: "<blockquote>", range: rest)
            let nextClose = s.range(of: "</blockquote>", range: rest)
            guard nextClose.location != NSNotFound else { return nil }
            if nextOpen.location != NSNotFound, nextOpen.location < nextClose.location {
                depth += 1
                pos = nextOpen.location + nextOpen.length
            } else {
                depth -= 1
                if depth == 0 { return nextClose }
                pos = nextClose.location + nextClose.length
            }
        }
        return nil
    }
}
