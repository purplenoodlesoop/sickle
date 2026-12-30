import Foundation

nonisolated enum CaptureKind: String, Codable, Sendable {
    case camera
    case microphone
    case cameraAndMicrophone
    case location
    case notifications

    var wording: String {
        switch self {
        case .camera: "use your camera"
        case .microphone: "use your microphone"
        case .cameraAndMicrophone: "use your camera and microphone"
        case .location: "see your location"
        case .notifications: "show notifications"
        }
    }

    var title: String {
        switch self {
        case .camera: "Camera"
        case .microphone: "Microphone"
        case .cameraAndMicrophone: "Camera and microphone"
        case .location: "Location"
        case .notifications: "Notifications"
        }
    }
}

nonisolated struct CaptureAnswer: Hashable, Codable, Sendable {
    var host: String
    var kind: CaptureKind
    var granted: Bool
}

nonisolated struct SiteAnswers: Hashable, Codable, Sendable {
    var capture: [CaptureAnswer]
    var appLinks: [String]
    var zoom: [String: Double]

    static let none = SiteAnswers(capture: [], appLinks: [], zoom: [:])

    init(capture: [CaptureAnswer], appLinks: [String], zoom: [String: Double]) {
        self.capture = capture
        self.appLinks = appLinks
        self.zoom = zoom
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        capture = try container.decodeIfPresent([CaptureAnswer].self, forKey: .capture) ?? []
        appLinks = try container.decodeIfPresent([String].self, forKey: .appLinks) ?? []
        zoom = try container.decodeIfPresent([String: Double].self, forKey: .zoom) ?? [:]
    }

    /// The sites that may show notifications from now on, or no longer may.
    func notificationChanges(since earlier: SiteAnswers) -> [String: Bool] {
        let answers = notificationAnswers, before = earlier.notificationAnswers
        let gone = before.filter { answers[$0.key] == nil }.mapValues { _ in false }
        return answers.filter { before[$0.key] != $0.value }.merging(gone) { new, _ in new }
    }

    private var notificationAnswers: [String: Bool] {
        let answers = capture.filter { $0.kind == .notifications }.map { ($0.host, $0.granted) }
        return Dictionary(answers, uniquingKeysWith: { _, last in last })
    }

    func captureAnswer(host: String, kind: CaptureKind) -> Bool? {
        if let exact = capture.first(where: { $0.host == host && $0.kind == kind }) {
            return exact.granted
        }
        guard kind == .camera || kind == .microphone else { return nil }
        return capture.first { $0.host == host && $0.kind == .cameraAndMicrophone }?.granted
    }

    func answering(host: String, kind: CaptureKind, granted: Bool) -> SiteAnswers {
        var next = self
        next.capture.removeAll { $0.host == host && $0.kind == kind }
        next.capture.append(CaptureAnswer(host: host, kind: kind, granted: granted))
        return next
    }

    func forgetting(host: String, kind: CaptureKind) -> SiteAnswers {
        var next = self
        next.capture.removeAll { $0.host == host && $0.kind == kind }
        return next
    }

    static func appLinkKey(host: String, scheme: String) -> String {
        "\(host.lowercased()) \(scheme.lowercased())"
    }

    func allowsAppLink(host: String, scheme: String) -> Bool {
        appLinks.contains(Self.appLinkKey(host: host, scheme: scheme))
    }

    func allowingAppLink(host: String, scheme: String) -> SiteAnswers {
        var next = self
        let key = Self.appLinkKey(host: host, scheme: scheme)
        if !next.appLinks.contains(key) { next.appLinks.append(key) }
        return next
    }

    func zoom(for host: String) -> Double {
        zoom[host] ?? 1
    }

    func zooming(_ host: String, to level: Double) -> SiteAnswers {
        var next = self
        if abs(level - 1) < 0.001 {
            next.zoom[host] = nil
        } else {
            next.zoom[host] = level
        }
        return next
    }
}
