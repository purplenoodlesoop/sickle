#if DEBUG
    import AppKit

    extension DevelopmentSnapshot {
        static func buttons(in view: NSView?) -> [NSButton] {
            guard let view else { return [] }
            return (view as? NSButton).map { [$0] } ?? view.subviews.flatMap { buttons(in: $0) }
        }

        /// Runs the everyday changes through the same calls the sidebar and menus make, and
        /// logs whether Swift's copy of the core's state shows each result: open, pin, Favorite,
        /// Split View, folders, close, a new Space, a private window. Everything it makes it
        /// removes again. Run with SICKLE_SNAPSHOT_SHOW=drive and read the DRIVE lines.
        static func drive(_ window: BrowserWindowController, _ context: AppContext) async {
            guard let host = window.host else { return }
            let driver = Driver(window: window, context: context, host: host)
            driver.clear()
            guard let opened = await driver.tiers() else { return }
            guard let closed = await driver.closing() else { return }
            await driver.spaces()
            await driver.clean([opened.0, opened.1, closed])
            NSLog("DRIVE done")
        }
    }

    @MainActor
    private struct Driver {
        let window: BrowserWindowController
        let context: AppContext
        let host: SidebarHostImpl
        var store: AppStore { context.store }
        var space: SpaceID { window.spaceID }

        static func page(_ name: String) -> URL {
            URL(string: "https://example.com/?drive=\(name)") ?? URL(filePath: "/")
        }

        func wait(_ ms: Int = 700) async { try? await Task.sleep(for: .milliseconds(ms)) }

        func check(_ name: String, _ ok: Bool) {
            NSLog("DRIVE %@ %@", ok ? "ok" : "FAIL", name)
        }

        func clear() {
            for tab in store.state.spaces.flatMap(\.tabs)
                where tab.url.absoluteString == "https://example.com/"
            {
                store.dispatch(.tab(.remove(tab.id)))
            }
            for entry in store.state.archive
                where entry.tab.url.absoluteString == "https://example.com/"
            {
                store.dispatch(.archive(.remove(entry.tab.id)))
            }
        }

        func tiers() async -> (TabID, TabID)? {
            guard let a = context.open(Self.page("a"), in: space),
                  let b = context.open(Self.page("b"), in: space, select: false)
            else { return nil }
            await wait()
            check("open selects", store.state.space(space)?.selected == a)
            check("open loads", context.registry.isLive(a) && context.registry.isLive(b))
            host.pinTab(id: a.rawValue); await wait()
            check("pin", store.state.tier(of: a) == .pinned && store.state.tab(a)?.home != nil)
            host.unpinTab(id: a.rawValue); await wait()
            check("unpin", store.state.tier(of: a) == .today)
            host.favoriteTab(id: b.rawValue); await wait()
            check("favorite", store.state.tier(of: b) == .favorites)
            host.unfavoriteTab(id: b.rawValue); await wait()
            check("unfavorite", store.state.tier(of: b) == .today)
            await folders(a, b)
            return (a, b)
        }

        func folders(_ a: TabID, _ b: TabID) async {
            host.splitTabs(id: a.rawValue, withId: b.rawValue); await wait()
            let split = store.state.space(space)?.selected
            check("split", split.flatMap { store.state.split($0) }?.panes.count == 2)
            check("split loads both", context.registry.isLive(a) && context.registry.isLive(b))
            if let split { host.splitToFolder(splitId: split.rawValue) }
            await wait()
            let folder = store.state.space(space)?.pinned.compactMap(\.folder)
                .first { $0.tabs.contains { $0.id == a } }
            check("split to folder", folder != nil)
            guard let folder else { return }
            host.toggleFolder(id: folder.id.rawValue); await wait()
            check("fold", store.state.folder(folder.id)?.1.collapsed == true)
            host.deleteFolder(id: folder.id.rawValue); await wait()
            check(
                "delete folder archives",
                store.state.tab(a) == nil && store.state.archive.contains { $0.tab.id == a }
            )
        }

        func closing() async -> TabID? {
            guard let c = context.open(Self.page("c"), in: space) else { return nil }
            await wait()
            host.closeTab(id: c.rawValue); await wait()
            check(
                "close archives",
                store.state.tab(c) == nil && store.state.archive.contains { $0.tab.id == c }
            )
            check("close unloads", !context.registry.isLive(c))
            return c
        }

        func spaces() async {
            let home = space
            host.createSpace(name: "Drive Space"); await wait(1500)
            let created = store.state.spaces.first { $0.name == "Drive Space" }
            check("new space shown in window", created != nil && window.spaceID == created?.id)
            context.windows.show(home, in: window); await wait()
            check("switched back", window.spaceID == home)
            if let created { store.dispatch(.space(.remove(created.id))) }
            context.windows.openPrivate(url: Self.page("p")); await wait(2000)
            let privateWindow = context.windows.privateWindow
            check("private window", privateWindow?.space?.isPrivate == true)
            privateWindow?.window?.performClose(nil); await wait()
            check("private space removed", !store.state.spaces.contains(where: \.isPrivate))
        }

        func clean(_ ids: [TabID]) async {
            for id in ids {
                store.dispatch(.archive(.remove(id)))
                store.dispatch(.tab(.remove(id)))
            }
            await wait()
            check("cleaned", ids.allSatisfy { id in
                store.state.tab(id) == nil && !store.state.archive.contains { $0.tab.id == id }
            } && !store.state.spaces.contains { $0.name == "Drive Space" })
        }
    }
#endif
