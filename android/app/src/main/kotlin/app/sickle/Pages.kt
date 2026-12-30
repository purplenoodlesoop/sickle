package app.sickle

import android.app.DownloadManager
import android.content.Intent
import android.os.Environment
import android.webkit.URLUtil
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch
import org.json.JSONObject
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSessionSettings
import org.mozilla.geckoview.GeckoView
import org.mozilla.geckoview.MediaSession
import org.mozilla.geckoview.WebExtension
import org.mozilla.geckoview.WebResponse
import java.util.UUID

class Pages(
    private val runtime: GeckoRuntime,
    private val view: GeckoView,
    private val scope: CoroutineScope,
    private val events: () -> PageEvents?,
    private val shownChanged: (PageState?) -> Unit,
    private val media: MediaNotice,
    private val kept: Kept,
    private val filling: Filling,
    pickFiles: (Array<String>, Boolean, (List<android.net.Uri>) -> Unit) -> Unit,
    requestAndroid: (Array<String>, (Boolean) -> Unit) -> Unit,
) {
    private val prompts = Prompts(view.context, scope, events, { shown }, ::hostOf, pickFiles)
    private val permissions = Permissions(scope, events, { shown }, ::hostOf, requestAndroid)

    private fun hostOf(id: String) =
        locations[id]
            ?.let {
                android.net.Uri
                    .parse(it)
                    .host
            }.orEmpty()

    fun find(
        id: String,
        query: String,
        backwards: Boolean,
        matchCase: Boolean,
        done: (Found) -> Unit,
    ) {
        val finder = sessions[id]?.finder
        if (finder == null || query.isEmpty()) {
            finder?.clear()
            done(Found(0, 0))
            return
        }
        finder.displayFlags = GeckoSession.FINDER_DISPLAY_HIGHLIGHT_ALL or GeckoSession.FINDER_DISPLAY_DRAW_LINK_OUTLINE
        val flags =
            (if (backwards) GeckoSession.FINDER_FIND_BACKWARDS else 0) or
                (if (matchCase) GeckoSession.FINDER_FIND_MATCH_CASE else 0)
        finder.find(query, flags).accept({ found ->
            done(Found(found?.current?.toLong() ?: 0, found?.total?.toLong() ?: 0))
        }, { done(Found(0, 0)) })
    }

    fun findClear(id: String) {
        sessions[id]?.finder?.clear()
    }

    fun desktop(
        id: String,
        on: Boolean,
    ) {
        val session = sessions[id] ?: return
        session.settings.userAgentMode =
            if (on) GeckoSessionSettings.USER_AGENT_MODE_DESKTOP else GeckoSessionSettings.USER_AGENT_MODE_MOBILE
        session.settings.viewportMode =
            if (on) GeckoSessionSettings.VIEWPORT_MODE_DESKTOP else GeckoSessionSettings.VIEWPORT_MODE_MOBILE
        update(id) { it.copy(desktop = on) }
        session.reload()
    }

    private val sessions = mutableMapOf<String, GeckoSession>()
    private val states = mutableMapOf<String, PageState>()
    private val locations = mutableMapOf<String, String>()
    private val titles = mutableMapOf<String, String>()
    private val privates = mutableMapOf<String, Boolean>()
    private val medias = mutableMapOf<String, MediaSession>()
    private var helper: WebExtension? = null
    var onFullScreen: (Boolean) -> Unit = {}
    private val extensionTabs = mutableMapOf<String, Int>()

    fun extensionTab(id: String): Int? = extensionTabs[id]

    var onOrientation: (Boolean?) -> Unit = {}

    fun helped(extension: WebExtension) {
        helper = extension
        sessions.forEach { (id, session) -> listen(id, session, extension) }
    }

    private fun listen(
        id: String,
        session: GeckoSession,
        extension: WebExtension,
    ) {
        session.webExtensionController.setMessageDelegate(
            extension,
            object : WebExtension.MessageDelegate {
                override fun onMessage(
                    nativeApp: String,
                    message: Any,
                    sender: WebExtension.MessageSender,
                ): GeckoResult<Any>? {
                    val json = message as? JSONObject ?: return null
                    if (json.has("typed")) {
                        update(id) { it.copy(typed = json.optBoolean("typed")) }
                        return null
                    }
                    val found = json.optJSONArray("icons")
                    val icons = List(found?.length() ?: 0) { found?.optString(it).orEmpty() }.filter { it.isNotEmpty() }
                    val page = json.optString("page")
                    if (json.has("tab") && !json.isNull("tab")) extensionTabs[id] = json.optInt("tab")
                    report { iconsFound(id, icons, page) }
                    return null
                }
            },
            "sickle",
        )
    }

    private val muted = mutableSetOf<String>()

    fun media(
        id: String,
        action: String,
    ) {
        val media = medias[id] ?: return
        val playing = states[id]?.audible == true
        when (action) {
            "toggle" -> {
                if (playing) media.pause() else media.play()
            }

            "skip" -> {
                media.nextTrack()
            }

            "mute" -> {
                val mute = id !in muted
                if (mute) muted.add(id) else muted.remove(id)
                media.muteAudio(mute)
            }
        }
    }

    var shown: String? = null
        private set

    val shownState: PageState? get() = shown?.let { states[it] }

    fun show(
        pages: List<PageSpec>,
        shown: String?,
    ) {
        val wanted = pages.associateBy { it.id }
        (sessions.keys - wanted.keys - setOfNotNull(shown)).forEach(::close)
        wanted.values.forEach { spec ->
            if (spec.id !in sessions) {
                locations[spec.id] = spec.url
                privates[spec.id] = spec.private
                val before = if (spec.private) null else kept.of(spec.id, spec.url)
                val session = open(spec.id)
                if (before == null) session.loadUri(spec.url) else session.restoreState(before)
            }
        }
        if (shown != this.shown || view.session !== shown?.let { sessions[it] }) display(shown)
    }

    fun session(id: String): GeckoSession? = sessions[id]

    fun navigate(
        id: String,
        url: String,
    ) {
        sessions[id]?.loadUri(url)
    }

    /** What the engine knows of the pages by now, which it otherwise tells every few seconds. */
    fun tell() = sessions.forEach { (id, session) -> if (privates[id] != true) session.flushSessionState() }

    fun recreate(id: String) {
        val url = locations[id] ?: return
        val private = privates[id] == true
        val wasShown = id == shown
        close(id)
        locations[id] = url
        privates[id] = private
        open(id).loadUri(url)
        if (wasShown) display(id)
    }

    fun announceSnapshots() {
        val folder = java.io.File(view.context.cacheDir, "snapshots")
        folder.listFiles()?.forEach { file ->
            val id = file.nameWithoutExtension.substringBeforeLast("-")
            report { snapshot(id, file.absolutePath) }
        }
    }

    fun capture() {
        val id = shown ?: return
        if (view.session == null || view.width == 0) return
        view.capturePixels().accept({ bitmap ->
            bitmap ?: return@accept
            scope.launch(kotlinx.coroutines.Dispatchers.IO) {
                val folder = java.io.File(view.context.cacheDir, "snapshots").apply { mkdirs() }
                folder.listFiles { file -> file.name.startsWith("$id-") }?.forEach { it.delete() }
                val file = java.io.File(folder, "$id-${System.currentTimeMillis()}.jpg")
                file.outputStream().use { bitmap.compress(android.graphics.Bitmap.CompressFormat.JPEG, 90, it) }
                kotlinx.coroutines.withContext(kotlinx.coroutines.Dispatchers.Main) {
                    report { snapshot(id, file.absolutePath) }
                }
            }
        }, {})
    }

    private fun display(id: String?) {
        if (id != shown) capture()
        val session = id?.let { sessions[it] }
        sessions.values.forEach { it.setActive(it === session) }
        view.visibility = if (session == null) android.view.View.INVISIBLE else android.view.View.VISIBLE
        if (view.session !== session) {
            filling.show(view, session, private = privates[id] == true)
            if (id != null) awaitPaint(id, 12)
        }
        shown = id
        shownChanged(shownState)
    }

    private fun awaitPaint(
        id: String,
        tries: Int,
    ) {
        view.capturePixels().accept({ report { painted(id) } }, {
            if (tries > 0 && shown == id) {
                view.postDelayed({ awaitPaint(id, tries - 1) }, 40)
            } else {
                report { painted(id) }
            }
        })
    }

    private fun download(response: WebResponse) {
        runCatching { response.body?.close() }
        val header = { name: String ->
            response.headers.entries
                .firstOrNull { it.key.equals(name, true) }
                ?.value
        }
        save(response.uri, header("Content-Type"), header("Content-Disposition"))
    }

    fun save(
        uri: String,
        mime: String? = null,
        disposition: String? = null,
    ) {
        val name = URLUtil.guessFileName(uri, disposition, mime)
        val request =
            DownloadManager
                .Request(android.net.Uri.parse(uri))
                .setMimeType(mime)
                .setTitle(name)
                .setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
                .setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, name)
        runCatching { view.context.getSystemService(DownloadManager::class.java).enqueue(request) }
    }

    private fun openElsewhere(uri: String) {
        runCatching {
            val intent = Intent.parseUri(uri, Intent.URI_INTENT_SCHEME).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            view.context.startActivity(intent)
        }
    }

    private fun close(id: String) {
        extensionTabs.remove(id)
        sessions.remove(id)?.close()
        states.remove(id)
        locations.remove(id)
        titles.remove(id)
        privates.remove(id)
        medias.remove(id)
        muted.remove(id)
    }

    private fun open(
        id: String,
        opened: Boolean = true,
    ): GeckoSession {
        val private = privates[id] == true
        val session = GeckoSession(GeckoSessionSettings.Builder().usePrivateMode(private).build())
        follow(id, session)
        session.promptDelegate = prompts.delegate(id)
        session.permissionDelegate = permissions.delegate(id)
        helper?.let { listen(id, session, it) }
        if (opened) session.open(runtime)
        sessions[id] = session
        states[id] =
            PageState(
                id,
                loading = false,
                canGoBack = false,
                canGoForward = false,
                audible = false,
                desktop = false,
                secure = true,
                typed = false,
                capturing = false,
            )
        return session
    }

    private fun report(block: suspend PageEvents.() -> Unit) {
        val target = events() ?: return
        scope.launch { runCatching { target.block() } }
    }

    private fun update(
        id: String,
        change: (PageState) -> PageState,
    ) {
        val current = states[id] ?: return
        val next = change(current)
        if (next == current) return
        states[id] = next
        report { changed(next) }
        if (id == shown) shownChanged(next)
    }

    private fun follow(
        id: String,
        session: GeckoSession,
    ) {
        session.navigationDelegate =
            object : GeckoSession.NavigationDelegate {
                override fun onLoadError(
                    session: GeckoSession,
                    uri: String?,
                    error: org.mozilla.geckoview.WebRequestError,
                ): GeckoResult<String> = GeckoResult.fromValue(ErrorPage.of(uri.orEmpty(), error))

                override fun onLocationChange(
                    session: GeckoSession,
                    url: String?,
                    perms: MutableList<GeckoSession.PermissionDelegate.ContentPermission>,
                    hasUserGesture: Boolean,
                ) {
                    if (url == null || url == "about:blank") return
                    locations[id] = url
                    report { navigated(id, url, titles[id].orEmpty()) }
                }

                override fun onCanGoBack(
                    session: GeckoSession,
                    canGoBack: Boolean,
                ) = update(id) { it.copy(canGoBack = canGoBack) }

                override fun onCanGoForward(
                    session: GeckoSession,
                    canGoForward: Boolean,
                ) = update(id) { it.copy(canGoForward = canGoForward) }

                override fun onLoadRequest(
                    session: GeckoSession,
                    request: GeckoSession.NavigationDelegate.LoadRequest,
                ): GeckoResult<AllowOrDeny>? {
                    val scheme =
                        android.net.Uri
                            .parse(request.uri)
                            .scheme
                            ?.lowercase()
                    if (scheme != null && scheme !in WEB_SCHEMES) {
                        openElsewhere(request.uri)
                        return GeckoResult.fromValue(AllowOrDeny.DENY)
                    }
                    val clicked =
                        request.target == GeckoSession.NavigationDelegate.TARGET_WINDOW_CURRENT &&
                            request.hasUserGesture &&
                            !request.isRedirect
                    val target = events()
                    if (!clicked || target == null) return null
                    val answer = GeckoResult<AllowOrDeny>()
                    scope.launch {
                        val peeks = runCatching { target.linked(id, request.uri, locations[id].orEmpty()) }.getOrNull()
                        answer.complete(if (peeks == true) AllowOrDeny.DENY else AllowOrDeny.ALLOW)
                    }
                    return answer
                }

                override fun onNewSession(
                    session: GeckoSession,
                    uri: String,
                ): GeckoResult<GeckoSession> {
                    val created = UUID.randomUUID().toString()
                    privates[created] = privates[id] == true
                    val opened = open(created, opened = false)
                    locations[created] = uri
                    report { opened(created, uri, id) }
                    return GeckoResult.fromValue(opened)
                }
            }
        session.contentDelegate =
            object : GeckoSession.ContentDelegate {
                override fun onFirstComposite(session: GeckoSession) {
                    report { painted(id) }
                }

                override fun onTitleChange(
                    session: GeckoSession,
                    title: String?,
                ) {
                    titles[id] = title.orEmpty()
                    report { titled(id, title.orEmpty()) }
                }

                override fun onContextMenu(
                    session: GeckoSession,
                    screenX: Int,
                    screenY: Int,
                    element: GeckoSession.ContentDelegate.ContextElement,
                ) {
                    val link = element.linkUri
                    val image =
                        element.srcUri.takeIf {
                            element.type == GeckoSession.ContentDelegate.ContextElement.TYPE_IMAGE
                        }
                    if (link == null && image == null) return
                    report { pressed(id, link, image, element.title ?: element.altText) }
                }

                override fun onCloseRequest(session: GeckoSession) {
                    report { closed(id) }
                }

                override fun onExternalResponse(
                    session: GeckoSession,
                    response: WebResponse,
                ) = download(response)

                override fun onFullScreen(
                    session: GeckoSession,
                    fullScreen: Boolean,
                ) {
                    if (id == shown) onFullScreen(fullScreen)
                }

                override fun onCrash(session: GeckoSession) = recreate(id)

                override fun onKill(session: GeckoSession) = recreate(id)
            }
        session.progressDelegate =
            object : GeckoSession.ProgressDelegate {
                override fun onSessionStateChange(
                    session: GeckoSession,
                    state: GeckoSession.SessionState,
                ) {
                    if (privates[id] != true) kept.keep(id, state)
                }

                override fun onSecurityChange(
                    session: GeckoSession,
                    securityInfo: GeckoSession.ProgressDelegate.SecurityInformation,
                ) = update(id) { it.copy(secure = securityInfo.isSecure) }

                override fun onPageStart(
                    session: GeckoSession,
                    url: String,
                ) = update(id) { it.copy(loading = true) }

                override fun onPageStop(
                    session: GeckoSession,
                    success: Boolean,
                ) {
                    update(id) { it.copy(loading = false) }
                    if (id == shown) view.postDelayed({ if (id == shown) capture() }, CAPTURE_DELAY)
                    val url = locations[id]
                    if (success && url != null && url.startsWith("http")) {
                        report { visited(url, titles[id].orEmpty()) }
                    }
                }
            }
        session.mediaDelegate =
            object : GeckoSession.MediaDelegate {
                override fun onRecordingStatusChanged(
                    session: GeckoSession,
                    devices: Array<out GeckoSession.MediaDelegate.RecordingDevice>,
                ) = update(id) { it.copy(capturing = devices.isNotEmpty()) }
            }
        session.mediaSessionDelegate =
            object : MediaSession.Delegate {
                override fun onFullscreen(
                    session: GeckoSession,
                    mediaSession: MediaSession,
                    enabled: Boolean,
                    meta: MediaSession.ElementMetadata?,
                ) {
                    if (id != shown) return
                    onOrientation(if (enabled && meta != null) meta.width > meta.height else null)
                }

                override fun onPlay(
                    session: GeckoSession,
                    mediaSession: MediaSession,
                ) {
                    medias[id] = mediaSession
                    media.played(mediaSession, true, titles[id].orEmpty())
                    update(id) { it.copy(audible = true) }
                }

                override fun onPause(
                    session: GeckoSession,
                    mediaSession: MediaSession,
                ) {
                    media.played(mediaSession, false, titles[id].orEmpty())
                    update(id) { it.copy(audible = false) }
                }

                override fun onStop(
                    session: GeckoSession,
                    mediaSession: MediaSession,
                ) {
                    media.stopped(mediaSession)
                    update(id) { it.copy(audible = false) }
                }

                override fun onDeactivated(
                    session: GeckoSession,
                    mediaSession: MediaSession,
                ) {
                    media.stopped(mediaSession)
                    update(id) { it.copy(audible = false) }
                }

                override fun onMetadata(
                    session: GeckoSession,
                    mediaSession: MediaSession,
                    meta: MediaSession.Metadata,
                ) {
                    media.titled(mediaSession, meta.title)
                    update(id) { it.copy(mediaTitle = meta.title) }
                }
            }
    }

    private companion object {
        const val CAPTURE_DELAY = 600L
        val WEB_SCHEMES =
            setOf("http", "https", "about", "data", "blob", "file", "javascript", "resource", "moz-extension")
    }
}
