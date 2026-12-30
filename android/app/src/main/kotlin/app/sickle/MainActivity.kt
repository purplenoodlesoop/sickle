package app.sickle

import android.app.role.RoleManager
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.util.Log
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.widget.FrameLayout
import androidx.activity.OnBackPressedCallback
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.lifecycleScope
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.codescanner.GmsBarcodeScannerOptions
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning
import io.flutter.embedding.android.FlutterFragment
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.android.TransparencyMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoView
import org.mozilla.geckoview.StorageController
import org.purplenoodlesoop.molt.MoltPlugin
import java.io.File
import kotlin.coroutines.resume
import kotlin.properties.Delegates

class MainActivity :
    FragmentActivity(),
    PageHost {
    private lateinit var pages: Pages
    private lateinit var blocker: Blocker
    private lateinit var page: GeckoView
    private lateinit var bar: FlutterFragment
    private var events: PageEvents? = null
    private lateinit var barSlot: PassThrough
    private lateinit var root: FrameLayout
    private var peekView: GeckoView? = null
    private var peekSession: GeckoSession? = null
    private lateinit var media: MediaNotice
    private lateinit var kept: Kept
    private lateinit var filling: Filling
    private var launch: Launch? = null

    private val back =
        object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() {
                if (full) {
                    pages.shown?.let(pages::session)?.exitFullScreen()
                    return
                }
                lifecycleScope.launch {
                    val handled = runCatching { events?.back() }.getOrNull() == true
                    if (!handled) pageBack()
                }
            }
        }

    private fun pageBack() {
        val shown = pages.shown
        if (shown != null && pages.shownState?.canGoBack == true) {
            pages.session(shown)?.goBack()
        } else {
            moveTaskToBack(true)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Everything here is made anew, and the tabs are in the profile. With its state, Android would first put back
        // the bar of the activity before, whose engine ended with its process.
        super.onCreate(null)
        WindowCompat.setDecorFitsSystemWindows(window, false)

        filling = Filling(this)
        page = filling.view(this)
        barSlot = PassThrough(this).apply { id = View.generateViewId() }
        root = FrameLayout(this)
        root.addView(page, FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT))
        root.addView(barSlot, FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT))
        setContentView(root)
        window.decorView.setBackgroundColor(getColor(R.color.launcher_background))
        fitAround(root, page, barSlot)

        val runtime = Engine.of(this)
        media = MediaNotice(this)
        kept = Kept(File(filesDir, "pages"))
        pages =
            Pages(runtime, page, lifecycleScope, { events }, {}, media, kept, filling, ::pickFiles, ::requestAndroid)
        blocker = Blocker(runtime)
        pages.onFullScreen = ::fullScreen
        pages.onOrientation = { landscape ->
            requestedOrientation =
                if (landscape == true) {
                    ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
                } else {
                    ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
                }
        }
        installBlocker(runtime)
        // Android made the activity again: its link was opened by the one before.
        launch = if (savedInstanceState == null) intent?.let(::linkOf) else null
        val running = startFlutter()
        bar =
            FlutterFragment
                .withCachedEngine(ENGINE)
                .renderMode(RenderMode.texture)
                .transparencyMode(TransparencyMode.transparent)
                .shouldAttachEngineToActivity(true)
                .build()
        supportFragmentManager.beginTransaction().add(barSlot.id, bar).commit()
        onBackPressedDispatcher.addCallback(this, back)
        // Android can drop this activity while the process and its engine live
        // on, and another app's link can start a fresh one. The interface then
        // has to send its pages to this activity's empty view and take the link.
        if (running) lifecycleScope.launch { runCatching { events?.attached() } }
    }

    /** Starts the interface's engine, or picks up the one already running: true when it was running. */
    private fun startFlutter(): Boolean {
        val cached = FlutterEngineCache.getInstance().get(ENGINE)
        val engine = cached ?: FlutterEngine(this)
        val messenger = engine.dartExecutor.binaryMessenger
        PageHost.setUp(messenger, this)
        events = PageEvents(messenger)
        if (cached == null) {
            engine.plugins.add(MoltPlugin())
            engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
            FlutterEngineCache.getInstance().put(ENGINE, engine)
        }
        return cached != null
    }

    private fun barHeight(inset: Int = 0) = (BAR_DP * resources.displayMetrics.density).toInt() + inset

    private fun fitAround(
        root: View,
        page: View,
        barSlot: PassThrough,
    ) {
        ViewCompat.setOnApplyWindowInsetsListener(root) { _, insets ->
            val system = insets.getInsets(WindowInsetsCompat.Type.systemBars())
            val keyboard = insets.getInsets(WindowInsetsCompat.Type.ime())
            page.layoutParams =
                (page.layoutParams as FrameLayout.LayoutParams).apply {
                    if (full) {
                        topMargin = 0
                        bottomMargin = 0
                        return@apply
                    }
                    topMargin = system.top
                    bottomMargin =
                        barHeight(maxOf(system.bottom, keyboard.bottom)) -
                        (CORNER_DP * resources.displayMetrics.density).toInt()
                }
            barSlot.barHeight = barHeight(maxOf(system.bottom, keyboard.bottom))
            insets
        }
    }

    /** A screen that Sickle opened itself, and that an update would take the answer from. */
    private fun <T> answerOf() =
        Delegates.observable<T?>(null) { _, before, now ->
            if ((before == null) != (now == null)) tellElsewhere()
        }

    private fun tellElsewhere() {
        val waits = listOf(filesPicked, androidAnswered, settingsLeft, codeScanned).any { it != null }
        lifecycleScope.launch { runCatching { events?.elsewhere(waits) } }
    }

    private var filesPicked: ((List<Uri>) -> Unit)? by answerOf()

    private val pickOne =
        registerForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
            filesPicked?.invoke(listOfNotNull(uri))
            filesPicked = null
        }

    private val pickMany =
        registerForActivityResult(ActivityResultContracts.OpenMultipleDocuments()) { uris ->
            filesPicked?.invoke(uris)
            filesPicked = null
        }

    private var androidAnswered: ((Boolean) -> Unit)? by answerOf()

    private val askAndroid =
        registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { answers ->
            androidAnswered?.invoke(answers.values.any { it })
            androidAnswered = null
        }

    private var settingsLeft: (() -> Unit)? by answerOf()

    private val installSettings =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) {
            settingsLeft?.invoke()
            settingsLeft = null
        }

    private fun pickFiles(
        types: Array<String>,
        multiple: Boolean,
        done: (List<Uri>) -> Unit,
    ) {
        filesPicked?.invoke(emptyList())
        filesPicked = done
        if (multiple) pickMany.launch(types) else pickOne.launch(types)
    }

    private fun requestAndroid(
        permissions: Array<String>,
        done: (Boolean) -> Unit,
    ) {
        val missing = permissions.filter { checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }
        if (missing.isEmpty()) {
            done(true)
            return
        }
        androidAnswered?.invoke(false)
        androidAnswered = done
        askAndroid.launch(missing.toTypedArray())
    }

    override suspend fun find(
        tab: String,
        query: String,
        backwards: Boolean,
        matchCase: Boolean,
    ): Found =
        suspendCancellableCoroutine { going ->
            pages.find(tab, query, backwards, matchCase) { if (going.isActive) going.resume(it) }
        }

    override fun findClear(tab: String) = pages.findClear(tab)

    override fun desktop(
        tab: String,
        on: Boolean,
    ) = pages.desktop(tab, on)

    private var full = false

    private fun fullScreen(on: Boolean) {
        full = on
        val bars = WindowCompat.getInsetsController(window, window.decorView)
        if (on) {
            bars.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            bars.hide(WindowInsetsCompat.Type.systemBars())
        } else {
            bars.show(WindowInsetsCompat.Type.systemBars())
            requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
        }
        barSlot.visibility = if (on) View.INVISIBLE else View.VISIBLE
        root.requestApplyInsets()
    }

    override fun blocking(on: Boolean) = blocker.enable(on)

    override fun clearData(host: String?) {
        kept.clear()
        val storage = Engine.of(this).storageController
        if (host == null) {
            storage.clearData(StorageController.ClearFlags.ALL)
        } else {
            storage.clearDataFromHost(host, StorageController.ClearFlags.ALL)
            storage.clearDataFromBaseDomain(host, StorageController.ClearFlags.ALL)
        }
    }

    override fun blockerSettings(): String? = blocker.settingsUrl

    override fun deviceName(): String = android.os.Build.MODEL

    override fun updatable(): Boolean = Signer(this).isOfReleases

    override suspend fun allowInstalls(): Boolean {
        if (!packageManager.canRequestPackageInstalls()) {
            settingsLeft?.invoke()
            suspendCancellableCoroutine { going ->
                settingsLeft = { if (going.isActive) going.resume(Unit) }
                installSettings.launch(
                    Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName")),
                )
            }
        }
        return packageManager.canRequestPackageInstalls()
    }

    private var codeScanned: ((String?) -> Unit)? by answerOf()

    override suspend fun scanCode(): String? =
        suspendCancellableCoroutine { going ->
            codeScanned = { code ->
                codeScanned = null
                if (going.isActive) going.resume(code)
            }
            GmsBarcodeScanning
                .getClient(
                    this,
                    GmsBarcodeScannerOptions
                        .Builder()
                        .setBarcodeFormats(Barcode.FORMAT_QR_CODE)
                        .build(),
                ).startScan()
                .addOnSuccessListener { code -> codeScanned?.invoke(code.rawValue) }
                .addOnCanceledListener { codeScanned?.invoke(null) }
                .addOnFailureListener { codeScanned?.invoke(null) }
        }

    override fun cover(full: Boolean) {
        barSlot.covered = full
    }

    override fun peek(
        url: String?,
        top: Double,
    ) {
        if (url == null || peekSession == null) filling.leave()
        if (url == null) {
            peekSession?.close()
            peekSession = null
            peekView?.let(root::removeView)
            peekView = null
            return
        }
        val view = peekView ?: filling.view(this).also { peekView = it }
        val margin = (top * resources.displayMetrics.density).toInt()
        if (view.parent == null) {
            root.addView(view, FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT).apply { topMargin = margin })
        } else {
            view.layoutParams = (view.layoutParams as FrameLayout.LayoutParams).apply { topMargin = margin }
        }
        if (url == Blocker.POPUP) {
            val address = pages.shown?.let(pages::extensionTab)?.let(blocker::popupUrl)
            if (peekSession == null && address != null) {
                val popup = GeckoSession()
                popup.open(Engine.of(this))
                view.setSession(popup)
                popup.loadUri(address)
                peekSession = popup
            }
            return
        }
        if (peekSession == null) {
            val session = GeckoSession()
            var title = ""
            session.contentDelegate =
                object : GeckoSession.ContentDelegate {
                    override fun onTitleChange(
                        session: GeckoSession,
                        changed: String?,
                    ) {
                        title = changed.orEmpty()
                    }
                }
            session.navigationDelegate =
                object : GeckoSession.NavigationDelegate {
                    override fun onLocationChange(
                        session: GeckoSession,
                        location: String?,
                        perms: MutableList<GeckoSession.PermissionDelegate.ContentPermission>,
                        hasUserGesture: Boolean,
                    ) {
                        val at = location ?: return
                        lifecycleScope.launch { runCatching { events?.peeked(at, title) } }
                    }
                }
            session.open(Engine.of(this))
            view.setSession(session)
            session.loadUri(url)
            peekSession = session
        }
    }

    private fun installBlocker(runtime: GeckoRuntime) {
        val extensions = runtime.webExtensionController
        extensions.installBuiltIn(BLOCKER).accept({ installed ->
            Log.i("Sickle", "blocker installed: ${installed?.id}")
            installed?.let {
                extensions.setAllowedInPrivateBrowsing(it, true)
                blocker.installed(it)
            }
        }, { failure -> Log.w("Sickle", "blocker failed to install", failure) })
        extensions.installBuiltIn(HELPER).accept({ installed ->
            installed?.let(pages::helped)
        }, { failure -> Log.w("Sickle", "helper failed to install", failure) })
    }

    private fun linkOf(intent: Intent): Launch? {
        if (intent.action != Intent.ACTION_VIEW) return null
        // Opened from the recent apps, Sickle is given the link again that it was once opened with.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
        val url = intent.dataString ?: return null
        if (!url.startsWith("http")) return null
        return Launch(url, referrer?.host)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val link = linkOf(intent) ?: return
        lifecycleScope.launch { runCatching { events?.external(link.url, link.sourceApp) } }
    }

    override fun takeLaunch(): Launch? {
        pages.announceSnapshots()
        return launch.also { launch = null }
    }

    override fun media(
        tab: String,
        action: String,
    ) = pages.media(tab, action)

    override fun share(
        url: String,
        title: String,
    ) {
        val send =
            Intent(Intent.ACTION_SEND)
                .setType("text/plain")
                .putExtra(Intent.EXTRA_TEXT, url)
                .putExtra(Intent.EXTRA_TITLE, title)
        startActivity(Intent.createChooser(send, null))
    }

    override fun download(url: String) = pages.save(url)

    override fun slide(dx: Double) {
        page.translationX = (dx * resources.displayMetrics.density).toFloat()
    }

    override fun claimDefault() {
        val roles = getSystemService(RoleManager::class.java)
        if (roles.isRoleAvailable(RoleManager.ROLE_BROWSER) && !roles.isRoleHeld(RoleManager.ROLE_BROWSER)) {
            startActivityForResult(roles.createRequestRoleIntent(RoleManager.ROLE_BROWSER), ROLE)
        } else {
            startActivity(Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS))
        }
    }

    override fun onStart() {
        super.onStart()
        Engine.revive()
    }

    override fun onStop() {
        pages.tell()
        super.onStop()
    }

    override fun finish() {
        filling.leave()
        super.finish()
    }

    override fun onDestroy() {
        media.release()
        super.onDestroy()
    }

    override fun profileDirectory(): String = File(filesDir, "profile").apply { mkdirs() }.absolutePath

    override fun show(
        pages: List<PageSpec>,
        shown: String?,
    ) = this.pages.show(pages, shown)

    override fun keepOnly(tabs: List<String>) = kept.keepOnly(tabs.toSet())

    override fun navigate(
        tab: String,
        url: String,
    ) = pages.navigate(tab, url)

    override fun recreate(tab: String) = pages.recreate(tab)

    override fun goBack(tab: String) {
        pages.session(tab)?.goBack()
    }

    override fun goForward(tab: String) {
        pages.session(tab)?.goForward()
    }

    override fun reload(tab: String) {
        pages.session(tab)?.reload()
    }

    override fun onPostResume() {
        super.onPostResume()
        bar.onPostResume()
    }

    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        bar.onTrimMemory(level)
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        bar.onUserLeaveHint()
    }

    private companion object {
        const val ENGINE = "sickle"
        const val BAR_DP = 66
        const val CORNER_DP = 24
        const val ROLE = 3
        const val BLOCKER = "resource://android/assets/ublock-origin/"
        const val HELPER = "resource://android/assets/sickle-helper/"
    }
}
