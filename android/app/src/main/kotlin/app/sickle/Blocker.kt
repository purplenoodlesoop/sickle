package app.sickle

import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.WebExtension
import org.mozilla.geckoview.WebExtensionController

class Blocker(
    private val runtime: GeckoRuntime,
) {
    private var extension: WebExtension? = null
    private var wanted = true

    val settingsUrl: String? get() = extension?.metaData?.optionsPageUrl

    fun popupUrl(tab: Int): String? =
        extension?.metaData?.baseUrl?.let { "${it}popup-fenix.html?tabId=$tab&portrait=1" }

    fun installed(installed: WebExtension) {
        extension = installed
        enable(wanted)
    }

    fun enable(on: Boolean) {
        wanted = on
        val current = extension ?: return
        if (current.metaData.enabled == on) return
        val controller = runtime.webExtensionController
        val change =
            if (on) {
                controller.enable(current, WebExtensionController.EnableSource.USER)
            } else {
                controller.disable(current, WebExtensionController.EnableSource.USER)
            }
        change.accept({ changed -> changed?.let { extension = it } }, {})
    }

    companion object {
        const val POPUP = "sickle:blocker"
    }
}
