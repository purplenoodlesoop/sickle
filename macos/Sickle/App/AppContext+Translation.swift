import Foundation

extension AppContext {
    func wireTranslation() {
        registry.translationBatch = { [weak self] host, start, texts, total in
            self?.translator.received(tab: host.id, start: start, texts: texts, total: total)
        }
        translator.apply = { [weak self] tab, start, texts in
            self?.registry.host(tab)?.applyTranslation(start: start, texts: texts)
        }
        translator.pageTranslated = { [weak self] tab in
            self?.windows.controllers.first { $0.space?.tab(tab) != nil }?.showToast(
                "Translated",
                undo: nil
            )
        }
        translator.failed = { [weak self] tab, reason in
            self?.windows.controllers.first { $0.space?.tab(tab) != nil }?
                .showToast("Could not translate: \(reason)", undo: nil)
        }
    }

    func translate(_ tab: TabID) {
        guard let host = registry.host(tab) else { return }
        windows.current?.showToast("Translating…", undo: nil)
        host.translate()
    }
}
