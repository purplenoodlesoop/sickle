import WebKit

extension TabHost {
    func observe() {
        observations = [
            webView.observe(\.title) { [weak self] view, _ in
                guard let self else { return }
                MainActor.assumeIsolated {
                    self.store.dispatch(.tab(.titled(self.id, view.title ?? "")))
                    self.tabChanged(self, .title)
                }
            },
            webView.observe(\.url) { [weak self] view, _ in
                guard let self, let url = view.url else { return }
                MainActor.assumeIsolated {
                    self.store.dispatch(.tab(.navigated(
                        self.id,
                        url: url,
                        title: view.title ?? ""
                    )))
                    self.tabChanged(self, .URL)
                    self.applyZoom(for: url)
                }
            },
            webView.observe(\.isLoading) { [weak self] view, _ in
                guard let self else { return }
                MainActor.assumeIsolated {
                    self.loading = view.isLoading
                    self.loadingChanged(self)
                    self.tabChanged(self, .loading)
                }
            },
            webView.observe(\.isHidden) { [weak self] view, _ in
                guard let self else { return }
                MainActor.assumeIsolated {
                    guard !view.isHidden, self.crashed else { return }
                    self.crashed = false
                    view.reload()
                }
            },
        ]
        observeCapture()
        sound = SoundWatch(webView) { [weak self] in self.map { $0.loadingChanged($0) } }
    }

    private func observeCapture() {
        observations += [\WKWebView.cameraCaptureState, \.microphoneCaptureState].map { state in
            webView.observe(state) { [weak self] _, _ in
                MainActor.assumeIsolated { self.map { $0.loadingChanged($0) } }
            }
        }
    }

    /// Heard, or a film without its sound that stands on the screen.
    var isPlaying: Bool {
        audible || sound?.isAudible == true
            || media.playing && media.hasVideo && (webView as? PageView)?.isShown == true
    }

    /// In the middle of something that ends with the page.
    var isBusy: Bool {
        holdingInput || capturing || webView.fullscreenState != .notInFullscreen
            || downloads.isRunning(from: webView)
    }

    func applyZoom(for url: URL) {
        guard let host = url.host(), host != zoomedHost else { return }
        zoomedHost = host
        let level = store.state.settings.sites.zoom(for: host)
        if abs(webView.pageZoom - level) > 0.001 {
            webView.pageZoom = level
        }
    }

    func setZoom(_ level: Double) {
        let clamped = min(max(level, 0.3), 3)
        webView.pageZoom = clamped
        if let host = webView.url?.host() {
            store.dispatch(.settings(.zoom(host: host, level: clamped)))
        }
        tabChanged(self, .zoomFactor)
    }
}
