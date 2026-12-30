import AppKit
import WebKit

final class Downloads: NSObject {
    struct Entry {
        var id: DownloadID
        var download: WKDownload?
        var name: String
        var destination: URL?
        var received: Int64
        var expected: Int64
        var state: DownloadState
        var resumeData: Data?
    }

    private(set) var entries: [Entry] = []
    var changed: () -> Void = {}
    private lazy var resumer = WKWebView(frame: .zero)

    var views: [DownloadView] {
        entries.map {
            DownloadView(
                id: $0.id.rawValue,
                name: $0.name,
                progress: $0.expected > 0 ? Double($0.received) / Double($0.expected) : 0,
                state: $0.state
            )
        }
    }

    /// What quitting would stop. A paused download goes on only from data that is in memory.
    var unfinished: Int {
        entries.count { $0.state == .running || $0.state == .paused }
    }

    func isRunning(from page: WKWebView) -> Bool {
        entries.contains { $0.state == .running && $0.download?.webView === page }
    }

    func track(_ download: WKDownload, suggested name: String) {
        download.delegate = self
        entries.append(
            Entry(
                id: .fresh(),
                download: download,
                name: name,
                destination: nil,
                received: 0,
                expected: 0,
                state: .running,
                resumeData: nil
            )
        )
        changed()
    }

    func perform(_ action: String, on id: DownloadID) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        let entry = entries[index]
        switch action {
        case "open": entry.destination.map { NSWorkspace.shared.open($0) }
        case "reveal": entry.destination
            .map { NSWorkspace.shared.activateFileViewerSelecting([$0]) }
        case "copyPath":
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(entry.destination?.path ?? "", forType: .string)
        case "pause":
            entry.download?.cancel { [weak self] data in
                MainActor.assumeIsolated { self?.stopped(id, resumeData: data) }
            }
        case "resume":
            resume(id)
        case "cancel":
            entry.download?.cancel { _ in }
            entries[index].state = .failed
        case "dismiss":
            entries.remove(at: index)
        default:
            break
        }
        changed()
    }

    private func stopped(_ id: DownloadID, resumeData: Data?) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        entries[index].download = nil
        entries[index].resumeData = resumeData
        entries[index].state = resumeData == nil ? .failed : .paused
        changed()
    }

    private func resume(_ id: DownloadID) {
        guard let index = entries.firstIndex(where: { $0.id == id }),
              let data = entries[index].resumeData else { return }
        entries[index].resumeData = nil
        entries[index].state = .running
        resumer.resumeDownload(fromResumeData: data) { [weak self] download in
            MainActor.assumeIsolated { self?.resumed(id, with: download) }
        }
    }

    private func resumed(_ id: DownloadID, with download: WKDownload) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        download.delegate = self
        entries[index].download = download
        changed()
    }

    private func update(_ download: WKDownload, _ transform: (inout Entry) -> Void) {
        guard let index = entries.firstIndex(where: { $0.download === download }) else { return }
        transform(&entries[index])
        changed()
    }
}

extension Downloads: WKDownloadDelegate {
    func download(
        _ download: WKDownload,
        decideDestinationUsing response: URLResponse,
        suggestedFilename: String
    ) async -> URL? {
        let folder = Self.folder
        let destination = folder.appending(path: Self.uniqueName(suggestedFilename, in: folder))
        update(download) {
            $0.name = destination.lastPathComponent
            $0.destination = destination
            $0.expected = response.expectedContentLength
        }
        return destination
    }

    func download(
        _ download: WKDownload,
        didReceive _: Int64,
        totalBytesWritten: Int64,
        totalBytesExpectedToWrite: Int64
    ) {
        update(download) {
            $0.received = totalBytesWritten
            $0.expected = max(totalBytesExpectedToWrite, $0.expected)
        }
    }

    func downloadDidFinish(_ download: WKDownload) {
        update(download) {
            $0.state = .done
            $0.received = max($0.received, $0.expected)
        }
    }

    func download(_ download: WKDownload, didFailWithError _: Error, resumeData: Data?) {
        update(download) {
            $0.download = nil
            $0.resumeData = resumeData
            $0.state = resumeData == nil ? .failed : .paused
        }
    }

    /// The user's own Downloads folder. In the sandbox `FileManager` answers with the
    /// container's copy, which WebKit's network process cannot write to, so every
    /// download was cancelled the moment it was given that destination.
    static var folder: URL {
        let home = getpwuid(getuid()).flatMap { String(cString: $0.pointee.pw_dir) }
            ?? NSHomeDirectory()
        return URL(fileURLWithPath: home, isDirectory: true).appending(path: "Downloads")
    }

    private static func uniqueName(_ name: String, in folder: URL) -> String {
        var candidate = name
        var counter = 2
        let stem = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        while FileManager.default.fileExists(atPath: folder.appending(path: candidate).path) {
            candidate = ext.isEmpty ? "\(stem) \(counter)" : "\(stem) \(counter).\(ext)"
            counter += 1
        }
        return candidate
    }
}
