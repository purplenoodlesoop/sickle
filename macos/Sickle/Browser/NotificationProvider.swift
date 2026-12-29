import Foundation
import WebKit

final nonisolated class NotificationProvider {
    struct Shown {
        var id: UInt64
        var title: String
        var body: String
        var tag: String
        var origin: String
    }

    typealias ManagerFunction = @convention(c) (OpaquePointer?) -> OpaquePointer?
    typealias SetProvider = @convention(c) (OpaquePointer?, UnsafeRawPointer?) -> Void
    typealias CopyString = @convention(c) (OpaquePointer?) -> OpaquePointer?
    typealias NotificationID = @convention(c) (OpaquePointer?) -> UInt64
    typealias StringToCF = @convention(c) (CFAllocator?, OpaquePointer?) -> Unmanaged<CFString>?
    typealias StringFromUTF8 = @convention(c) (UnsafePointer<CChar>) -> OpaquePointer?
    typealias MakeBoolean = @convention(c) (Bool) -> OpaquePointer?
    typealias MakeDictionary = @convention(c) () -> OpaquePointer?
    typealias SetItem = @convention(c) (OpaquePointer?, OpaquePointer?, OpaquePointer?) -> Bool
    typealias DidNotification = @convention(c) (OpaquePointer?, UInt64) -> Void
    typealias DidUpdate = @convention(c) (OpaquePointer?, OpaquePointer?, Bool) -> Void
    typealias Release = @convention(c) (OpaquePointer?) -> Void

    struct Client {
        var version: Int32 = 0
        var clientInfo: UnsafeRawPointer?
        var show: (@convention(c) (OpaquePointer?, OpaquePointer?, UnsafeRawPointer?) -> Void)?
        var cancel: (@convention(c) (OpaquePointer?, UnsafeRawPointer?) -> Void)?
        var didDestroyNotification: (@convention(c) (OpaquePointer?, UnsafeRawPointer?) -> Void)?
        var addNotificationManager: (@convention(c) (OpaquePointer?, UnsafeRawPointer?) -> Void)?
        var removeNotificationManager: (@convention(c) (OpaquePointer?, UnsafeRawPointer?) -> Void)?
        var notificationPermissions: (@convention(c) (UnsafeRawPointer?) -> OpaquePointer?)?
        var clearNotifications: (@convention(c) (OpaquePointer?, UnsafeRawPointer?) -> Void)?
    }

    nonisolated(unsafe) static let shared = NotificationProvider()
    var show: (Shown) -> Void = { _ in }
    var permissions: () -> [String: Bool] = { [:] }
    private var manager: OpaquePointer?
    private var client = Client()
    private let handle = dlopen("/System/Library/Frameworks/WebKit.framework/WebKit", RTLD_NOW)

    private func symbol<T>(_ name: String, as _: T.Type) -> T? {
        guard let handle, let found = dlsym(handle, name) else { return nil }
        return unsafeBitCast(found, to: T.self)
    }

    func attach(to pool: WKProcessPool) {
        guard let getManager = symbol("WKContextGetNotificationManager", as: ManagerFunction.self),
              let setProvider = symbol("WKNotificationManagerSetProvider", as: SetProvider.self)
        else { return }
        let context = OpaquePointer(Unmanaged.passUnretained(pool).toOpaque())
        manager = getManager(context)
        client.show = { page, notification, _ in
            NotificationProvider.shared.shown(notification, page: page)
        }
        client.addNotificationManager = { manager, _ in
            NotificationProvider.shared.manager = manager
        }
        client.notificationPermissions = { _ in NotificationProvider.shared.permissionDictionary() }
        withUnsafePointer(to: &client) { setProvider(manager, UnsafeRawPointer($0)) }
    }

    private func string(_ copy: String, of notification: OpaquePointer?) -> String {
        guard let copier = symbol(copy, as: CopyString.self),
              let toCF = symbol("WKStringCopyCFString", as: StringToCF.self),
              let release = symbol("WKRelease", as: Release.self),
              let wkString = copier(notification) else { return "" }
        defer { release(wkString) }
        return toCF(kCFAllocatorDefault, wkString)?.takeRetainedValue() as String? ?? ""
    }

    private func shown(_ notification: OpaquePointer?, page _: OpaquePointer?) {
        guard let idOf = symbol("WKNotificationGetID", as: NotificationID.self),
              let originOf = symbol("WKNotificationGetSecurityOrigin", as: ManagerFunction.self)
        else { return }
        let origin = originOf(notification)
        let shown = Shown(
            id: idOf(notification),
            title: string("WKNotificationCopyTitle", of: notification),
            body: string("WKNotificationCopyBody", of: notification),
            tag: string("WKNotificationCopyTag", of: notification),
            origin: string("WKSecurityOriginCopyToString", of: origin)
        )
        show(shown)
        symbol("WKNotificationManagerProviderDidShowNotification", as: DidNotification.self)?(
            manager, shown.id
        )
    }

    func clicked(_ id: UInt64) {
        symbol("WKNotificationManagerProviderDidClickNotification", as: DidNotification.self)?(
            manager, id
        )
    }

    /// WebKit takes one origin and its answer per call; it type-checks the origin and
    /// stops the process when handed anything else.
    func policyChanged(host: String, granted: Bool) {
        guard let manager,
              let update = symbol(
                  "WKNotificationManagerProviderDidUpdateNotificationPolicy", as: DidUpdate.self
              ),
              let makeString = symbol("WKStringCreateWithUTF8CString", as: StringFromUTF8.self),
              let makeOrigin = symbol("WKSecurityOriginCreateFromString", as: ManagerFunction.self),
              let release = symbol("WKRelease", as: Release.self)
        else { return }
        for spelling in ["https://\(host)", "http://\(host)"] {
            guard let string = makeString(spelling) else { continue }
            defer { release(string) }
            guard let origin = makeOrigin(string) else { continue }
            update(manager, origin, granted)
            release(origin)
        }
    }

    private func permissionDictionary() -> OpaquePointer? {
        guard let make = symbol("WKMutableDictionaryCreate", as: MakeDictionary.self),
              let setItem = symbol("WKDictionarySetItem", as: SetItem.self),
              let makeString = symbol("WKStringCreateWithUTF8CString", as: StringFromUTF8.self),
              let makeBoolean = symbol("WKBooleanCreate", as: MakeBoolean.self),
              let release = symbol("WKRelease", as: Release.self),
              let dictionary = make() else { return nil }
        for (host, granted) in permissions() {
            for origin in ["https://\(host)", "http://\(host)"] {
                let key = makeString(origin)
                let value = makeBoolean(granted)
                _ = setItem(dictionary, key, value)
                release(key)
                release(value)
            }
        }
        return dictionary
    }
}
