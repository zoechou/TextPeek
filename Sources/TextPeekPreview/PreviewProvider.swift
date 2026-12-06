import AppKit
import QuickLookUI
import WebKit
import TextPeekCore

/// View-based Quick Look preview: we host our own WKWebView so JavaScript (mermaid.js) can run.
/// Data-based previews (QLPreviewProvider) render HTML with JavaScript disabled.
@objc(TextPeekPreviewViewController)
final class PreviewViewController: NSViewController, QLPreviewingController, WKNavigationDelegate {
    private var webView: WKWebView!
    private var pendingCompletion: ((Error?) -> Void)?

    override func loadView() {
        Assets.resourceDirectory = Bundle.main.resourceURL

        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        webView = WKWebView(frame: NSRect(x: 0, y: 0, width: 900, height: 1000), configuration: config)
        webView.navigationDelegate = self
        webView.autoresizingMask = [.width, .height]
        view = webView
        preferredContentSize = NSSize(width: 900, height: 1000)
    }

    func preparePreviewOfFile(at url: URL, completionHandler handler: @escaping (Error?) -> Void) {
        let preview: RenderedPreview
        do {
            // Throwing (e.g. for binary files) makes Quick Look fall back to its default preview.
            preview = try Renderer.render(fileURL: url)
        } catch {
            handler(error)
            return
        }
        pendingCompletion = handler
        webView.loadHTMLString(preview.html, baseURL: url.deletingLastPathComponent())

        // Never leave Quick Look waiting if WebKit doesn't report back.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.finish(nil) }
    }

    private func finish(_ error: Error?) {
        guard let completion = pendingCompletion else { return }
        pendingCompletion = nil
        completion(error)
    }

    // MARK: WKNavigationDelegate

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { finish(nil) }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { finish(error) }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { finish(error) }

    /// Open clicked links in the default browser instead of navigating inside the preview.
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.navigationType == .linkActivated, let url = action.request.url {
            if url.fragment != nil, url.absoluteString.hasPrefix(webView.url?.absoluteString ?? "\u{0}") {
                decisionHandler(.allow)   // in-page anchors (footnotes, headings)
                return
            }
            NSWorkspace.shared.open(url)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }
}
