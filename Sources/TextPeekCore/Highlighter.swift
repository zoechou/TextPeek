import Foundation

/// A small, dependency-free syntax highlighter. It is intentionally approximate:
/// the goal is readable previews (comments, strings, keys, keywords), not a full parser.
/// Output is one HTML string per source line so the page can number lines with CSS.
enum Highlighter {
    static func highlight(_ text: String, language: Language) -> [String] {
        switch language {
        case .plain, .markdown:
            return text.components(separatedBy: "\n").map(HTML.escape)
        case .xml:
            return highlightXML(text)
        default:
            return Tokenizer(text: text, spec: Spec.for(language)).run()
        }
    }

    // MARK: - Language specs

    enum KeyMode { case none, yaml, assign, json }

    struct Spec {
        var lineComments: [String] = []
        var blockComment: (open: String, close: String)?
        var stringDelims: Set<Character> = ["\"", "'"]
        var multilineDelims: Set<Character> = []
        var tripleQuotes = false
        var keywords: Set<String> = []
        var literals: Set<String> = ["true", "false", "null"]
        var keyMode: KeyMode = .none
        var sectionHeaders = false
        var identifierExtras: Set<Character> = ["_", "$"]
        var caseInsensitive = false
        var yamlMarkers = false

        static func `for`(_ lang: Language) -> Spec {
            var s = Spec()
            switch lang {
            case .yaml:
                s.lineComments = ["#"]
                s.keyMode = .yaml
                s.literals = ["true", "false", "null", "yes", "no", "on", "off", "True", "False", "TRUE", "FALSE", "Null", "NULL", "~"]
                s.yamlMarkers = true
            case .toml:
                s.lineComments = ["#"]
                s.keyMode = .assign
                s.sectionHeaders = true
                s.tripleQuotes = true
                s.literals = ["true", "false", "inf", "nan"]
            case .ini:
                s.lineComments = ["#", ";"]
                s.keyMode = .assign
                s.sectionHeaders = true
                s.literals = ["true", "false", "yes", "no", "on", "off"]
            case .json:
                s.lineComments = ["//"]
                s.blockComment = ("/*", "*/")
                s.stringDelims = ["\""]
                s.keyMode = .json
            case .shell:
                s.lineComments = ["#"]
                s.keyMode = .assign
                s.stringDelims = ["\"", "'", "`"]
                s.multilineDelims = ["\"", "'"]
                s.keywords = ["if", "then", "else", "elif", "fi", "for", "while", "until", "do", "done", "case", "esac", "in",
                              "function", "return", "export", "local", "readonly", "source", "alias", "set", "unset", "exit",
                              "echo", "cd", "FROM", "RUN", "CMD", "COPY", "ADD", "ENV", "ARG", "WORKDIR", "EXPOSE", "ENTRYPOINT",
                              "USER", "VOLUME", "LABEL", "AS", "HEALTHCHECK", "SHELL"]
                s.literals = ["true", "false"]
            case .python:
                s.lineComments = ["#"]
                s.tripleQuotes = true
                s.keywords = ["def", "class", "return", "if", "elif", "else", "for", "while", "in", "not", "and", "or", "is",
                              "import", "from", "as", "with", "try", "except", "finally", "raise", "pass", "break", "continue",
                              "lambda", "yield", "global", "nonlocal", "assert", "del", "async", "await", "match", "case", "self"]
                s.literals = ["True", "False", "None"]
            case .ruby:
                s.lineComments = ["#"]
                s.keywords = ["def", "class", "module", "end", "if", "elsif", "else", "unless", "while", "until", "for", "in",
                              "do", "return", "yield", "begin", "rescue", "ensure", "raise", "require", "require_relative",
                              "include", "extend", "attr_accessor", "attr_reader", "self", "then", "case", "when", "lambda", "proc"]
                s.literals = ["true", "false", "nil"]
            case .javascript:
                s.lineComments = ["//"]
                s.blockComment = ("/*", "*/")
                s.stringDelims = ["\"", "'", "`"]
                s.multilineDelims = ["`"]
                s.keywords = ["const", "let", "var", "function", "return", "if", "else", "for", "while", "do", "switch", "case",
                              "break", "continue", "new", "delete", "typeof", "instanceof", "in", "of", "class", "extends",
                              "super", "this", "import", "export", "from", "default", "async", "await", "try", "catch",
                              "finally", "throw", "yield", "interface", "type", "enum", "implements", "public", "private",
                              "protected", "readonly", "static", "as", "keyof", "declare", "namespace", "abstract"]
                s.literals = ["true", "false", "null", "undefined", "NaN", "Infinity"]
            case .swift:
                s.lineComments = ["//"]
                s.blockComment = ("/*", "*/")
                s.stringDelims = ["\""]
                s.tripleQuotes = true
                s.keywords = ["func", "let", "var", "if", "else", "guard", "return", "for", "in", "while", "repeat", "switch",
                              "case", "default", "break", "continue", "struct", "class", "enum", "protocol", "extension",
                              "import", "public", "private", "fileprivate", "internal", "open", "static", "final", "init",
                              "deinit", "self", "Self", "super", "throws", "throw", "try", "catch", "do", "async", "await",
                              "some", "any", "where", "typealias", "associatedtype", "inout", "defer", "override",
                              "mutating", "lazy", "weak", "actor", "@MainActor", "@main"]
                s.literals = ["true", "false", "nil"]
                s.identifierExtras = ["_", "@"]
            case .go:
                s.lineComments = ["//"]
                s.blockComment = ("/*", "*/")
                s.stringDelims = ["\"", "'", "`"]
                s.multilineDelims = ["`"]
                s.keywords = ["package", "import", "func", "return", "if", "else", "for", "range", "switch", "case", "default",
                              "break", "continue", "go", "defer", "select", "chan", "map", "struct", "interface", "type",
                              "var", "const", "fallthrough", "goto"]
                s.literals = ["true", "false", "nil", "iota"]
            case .rust:
                s.lineComments = ["//"]
                s.blockComment = ("/*", "*/")
                s.stringDelims = ["\""]
                s.keywords = ["fn", "let", "mut", "if", "else", "match", "for", "in", "while", "loop", "return", "break",
                              "continue", "struct", "enum", "impl", "trait", "pub", "use", "mod", "crate", "self", "Self",
                              "super", "as", "where", "move", "ref", "const", "static", "unsafe", "async", "await", "dyn", "type"]
                s.literals = ["true", "false", "None", "Some", "Ok", "Err"]
            case .cLike:
                s.lineComments = ["//"]
                s.blockComment = ("/*", "*/")
                s.keywords = ["if", "else", "for", "while", "do", "switch", "case", "default", "break", "continue", "return",
                              "struct", "class", "enum", "union", "typedef", "static", "const", "extern", "void", "int",
                              "char", "long", "short", "float", "double", "unsigned", "signed", "bool", "auto", "public",
                              "private", "protected", "virtual", "override", "new", "delete", "this", "namespace", "using",
                              "template", "typename", "import", "package", "interface", "extends", "implements", "final",
                              "throw", "throws", "try", "catch", "finally", "fun", "val", "var", "object", "#include",
                              "#define", "#ifdef", "#ifndef", "#endif", "#if", "#else", "#pragma", "@interface",
                              "@implementation", "@end", "@property", "self", "super", "async", "await", "message", "service", "rpc"]
                s.literals = ["true", "false", "null", "nullptr", "NULL", "nil", "YES", "NO"]
                s.identifierExtras = ["_", "$", "#", "@"]
            case .sql:
                s.lineComments = ["--"]
                s.blockComment = ("/*", "*/")
                s.caseInsensitive = true
                s.keywords = ["select", "from", "where", "and", "or", "not", "insert", "into", "values", "update", "set",
                              "delete", "create", "table", "drop", "alter", "add", "index", "primary", "key", "foreign",
                              "references", "join", "left", "right", "inner", "outer", "on", "as", "group", "by", "order",
                              "having", "limit", "offset", "union", "all", "distinct", "case", "when", "then", "else", "end",
                              "is", "in", "like", "between", "exists", "default", "unique", "view", "with", "returning",
                              "begin", "commit", "rollback", "int", "integer", "text", "varchar", "boolean", "timestamp"]
                s.literals = ["true", "false", "null"]
            case .lua:
                s.lineComments = ["--"]
                s.keywords = ["local", "function", "end", "if", "then", "else", "elseif", "for", "in", "do", "while", "repeat",
                              "until", "return", "break", "and", "or", "not"]
                s.literals = ["true", "false", "nil"]
            case .css:
                s.blockComment = ("/*", "*/")
                s.lineComments = ["//"]
                s.identifierExtras = ["_", "-", "@", "$"]
                s.keywords = ["@media", "@import", "@keyframes", "@font-face", "@supports", "@use", "@mixin", "@include",
                              "!important"]
                s.literals = []
            case .markdown, .xml, .plain:
                break
            }
            return s
        }
    }

    // MARK: - Line-oriented HTML emitter

    final class Emitter {
        private(set) var lines: [String] = []
        private var current = ""
        private var plain = ""

        func text(_ s: String) { plain += s }

        func token(_ s: String, _ cls: String) {
            flushPlain()
            let parts = s.split(separator: "\n", omittingEmptySubsequences: false)
            for (i, part) in parts.enumerated() {
                if i > 0 { newline() }
                if !part.isEmpty { current += "<span class=\"\(cls)\">\(HTML.escape(String(part)))</span>" }
            }
        }

        private func flushPlain() {
            guard !plain.isEmpty else { return }
            let parts = plain.split(separator: "\n", omittingEmptySubsequences: false)
            for (i, part) in parts.enumerated() {
                if i > 0 { newline() }
                current += HTML.escape(String(part))
            }
            plain = ""
        }

        private func newline() {
            lines.append(current)
            current = ""
        }

        func finish() -> [String] {
            flushPlain()
            lines.append(current)
            return lines
        }
    }

    // MARK: - Generic tokenizer

    struct Tokenizer {
        let chars: [Character]
        let spec: Spec
        let out = Emitter()

        init(text: String, spec: Spec) {
            self.chars = Array(text)
            self.spec = spec
        }

        private func matches(_ s: String, at i: Int) -> Bool {
            var j = i
            for c in s {
                guard j < chars.count, chars[j] == c else { return false }
                j += 1
            }
            return true
        }

        private func string(_ from: Int, _ to: Int) -> String { String(chars[from..<min(to, chars.count)]) }

        private func endOfLine(_ i: Int) -> Int {
            var j = i
            while j < chars.count, chars[j] != "\n" { j += 1 }
            return j
        }

        private func isIdent(_ c: Character) -> Bool {
            c.isLetter || c.isNumber || spec.identifierExtras.contains(c)
        }

        /// Returns the index just past a quoted string beginning at `i`.
        private func scanString(_ i: Int) -> Int {
            let q = chars[i]
            if spec.tripleQuotes, matches(String(repeating: q, count: 3), at: i) {
                let close = String(repeating: q, count: 3)
                var j = i + 3
                while j < chars.count, !matches(close, at: j) { j += (chars[j] == "\\" && q == "\"") ? 2 : 1 }
                return min(j + 3, chars.count)
            }
            let multiline = spec.multilineDelims.contains(q)
            // Single-quoted strings in YAML/TOML/INI/shell are literal: backslash is not an escape.
            let escapes = !(q == "'" && (spec.keyMode == .yaml || spec.keyMode == .assign))
            var j = i + 1
            while j < chars.count {
                let c = chars[j]
                if c == "\\", escapes { j += 2; continue }
                if c == q { return j + 1 }
                if c == "\n" && !multiline { return j }
                j += 1
            }
            return chars.count
        }

        func run() -> [String] {
            var i = 0
            var lineStart = true
            let n = chars.count

            while i < n {
                let c = chars[i]

                if c == "\n" {
                    out.text("\n"); i += 1; lineStart = true; continue
                }
                if c == " " || c == "\t" || c == "\r" {
                    out.text(String(c)); i += 1; continue
                }

                // [section] / [[array.of.tables]]
                if spec.sectionHeaders, lineStart, c == "[" {
                    let eol = endOfLine(i)
                    var j = i
                    while j < eol, chars[j] != "]" { j += 1 }
                    while j < eol, chars[j] == "]" { j += 1 }
                    out.token(string(i, j), "section")
                    i = j; lineStart = false; continue
                }

                // Block comments
                if let bc = spec.blockComment, matches(bc.open, at: i) {
                    var j = i + bc.open.count
                    while j < n, !matches(bc.close, at: j) { j += 1 }
                    j = min(j + bc.close.count, n)
                    out.token(string(i, j), "comment")
                    i = j; continue
                }

                // Line comments (`#` only counts at a word boundary, so `a#b` or `#include` style tokens survive)
                if let lc = spec.lineComments.first(where: { matches($0, at: i) }) {
                    let boundary = i == 0 || chars[i - 1].isWhitespace || lc != "#"
                    let isDirective = lc == "#" && spec.identifierExtras.contains("#")
                    if boundary && !isDirective {
                        let eol = endOfLine(i)
                        out.token(string(i, eol), "comment")
                        i = eol; continue
                    }
                }

                // YAML document markers, list dashes, anchors, aliases, tags
                if spec.yamlMarkers {
                    if lineStart, matches("---", at: i) || matches("...", at: i), i + 3 >= n || chars[i + 3].isWhitespace {
                        out.token(string(i, i + 3), "punct"); i += 3; continue
                    }
                    if c == "-", i + 1 >= n || chars[i + 1] == " " || chars[i + 1] == "\n" {
                        out.token("-", "punct"); i += 1; continue   // keep lineStart: `- key: value`
                    }
                    if (c == "&" || c == "*" || c == "!"), i + 1 < n, !chars[i + 1].isWhitespace {
                        var j = i + 1
                        while j < n, !chars[j].isWhitespace, chars[j] != "," , chars[j] != "]", chars[j] != "}" { j += 1 }
                        out.token(string(i, j), c == "!" ? "keyword" : "anchor")
                        i = j; lineStart = false; continue
                    }
                }

                // `export KEY=value` in .env / shell files
                if lineStart, spec.keyMode == .assign, matches("export ", at: i) {
                    out.token("export", "keyword"); i += 6; continue
                }

                // Keys at the start of a line
                if lineStart {
                    if let end = scanKey(at: i) {
                        out.token(string(i, end), "key")
                        i = end; lineStart = false; continue
                    }
                }

                // Strings (and JSON keys)
                if spec.stringDelims.contains(c) {
                    // A single quote between letters is an apostrophe (shell/YAML prose), not a string.
                    if c == "'", i > 0, chars[i - 1].isLetter, spec.keyMode == .yaml || spec.keyMode == .assign {
                        out.text("'"); i += 1; continue
                    }
                    let end = scanString(i)
                    var cls = "string"
                    if spec.keyMode == .json {
                        var k = end
                        while k < n, chars[k] == " " || chars[k] == "\t" { k += 1 }
                        if k < n, chars[k] == ":" { cls = "key" }
                    }
                    out.token(string(i, end), cls)
                    i = end; lineStart = false; continue
                }

                // Numbers (also matches TOML dates like 1979-05-27T07:32:00Z)
                if c.isNumber || (c == "-" && i + 1 < n && chars[i + 1].isNumber && (i == 0 || !isIdent(chars[i - 1]))),
                   i == 0 || !isIdent(chars[i - 1]) {
                    var j = i + 1
                    while j < n, chars[j].isLetter || chars[j].isNumber || "._:+-".contains(chars[j]) {
                        if (chars[j] == "-" || chars[j] == "+"), !(chars[j - 1] == "e" || chars[j - 1] == "E" || chars[j - 1].isNumber) { break }
                        j += 1
                    }
                    out.token(string(i, j), "number")
                    i = j; lineStart = false; continue
                }

                // Identifiers / keywords / literals
                if isIdent(c) {
                    var j = i + 1
                    while j < n, isIdent(chars[j]) { j += 1 }
                    let word = string(i, j)
                    let lookup = spec.caseInsensitive ? word.lowercased() : word
                    if spec.literals.contains(word) {
                        out.token(word, "literal")
                    } else if spec.keywords.contains(lookup) {
                        out.token(word, "keyword")
                    } else if j < n, chars[j] == "(", spec.keyMode == .none {
                        out.token(word, "func")
                    } else {
                        out.text(word)
                    }
                    i = j; lineStart = false; continue
                }

                out.text(String(c))
                i += 1
                lineStart = false
            }
            return out.finish()
        }

        /// Detects `key:` (YAML) or `key =` (TOML/INI/env) at the start of a line; returns the end index of the key.
        private func scanKey(at i: Int) -> Int? {
            let n = chars.count
            switch spec.keyMode {
            case .yaml:
                var j = i
                if chars[i] == "\"" || chars[i] == "'" {
                    j = scanString(i)
                } else {
                    while j < n, chars[j] != "\n", chars[j] != ":" {
                        if chars[j] == "#" && j > i && chars[j - 1] == " " { return nil }
                        j += 1
                    }
                }
                guard j < n, chars[j] == ":", j > i else { return nil }
                guard j + 1 >= n || chars[j + 1] == " " || chars[j + 1] == "\n" || chars[j + 1] == "\t" || chars[j + 1] == "\r" else { return nil }
                return j
            case .assign:
                var j = i
                if chars[j] == "\"" || chars[j] == "'" { j = scanString(j) }
                while j < n, chars[j] != "\n", chars[j] != "=", chars[j] != " " || nextNonSpace(j) == "=" {
                    if !(isIdent(chars[j]) || ".-/\"' ".contains(chars[j])) { return nil }
                    j += 1
                }
                guard j < n, chars[j] == "=", j > i else { return nil }
                var end = j
                while end > i, chars[end - 1] == " " { end -= 1 }
                return end
            case .json, .none:
                return nil
            }
        }

        private func nextNonSpace(_ i: Int) -> Character? {
            var j = i
            while j < chars.count, chars[j] == " " || chars[j] == "\t" { j += 1 }
            return j < chars.count ? chars[j] : nil
        }
    }

    // MARK: - XML / HTML

    static func highlightXML(_ text: String) -> [String] {
        let chars = Array(text)
        let n = chars.count
        let out = Emitter()
        var i = 0

        func matches(_ s: String, _ at: Int) -> Bool {
            var j = at
            for c in s { guard j < n, chars[j] == c else { return false }; j += 1 }
            return true
        }
        func str(_ a: Int, _ b: Int) -> String { String(chars[a..<min(b, n)]) }

        while i < n {
            if matches("<!--", i) {
                var j = i + 4
                while j < n, !matches("-->", j) { j += 1 }
                j = min(j + 3, n)
                out.token(str(i, j), "comment"); i = j; continue
            }
            if matches("<![CDATA[", i) {
                var j = i + 9
                while j < n, !matches("]]>", j) { j += 1 }
                j = min(j + 3, n)
                out.token(str(i, j), "string"); i = j; continue
            }
            if chars[i] == "<", i + 1 < n, chars[i + 1].isLetter || "/!?".contains(chars[i + 1]) {
                var j = i + 1
                if "/!?".contains(chars[j]) { j += 1 }
                out.token(str(i, j), "punct")
                let nameStart = j
                while j < n, !chars[j].isWhitespace, chars[j] != ">", chars[j] != "/" { j += 1 }
                out.token(str(nameStart, j), "tag")
                // attributes
                while j < n, chars[j] != ">" {
                    let c = chars[j]
                    if c == "\"" || c == "'" {
                        var k = j + 1
                        while k < n, chars[k] != c { k += 1 }
                        k = min(k + 1, n)
                        out.token(str(j, k), "string"); j = k
                    } else if c.isLetter || c == "_" || c == ":" {
                        var k = j
                        while k < n, chars[k].isLetter || chars[k].isNumber || "-_:.".contains(chars[k]) { k += 1 }
                        out.token(str(j, k), "attr"); j = k
                    } else if c == "/" || c == "?" || c == "=" {
                        out.token(String(c), "punct"); j += 1
                    } else {
                        out.text(String(c)); j += 1
                    }
                }
                if j < n { out.token(">", "punct"); j += 1 }
                i = j; continue
            }
            if chars[i] == "&" {
                var j = i + 1
                while j < n, j - i < 12, chars[j] != ";", !chars[j].isWhitespace { j += 1 }
                if j < n, chars[j] == ";" {
                    out.token(str(i, j + 1), "literal"); i = j + 1; continue
                }
            }
            out.text(String(chars[i])); i += 1
        }
        return out.finish()
    }
}
