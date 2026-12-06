import Foundation
import TextPeekCore

// Usage: textpeek-render <file> [out.html]
// Renders a file exactly like the Quick Look extension does. Handy for testing without reloading Quick Look.
let args = CommandLine.arguments
guard args.count >= 2 else {
    FileHandle.standardError.write("usage: textpeek-render <file> [out.html]\n".data(using: .utf8)!)
    exit(64)
}
// Resources/vendor next to this source tree, unless overridden.
Assets.resourceDirectory = ProcessInfo.processInfo.environment["TEXTPEEK_RESOURCES"].map { URL(fileURLWithPath: $0) }
    ?? URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../Resources/vendor").standardized

do {
    let preview = try Renderer.render(fileURL: URL(fileURLWithPath: args[1]))
    if args.count >= 3 {
        try preview.html.write(toFile: args[2], atomically: true, encoding: .utf8)
    } else {
        print(preview.html)
    }
} catch RenderError.binaryFile {
    FileHandle.standardError.write("binary file, no preview\n".data(using: .utf8)!)
    exit(1)
} catch {
    FileHandle.standardError.write("error: \(error)\n".data(using: .utf8)!)
    exit(1)
}
