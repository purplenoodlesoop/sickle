import Foundation

nonisolated enum ExtensionShim {
    static let file = "sickle-shim.js"
    static let backgroundFile = "sickle-background.js"
    static let source = ExtensionShimScript.source

    static func apply(to package: URL) throws {
        let files = FileManager.default
        let shim = package.appending(path: file)
        if let present = try? String(contentsOf: shim, encoding: .utf8) {
            if present != source {
                try source.write(to: shim, atomically: true, encoding: .utf8)
            }
            return
        }
        let manifestFile = package.appending(path: "manifest.json")
        let data = try Data(contentsOf: manifestFile)
        guard var manifest = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ExtensionPackage.Failure.noManifest
        }
        try source.write(to: shim, atomically: true, encoding: .utf8)
        manifest["background"] = try patchedBackground(manifest["background"], in: package)
        manifest["content_scripts"] = patchedContentScripts(manifest["content_scripts"])
        for page in pages(in: manifest) {
            try patchPage(page, in: package)
        }
        let patched = try JSONSerialization.data(
            withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys]
        )
        try patched.write(to: manifestFile, options: .atomic)
    }

    private static func patchedBackground(_ value: Any?, in package: URL) throws -> Any? {
        guard var background = value as? [String: Any] else { return value }
        if let worker = background["service_worker"] as? String {
            let module = (background["type"] as? String) == "module"
            let wrapper = module
                ? "import \"/\(file)\";\nimport \"/\(worker)\";\n"
                : "importScripts(\"/\(file)\", \"/\(worker)\");\n"
            try wrapper.write(
                to: package.appending(path: backgroundFile), atomically: true, encoding: .utf8
            )
            background["service_worker"] = backgroundFile
        } else if let scripts = background["scripts"] as? [String] {
            background["scripts"] = [file] + scripts
        } else if let page = background["page"] as? String {
            try patchPage(page, in: package)
        }
        return background
    }

    private static func patchedContentScripts(_ value: Any?) -> Any? {
        guard let entries = value as? [[String: Any]] else { return value }
        return entries.map { entry -> [String: Any] in
            guard let scripts = entry["js"] as? [String] else { return entry }
            var next = entry
            next["js"] = [file] + scripts
            return next
        }
    }

    static func pages(in manifest: [String: Any]) -> [String] {
        var found: [String] = []
        for key in ["action", "browser_action", "page_action"] {
            if let popup = (manifest[key] as? [String: Any])?["default_popup"] as? String {
                found.append(popup)
            }
        }
        if let page = manifest["options_page"] as? String { found.append(page) }
        if let page = (manifest["options_ui"] as? [String: Any])?["page"] as? String {
            found.append(page)
        }
        if let page = (manifest["side_panel"] as? [String: Any])?["default_path"] as? String {
            found.append(page)
        }
        if let page = manifest["devtools_page"] as? String { found.append(page) }
        for (_, value) in manifest["chrome_url_overrides"] as? [String: String] ?? [:] {
            found.append(value)
        }
        return found.filter { !$0.isEmpty }
    }

    static func contained(_ path: String, in package: URL) -> URL? {
        let trimmed = path.hasPrefix("/") ? String(path.dropFirst()) : path
        let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
        guard !trimmed.isEmpty, !parts.contains(".."), !parts.contains("") else { return nil }
        let root = package.standardizedFileURL.resolvingSymlinksInPath().path
        let file = package.appending(path: trimmed).standardizedFileURL
        guard file.resolvingSymlinksInPath().path.hasPrefix(root + "/") else { return nil }
        return file
    }

    private static func patchPage(_ path: String, in package: URL) throws {
        guard let file = contained(path, in: package),
              var html = try? String(contentsOf: file, encoding: .utf8) else { return }
        let tag = "<script src=\"/\(Self.file)\"></script>"
        guard !html.contains(tag) else { return }
        html.insert(contentsOf: tag, at: insertionPoint(in: html))
        try html.write(to: file, atomically: true, encoding: .utf8)
    }

    static func insertionPoint(in html: String) -> String.Index {
        for opener in ["<head", "<html", "<!doctype"] {
            guard let range = html.range(of: opener, options: .caseInsensitive),
                  let close = html[range.upperBound...].firstIndex(of: ">") else { continue }
            return html.index(after: close)
        }
        return html.startIndex
    }
}
