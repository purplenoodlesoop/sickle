package app.sickle

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSession.PermissionDelegate
import org.mozilla.geckoview.GeckoSession.PermissionDelegate.ContentPermission
import org.mozilla.geckoview.GeckoSession.PermissionDelegate.MediaSource

class Permissions(
    private val scope: CoroutineScope,
    private val events: () -> PageEvents?,
    private val shown: () -> String?,
    private val hostOf: (String) -> String,
    private val requestAndroid: (Array<String>, (Boolean) -> Unit) -> Unit,
) {
    fun delegate(id: String): PermissionDelegate = Delegate(id)

    private fun allowed(
        id: String,
        kind: String,
        then: (Boolean) -> Unit,
    ) {
        val target = events()
        if (target == null || shown() != id) {
            then(false)
            return
        }
        scope.launch {
            then(runCatching { target.allow(id, hostOf(id), kind) }.getOrDefault(false))
        }
    }

    private inner class Delegate(
        private val id: String,
    ) : PermissionDelegate {
        override fun onAndroidPermissionsRequest(
            session: GeckoSession,
            permissions: Array<out String>?,
            callback: PermissionDelegate.Callback,
        ) {
            val wanted = permissions?.map { it }?.toTypedArray()
            if (wanted.isNullOrEmpty()) {
                callback.grant()
                return
            }
            requestAndroid(wanted) { granted -> if (granted) callback.grant() else callback.reject() }
        }

        override fun onContentPermissionRequest(
            session: GeckoSession,
            perm: ContentPermission,
        ): GeckoResult<Int>? =
            when (perm.permission) {
                PermissionDelegate.PERMISSION_GEOLOCATION -> {
                    val result = GeckoResult<Int>()
                    allowed(id, "location") { allow ->
                        result.complete(if (allow) ContentPermission.VALUE_ALLOW else ContentPermission.VALUE_DENY)
                    }
                    result
                }

                PermissionDelegate.PERMISSION_DESKTOP_NOTIFICATION -> {
                    GeckoResult.fromValue(ContentPermission.VALUE_DENY)
                }

                PermissionDelegate.PERMISSION_PERSISTENT_STORAGE -> {
                    GeckoResult.fromValue(ContentPermission.VALUE_ALLOW)
                }

                else -> {
                    null
                }
            }

        override fun onMediaPermissionRequest(
            session: GeckoSession,
            uri: String,
            video: Array<out MediaSource>?,
            audio: Array<out MediaSource>?,
            callback: PermissionDelegate.MediaCallback,
        ) {
            val camera = video?.firstOrNull { it.source == MediaSource.SOURCE_CAMERA }
            val microphone = audio?.firstOrNull { it.source == MediaSource.SOURCE_MICROPHONE }
            val kind =
                when {
                    camera != null && microphone != null -> "cameraAndMicrophone"
                    camera != null -> "camera"
                    microphone != null -> "microphone"
                    else -> null
                }
            if (kind == null) {
                callback.reject()
                return
            }
            allowed(id, kind) { allow -> if (allow) callback.grant(camera, microphone) else callback.reject() }
        }
    }
}
