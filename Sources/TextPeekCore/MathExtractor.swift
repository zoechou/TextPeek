import Foundation

/// Pulls `$inline$` and `$$display$$` math out of Markdown *before* cmark sees it, so that
/// TeX like `a_1 * b_2` or `\{` is not mangled into emphasis or escapes. Each formula is replaced
/// by an alphanumeric placeholder and restored as a `.math` element after rendering (KaTeX draws it).
/// Code spans and fenced code blocks are left untouched. Follows GitHub's rules: an opening `$` must
/// not be followed by whitespace, a closing `$` must not be preceded by whitespace or followed by a digit
/// (so "$5 and $10" stays text).
struct MathExtractor {
    struct Formula {
        let tex: String
        let display: Bool
    }

    private(set) var formulas: [Formula] = []
    private let nonce = String(UInt32.random(in: 100_000...999_999))

    private func token(_ index: Int) -> String { "TPMATH\(nonce)X\(index)X" }

    mutating func extract(_ markdown: String) -> String {
        var output: [String] = []
        var chunk: [String] = []
        var fence: (char: Character, count: Int)?

        func flush() {
            guard !chunk.isEmpty else { return }
            output.append(scan(chunk.joined(separator: "\n")))
            chunk.removeAll()
        }

        for line in markdown.components(separatedBy: "\n") {
            let trimmed = line.drop(while: { $0 == " " })
            let marker = trimmed.first
            let run = marker.map { m in trimmed.prefix(while: { $0 == m }).count } ?? 0

            if let open = fence {
                output.append(line)
                if marker == open.char, run >= open.count, trimmed.dropFirst(run).allSatisfy(\.isWhitespace) { fence = nil }
                continue
            }
            if let m = marker, m == "`" || m == "~", run >= 3, line.prefix(while: { $0 == " " }).count < 4 {
                flush()
                fence = (m, run)
                output.append(line)
                continue
            }
            chunk.append(line)
        }
        flush()
        return output.joined(separator: "\n")
    }

    private mutating func scan(_ text: String) -> String {
        let c = Array(text)
        let n = c.count
        var out = ""
        var i = 0

        func isBlankLine(at k: Int) -> Bool { k + 1 < n && c[k] == "\n" && c[k + 1] == "\n" }

        while i < n {
            let ch = c[i]

            // Inline code span: copy verbatim up to the matching backtick run.
            if ch == "`" {
                var run = 0
                while i + run < n, c[i + run] == "`" { run += 1 }
                var k = i + run
                var close: Int?
                while k < n {
                    if c[k] == "`" {
                        var r = 0
                        while k + r < n, c[k + r] == "`" { r += 1 }
                        if r == run { close = k + r; break }
                        k += r
                    } else { k += 1 }
                }
                let end = close ?? (i + run)
                out += String(c[i..<end])
                i = end
                continue
            }

            // Escaped characters (e.g. \$) pass through for cmark to handle.
            if ch == "\\", i + 1 < n {
                out += String(c[i...(i + 1)])
                i += 2
                continue
            }

            if ch == "$" {
                // $$ display $$
                if i + 1 < n, c[i + 1] == "$" {
                    var k = i + 2
                    while k + 1 < n, !(c[k] == "$" && c[k + 1] == "$" && c[k - 1] != "\\") { k += 1 }
                    if k + 1 < n {
                        let tex = String(c[(i + 2)..<k]).trimmingCharacters(in: .whitespacesAndNewlines)
                        if !tex.isEmpty {
                            out += token(formulas.count)
                            formulas.append(Formula(tex: tex, display: true))
                            i = k + 2
                            continue
                        }
                    }
                    out += "$$"
                    i += 2
                    continue
                }
                // $ inline $
                if i + 1 < n, !c[i + 1].isWhitespace {
                    var k = i + 1
                    var found: Int?
                    while k < n, !isBlankLine(at: k) {
                        if c[k] == "\\" { k += 2; continue }
                        if c[k] == "$" {
                            let closesHere = !c[k - 1].isWhitespace && (k + 1 >= n || !c[k + 1].isNumber)
                            if closesHere { found = k }
                            break
                        }
                        k += 1
                    }
                    if let k = found {
                        out += token(formulas.count)
                        formulas.append(Formula(tex: String(c[(i + 1)..<k]), display: false))
                        i = k + 1
                        continue
                    }
                }
            }

            out.append(ch)
            i += 1
        }
        return out
    }

    /// Swaps placeholders in the rendered HTML for elements KaTeX will render.
    func restore(in html: String) -> String {
        var result = html
        for (index, formula) in formulas.enumerated() {   // tokens end in "X", so X1X never matches inside X11X
            let t = token(index)
            let escaped = HTML.escape(formula.tex)
            if formula.display {
                // A formula alone in its paragraph becomes a <div>; one mid-paragraph a block-level <span>.
                result = result.replacingOccurrences(of: "<p>\(t)</p>", with: "<div class=\"math math-display\">\(escaped)</div>")
                result = result.replacingOccurrences(of: t, with: "<span class=\"math math-display\">\(escaped)</span>")
            } else {
                result = result.replacingOccurrences(of: t, with: "<span class=\"math math-inline\">\(escaped)</span>")
            }
        }
        return result
    }
}
