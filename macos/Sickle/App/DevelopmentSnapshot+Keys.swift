#if DEBUG
    import AppKit

    extension DevelopmentSnapshot {
        static func logStores(_ environment: [String: String]) {
            guard environment["SICKLE_SNAPSHOT_STORES"] != nil,
                  let configurationClass = NSClassFromString("_WKWebsiteDataStoreConfiguration")
                  as? NSObject.Type else { return }
            let keys = [
                "_generalStorageDirectory", "_webStorageDirectory", "_indexedDBDatabaseDirectory",
                "_serviceWorkerRegistrationDirectory", "_cacheStorageDirectory",
                "_networkCacheDirectory", "_resourceLoadStatisticsDirectory",
                "_cookieStorageFile", "_hstsStorageDirectory", "_mediaKeysStorageDirectory",
                "_applicationCacheDirectory", "_mediaCacheDirectory",
                "_deviceIdHashSaltsStorageDirectory",
                "_alternativeServicesStorageDirectory", "_searchFieldHistoryDirectory",
                "_standaloneApplicationURL", "identifier",
            ]
            let plain = configurationClass.init()
            let selector = NSSelectorFromString("initWithIdentifier:")
            let allocated = (configurationClass as AnyObject)
                .perform(NSSelectorFromString("alloc"))?
                .takeUnretainedValue() as? NSObject
            let named = allocated?.responds(to: selector) == true
                ? allocated?.perform(
                    selector,
                    with: UUID(uuidString: "6B1E8F2A-1111-4C3D-9E0F-ABCDEF012345") as NSUUID?
                )?
                .takeUnretainedValue() as? NSObject
                : nil
            let spellings = keys + keys.map { String($0.dropFirst()) }
            for key in spellings where key.hasPrefix("_") || !keys.contains("_" + key) || true {
                let before = plain.responds(to: NSSelectorFromString(key))
                    ? String(describing: plain.value(forKey: key)) : "n/a"
                let after = named?.responds(to: NSSelectorFromString(key)) == true
                    ? String(describing: named?.value(forKey: key)) : "n/a"
                NSLog("snapshot: store %@ default=%@ named=%@", key, before, after)
            }
        }

        static func sendKey(_ environment: [String: String], context: AppContext) async {
            guard let spec = environment["SICKLE_SNAPSHOT_KEY"],
                  let window = context.windows.current?.window else { return }
            let parts = spec.split(separator: "+").map(String.init)
            var flags: NSEvent.ModifierFlags = []
            for part in parts.dropLast() {
                switch part {
                case "cmd": flags.insert(.command)
                case "alt": flags.insert(.option)
                case "shift": flags.insert(.shift)
                case "ctrl": flags.insert(.control)
                default: break
                }
            }
            let key = parts.last ?? ""
            let characters = CommandMenu.equivalent(of: key) ?? key
            let keyCode: UInt16 = switch key {
            case "ArrowLeft": 123
            case "ArrowRight": 124
            case "ArrowDown": 125
            case "ArrowUp": 126
            default: 0
            }
            guard let event = NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0,
                windowNumber: window.windowNumber, context: nil, characters: characters,
                charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode
            ) else { return }
            NSLog("snapshot: key %@ before %@", spec, context.windows.current?.space?.name ?? "")
            NSApp.sendEvent(event)
            try? await Task.sleep(for: .milliseconds(600))
            NSLog(
                "snapshot: key %@ after %@ sidebar %.0f power %@", spec,
                context.windows.current?.space?.name ?? "",
                context.windows.current?.sidebarWidth ?? 0, String(Power.constrained)
            )
        }
    }
#endif
