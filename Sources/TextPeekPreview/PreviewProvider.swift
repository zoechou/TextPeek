import Foundation
import QuickLookUI
import UniformTypeIdentifiers
import TextPeekCore

/// Data-based Quick Look preview (macOS 12+): we hand Quick Look a self-contained HTML page.
@objc(TextPeekPreviewProvider)
final class PreviewProvider: QLPreviewProvider, QLPreviewingController {
    func providePreview(for request: QLFilePreviewRequest) async throws -> QLPreviewReply {
        // Throwing (e.g. for binary files) makes Quick Look fall back to its default preview.
        let preview = try Renderer.render(fileURL: request.fileURL)
        let data = Data(preview.html.utf8)
        let size = preview.language == .markdown ? CGSize(width: 900, height: 1000) : CGSize(width: 1000, height: 800)
        let reply = QLPreviewReply(dataOfContentType: .html, contentSize: size) { reply in
            reply.stringEncoding = .utf8
            reply.title = preview.title
            return data
        }
        return reply
    }
}
