import Foundation

public enum Language: String, CaseIterable {
    case markdown, yaml, toml, ini, json, xml, shell, python, ruby, javascript, swift, go, rust, cLike, sql, lua, css, plain

    public var displayName: String {
        switch self {
        case .markdown: return "Markdown"
        case .yaml: return "YAML"
        case .toml: return "TOML"
        case .ini: return "INI / Config"
        case .json: return "JSON"
        case .xml: return "XML / HTML"
        case .shell: return "Shell"
        case .python: return "Python"
        case .ruby: return "Ruby"
        case .javascript: return "JavaScript / TypeScript"
        case .swift: return "Swift"
        case .go: return "Go"
        case .rust: return "Rust"
        case .cLike: return "C-family"
        case .sql: return "SQL"
        case .lua: return "Lua"
        case .css: return "CSS"
        case .plain: return "Plain Text"
        }
    }

    public static func detect(for url: URL) -> Language {
        let name = url.lastPathComponent.lowercased()
        switch name {
        case "dockerfile", "containerfile", "makefile", "gnumakefile":
            return .shell
        case "brewfile", "gemfile", "podfile", "rakefile", "vagrantfile", "fastfile":
            return .ruby
        case ".gitignore", ".dockerignore", ".npmignore", ".env", ".bashrc", ".zshrc", ".profile", ".bash_profile", ".zprofile":
            return .shell
        case ".editorconfig", ".gitconfig", ".gitattributes", ".npmrc":
            return .ini
        case "cargo.lock", "poetry.lock", "uv.lock", "pipfile":
            return .toml
        default: break
        }
        return fromExtension(url.pathExtension.lowercased()) ?? .plain
    }

    static func fromExtension(_ ext: String) -> Language? {
        switch ext {
        case "md", "markdown", "mdown", "mkd", "mkdn", "mdwn", "mdtxt", "mdtext", "rmd", "mdx", "qmd": return .markdown
        case "yml", "yaml": return .yaml
        case "toml": return .toml
        case "ini", "cfg", "conf", "config", "properties", "editorconfig", "gitconfig", "desktop", "service", "inf", "reg": return .ini
        case "json", "jsonc", "json5", "geojson", "webmanifest", "jsonl", "ndjson", "ipynb": return .json
        case "xml", "plist", "html", "htm", "xhtml", "svg", "xsd", "xsl", "csproj", "vue", "storyboard", "xib": return .xml
        case "sh", "bash", "zsh", "fish", "ksh", "env", "envrc", "gitignore", "dockerignore", "command", "tool", "mk", "make": return .shell
        case "py", "pyw", "pyi": return .python
        case "rb", "rake", "gemspec", "podspec": return .ruby
        case "js", "mjs", "cjs", "jsx", "ts", "mts", "cts", "tsx": return .javascript
        case "swift": return .swift
        case "go": return .go
        case "rs": return .rust
        case "c", "h", "cc", "cpp", "cxx", "hpp", "hh", "hxx", "m", "mm", "java", "kt", "kts", "scala", "cs", "dart",
             "gradle", "groovy", "proto", "php", "zig", "v", "d": return .cLike
        case "sql", "psql", "mysql": return .sql
        case "lua": return .lua
        case "css", "scss", "sass", "less": return .css
        default: return nil
        }
    }

    /// Maps a markdown fence info string (```yaml) to a language.
    static func fromFenceName(_ name: String) -> Language? {
        switch name.lowercased() {
        case "yaml", "yml": return .yaml
        case "toml": return .toml
        case "ini", "conf", "cfg", "properties": return .ini
        case "json", "jsonc", "json5": return .json
        case "xml", "html", "plist", "svg": return .xml
        case "sh", "bash", "zsh", "shell", "console", "fish", "dockerfile", "makefile", "env", "dotenv": return .shell
        case "py", "python": return .python
        case "rb", "ruby": return .ruby
        case "js", "javascript", "ts", "typescript", "jsx", "tsx": return .javascript
        case "swift": return .swift
        case "go", "golang": return .go
        case "rs", "rust": return .rust
        case "c", "h", "cpp", "c++", "objc", "objective-c", "java", "kotlin", "kt", "scala", "cs", "csharp", "dart", "php", "proto", "groovy", "zig":
            return .cLike
        case "sql": return .sql
        case "lua": return .lua
        case "css", "scss", "less": return .css
        default: return nil
        }
    }
}
