import Foundation

/// Whose field it is, as WebKit says and not the page: a frame of another site has an address of
/// its own. There is none where nothing may be filled in.
nonisolated struct SignInPlace: Equatable {
    let host: String
    let origin: String

    init?(scheme: String, host: String, port: Int, page: URL?, trusted: (String) -> Bool) {
        guard scheme == "https", !host.isEmpty, page?.scheme == "https",
              let top = page?.host(), trusted(host), trusted(top)
        else { return nil }
        self.host = host
        origin = "https://\(host)" + (port == 0 || port == 443 ? "" : ":\(port)")
    }
}

/// What the script in a page's isolated world says of a field its reader has gone into.
nonisolated struct SignInField: Equatable {
    var token: String
    var frame: CGRect
    var pointer: CGPoint?
    var wantsPassword: Bool

    init?(_ body: [String: Any]) {
        guard let token = body["at"] as? String, let rect = body["rect"] as? [Double],
              rect.count == 4, rect.allSatisfy(\.isFinite) else { return nil }
        self.token = token
        frame = CGRect(x: rect[0], y: rect[1], width: rect[2], height: rect[3])
        if let point = body["pointer"] as? [Double], point.count == 2,
           point.allSatisfy(\.isFinite)
        {
            pointer = CGPoint(x: point[0], y: point[1])
        }
        wantsPassword = body["password"] as? Bool ?? true
    }

    /// Where the field is in the view, whose origin is at the top. A frame inside the page does not
    /// know where it is, but the click that went into the field says so.
    func placed(clicked: CGPoint?, scale: Double, inMainFrame: Bool) -> CGRect? {
        let offset: CGPoint
        if let pointer, let clicked {
            offset = CGPoint(x: clicked.x - pointer.x * scale, y: clicked.y - pointer.y * scale)
        } else if inMainFrame {
            offset = .zero
        } else {
            return nil
        }
        return CGRect(
            x: offset.x + frame.minX * scale, y: offset.y + frame.minY * scale,
            width: frame.width * scale, height: frame.height * scale
        )
    }
}
