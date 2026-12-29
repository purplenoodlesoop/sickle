import AppKit
import UserNotifications
import WebKit

final class NotificationHost: NSObject, UNUserNotificationCenterDelegate {
    var permissions: () -> [String: Bool] = { [:] }
    var activate: (URL) -> Void = { _ in }
    var openWindow: (URL) -> WKWebView? = { _ in nil }
    private weak var store: WKWebsiteDataStore?
    private var authorised = false

    func attach(to store: WKWebsiteDataStore, pool: WKProcessPool) {
        UNUserNotificationCenter.current().delegate = self
        let provider = NotificationProvider.shared
        provider.permissions = { [weak self] in
            MainActor.assumeIsolated { self?.permissions() ?? [:] }
        }
        provider.show = { [weak self] shown in MainActor.assumeIsolated { self?.show(shown) } }
        provider.attach(to: pool)
        guard store.responds(to: NSSelectorFromString("_setDelegate:")) else { return }
        self.store = store
        store.setValue(self, forKey: "_delegate")
    }

    func policyChanged(host: String, granted: Bool) {
        NotificationProvider.shared.policyChanged(host: host, granted: granted)
    }

    private func show(_ shown: NotificationProvider.Shown) {
        let content = UNMutableNotificationContent()
        content.title = shown.title
        content.body = shown.body
        if !shown.tag.isEmpty { content.threadIdentifier = shown.tag }
        content.userInfo = ["origin": shown.origin, "page": NSNumber(value: shown.id)]
        NSLog("notifications: page notification %@ from %@", shown.title, shown.origin)
        deliver(UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        ))
    }

    @objc(notificationPermissionsForWebsiteDataStore:)
    func notificationPermissions(for _: WKWebsiteDataStore) -> [String: NSNumber] {
        var result: [String: NSNumber] = [:]
        for (host, granted) in permissions() {
            result["https://\(host)"] = NSNumber(value: granted)
            result["http://\(host)"] = NSNumber(value: granted)
        }
        return result
    }

    @objc(websiteDataStore:showNotification:)
    func websiteDataStore(_: WKWebsiteDataStore, show data: NSObject) {
        let field: (String) -> Any? = { key in
            data.responds(to: NSSelectorFromString(key)) ? data.value(forKey: key) : nil
        }
        let content = UNMutableNotificationContent()
        content.title = field("title") as? String ?? ""
        content.body = field("body") as? String ?? ""
        if let tag = field("tag") as? String, !tag.isEmpty { content.threadIdentifier = tag }
        var info: [String: Any] = [:]
        if let dictionary = field("dictionaryRepresentation") as? [String: Any],
           PropertyListSerialization.propertyList(dictionary, isValidFor: .binary)
        {
            info["data"] = dictionary
        }
        info["origin"] = (field("securityOrigin") as? URL)?.absoluteString
            ?? field("origin") as? String ?? ""
        info["persistent"] = field("serviceWorkerRegistrationURL") != nil
        content.userInfo = info
        let identifier = (field("uuid") as? UUID)?.uuidString ?? UUID().uuidString
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: nil)
        NSLog("notifications: show %@ from %@", content.title, info["origin"] as? String ?? "")
        deliver(request)
    }

    private func deliver(_ request: UNNotificationRequest) {
        let center = UNUserNotificationCenter.current()
        let report: (Error?) -> Void = { error in
            if let error { NSLog("notifications: not delivered: %@", error.localizedDescription) }
        }
        if authorised {
            center.add(request, withCompletionHandler: report)
            return
        }
        center.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, _ in
            guard granted else { return }
            DispatchQueue.main.async { self?.authorised = true }
            center.add(request, withCompletionHandler: report)
        }
    }

    @objc(websiteDataStore:getDisplayedNotificationsForWorkerOrigin:completionHandler:)
    func websiteDataStore(
        _: WKWebsiteDataStore,
        displayedFor origin: WKSecurityOrigin,
        completionHandler: @escaping ([[String: Any]]) -> Void
    ) {
        let wanted = Self.string(of: origin)
        UNUserNotificationCenter.current().getDeliveredNotifications { delivered in
            let found = delivered.compactMap { note -> [String: Any]? in
                let info = note.request.content.userInfo
                guard info["origin"] as? String == wanted else { return nil }
                return info["data"] as? [String: Any]
            }
            completionHandler(found)
        }
    }

    @objc(websiteDataStore:navigateToNotificationActionURL:)
    func websiteDataStore(_: WKWebsiteDataStore, navigateTo url: URL) {
        activate(url)
    }

    @objc(websiteDataStore:openWindow:fromServiceWorkerOrigin:completionHandler:)
    func websiteDataStore(
        _: WKWebsiteDataStore,
        open url: URL,
        from _: WKSecurityOrigin,
        completionHandler: @escaping (WKWebView?) -> Void
    ) {
        completionHandler(openWindow(url))
    }

    func userNotificationCenter(
        _: UNUserNotificationCenter,
        willPresent _: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    func userNotificationCenter(
        _: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let info = response.notification.request.content.userInfo
        if info["persistent"] as? Bool == true, let dictionary = info["data"] as? [String: Any] {
            clickPersistent(dictionary)
        }
        if let page = info["page"] as? NSNumber {
            NotificationProvider.shared.clicked(page.uint64Value)
        }
        if let origin = (info["origin"] as? String).flatMap(URL.init) {
            activate(origin)
        }
    }

    private func clickPersistent(_ dictionary: [String: Any]) {
        let selector =
            NSSelectorFromString("_processPersistentNotificationClick:completionHandler:")
        guard let store, store.responds(to: selector) else { return }
        let done: @convention(block) (Bool) -> Void = { _ in }
        _ = store.perform(selector, with: dictionary, with: done as AnyObject)
    }

    nonisolated static func string(of origin: WKSecurityOrigin) -> String {
        let port = origin.port == 0 ? "" : ":\(origin.port)"
        return "\(origin.protocol)://\(origin.host)\(port)"
    }
}
