package app.sickle

import android.content.Context
import android.util.Log
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoRuntimeSettings
import org.mozilla.geckoview.WebExtensionController

/**
 * The one engine of this process, which outlives an activity. Extensions have a process of their own: the
 * blocker reads its lists for seconds and longer, and in the browser's own process nothing would load meanwhile.
 */
object Engine {
    private var runtime: GeckoRuntime? = null
    private var stopped = false

    fun of(context: Context): GeckoRuntime = runtime ?: start(context.applicationContext).also { runtime = it }

    /** The process of the extensions, when it fell again and again and the engine left it so. */
    fun revive() {
        if (!stopped) return
        stopped = false
        Log.w("Sickle", "the extensions start again")
        runtime?.webExtensionController?.enableExtensionProcessSpawning()
    }

    private fun start(context: Context) =
        GeckoRuntime
            .create(context, GeckoRuntimeSettings.Builder().extensionsProcessEnabled(true).build())
            .also { it.webExtensionController.setExtensionProcessDelegate(Fallen) }

    private object Fallen : WebExtensionController.ExtensionProcessDelegate {
        override fun onDisabledProcessSpawning() {
            Log.w("Sickle", "the extensions fell too often: pages load without them until Sickle is opened again")
            stopped = true
        }
    }
}
