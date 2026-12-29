import AppKit
import WebKit

/// Read access for local pages. The app is sandboxed, so it can read a file only when
/// the user picked it; a page also needs the files next to it, its styles, scripts and
/// images. Sickle asks once per folder, with the system's open panel, and keeps the
/// answer as a security-scoped bookmark so the page loads again after a relaunch. The
/// Downloads folder is always readable.
@MainActor
final class LocalFiles {
    static let shared = LocalFiles()
    private static let key = "Sickle.localFileGrants"
    private var granted: [URL] = []
    private var asking: Set<URL> = []

    private init() {
        let stored = UserDefaults.standard.array(forKey: Self.key) as? [Data] ?? []
        granted = stored.compactMap { data in
            var stale = false
            guard let url = try? URL(
                resolvingBookmarkData: data, options: .withSecurityScope,
                relativeTo: nil, bookmarkDataIsStale: &stale
            ), url.startAccessingSecurityScopedResource() else { return nil }
            return url
        }
    }

    nonisolated static var downloads: URL? {
        guard let home = getpwuid(getuid())?.pointee.pw_dir else { return nil }
        return URL(fileURLWithPath: String(cString: home)).appending(path: "Downloads")
    }

    nonisolated static func covers(_ root: URL, _ file: URL) -> Bool {
        let base = root.standardizedFileURL.path
        let path = file.standardizedFileURL.path
        return path == base || path.hasPrefix(base.hasSuffix("/") ? base : base + "/")
    }

    func readRoot(for file: URL) -> URL? {
        let roots = granted + (Self.downloads.map { [$0] } ?? [])
        return roots.filter { Self.covers($0, file) }
            .min { $0.path.count < $1.path.count }
    }

    /// Loads a local page with read access to its folder, asking for the folder first
    /// when no earlier answer covers it.
    func load(_ file: URL, into webView: WKWebView) {
        if let root = readRoot(for: file) {
            webView.loadFileURL(file, allowingReadAccessTo: root)
            return
        }
        let folder = file.deletingLastPathComponent()
        guard !asking.contains(folder) else { return }
        asking.insert(folder)
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.directoryURL = folder
        panel.prompt = "Allow"
        panel.message = "Allow Sickle to read “\(folder.lastPathComponent)” so "
            + "\(file.lastPathComponent) can load its styles, scripts and images."
        let finish = { [weak self, weak webView] (response: NSApplication.ModalResponse) in
            guard let self else { return }
            asking.remove(folder)
            if response == .OK, let chosen = panel.url, Self.covers(chosen, file) {
                grant(chosen)
            } else {
                grant(file)
            }
            guard let webView else { return }
            webView.loadFileURL(file, allowingReadAccessTo: readRoot(for: file) ?? file)
        }
        if let window = webView.window ?? NSApp.keyWindow {
            panel.beginSheetModal(for: window, completionHandler: finish)
        } else {
            finish(panel.runModal())
        }
    }

    private func grant(_ url: URL) {
        guard !granted.contains(url),
              let data = try? url.bookmarkData(
                  options: [.withSecurityScope, .securityScopeAllowOnlyReadAccess],
                  includingResourceValuesForKeys: nil, relativeTo: nil
              ) else { return }
        _ = url.startAccessingSecurityScopedResource()
        granted.append(url)
        var stored = UserDefaults.standard.array(forKey: Self.key) as? [Data] ?? []
        stored.append(data)
        UserDefaults.standard.set(stored, forKey: Self.key)
    }

    /// File → Open File…: picks a page and opens it as a new tab.
    func pick(in window: NSWindow?, then open: @escaping (URL) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        let done = { (response: NSApplication.ModalResponse) in
            guard response == .OK else { return }
            panel.urls.forEach(open)
        }
        if let window {
            panel.beginSheetModal(for: window, completionHandler: done)
        } else {
            done(panel.runModal())
        }
    }
}

extension WKWebView {
    /// Loads a web address, or a local page with read access to its folder.
    func open(_ url: URL) {
        if url.isFileURL {
            LocalFiles.shared.load(url, into: self)
        } else {
            load(URLRequest(url: url))
        }
    }
}
