import Foundation

/// Bundled JavaScript/CSS (mermaid.js, KaTeX). The host process tells us where they live:
/// the Quick Look extension uses its bundle's Resources folder, the CLI uses Resources/vendor in the repo.
/// Each library is inlined only into pages that need it.
public enum Assets {
    public static var resourceDirectory: URL? {
        didSet { cache.removeAll() }
    }

    private static var cache: [String: String] = [:]

    private static func load(_ name: String) -> String? {
        if let cached = cache[name] { return cached }
        guard let url = resourceDirectory?.appendingPathComponent(name),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
        // Keep the library from terminating the inline <script>/<style> element early.
        let safe = text.replacingOccurrences(of: "</script", with: "<\\/script")
                       .replacingOccurrences(of: "</style", with: "<\\/style")
        cache[name] = safe
        return safe
    }

    static func mermaidBootstrap() -> String {
        guard let script = load("mermaid.min.js") else { return "" }
        return """
        <script>\(script)</script>
        <script>
        (function () {
          var dark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
          mermaid.initialize({ startOnLoad: false, securityLevel: 'strict', theme: dark ? 'dark' : 'default' });
          mermaid.run({ querySelector: 'pre.mermaid' }).catch(function (e) { console.error(e); });
        })();
        </script>
        """
    }

    static func katexBootstrap() -> String {
        guard let css = load("katex.inline.css"), let script = load("katex.min.js") else { return "" }
        return """
        <style>\(css)</style>
        <script>\(script)</script>
        <script>
        document.querySelectorAll('.math').forEach(function (el) {
          try {
            katex.render(el.textContent, el, { displayMode: el.classList.contains('math-display'), throwOnError: false });
            el.classList.add('katex-rendered');
          } catch (e) { console.error(e); }
        });
        </script>
        """
    }
}
