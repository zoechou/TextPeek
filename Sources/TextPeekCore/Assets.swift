import Foundation

/// Bundled JavaScript assets (e.g. mermaid.js). The host process tells us where they live:
/// the Quick Look extension uses its bundle's Resources folder, the CLI uses Resources/vendor in the repo.
public enum Assets {
    public static var resourceDirectory: URL? {
        didSet { cachedMermaid = nil }
    }

    private static var cachedMermaid: String??

    static var mermaidScript: String? {
        if let cached = cachedMermaid { return cached }
        let script = resourceDirectory
            .flatMap { try? String(contentsOf: $0.appendingPathComponent("mermaid.min.js"), encoding: .utf8) }
            .map { $0.replacingOccurrences(of: "</script", with: "<\\/script") }
        cachedMermaid = .some(script)
        return script
    }

    static func mermaidBootstrap(_ script: String) -> String {
        """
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
}
