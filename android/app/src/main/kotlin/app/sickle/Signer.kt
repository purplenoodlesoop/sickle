package app.sickle

import android.content.Context
import android.content.pm.PackageManager
import java.security.MessageDigest

/** Who signed this copy. Android takes an update only from the same, so another copy has none to look for. */
class Signer(
    private val context: Context,
) {
    val isOfReleases: Boolean
        get() {
            val manager = context.packageManager
            val expected =
                manager
                    .getApplicationInfo(context.packageName, PackageManager.GET_META_DATA)
                    .metaData
                    ?.getString("app.sickle.signer")
            val signing =
                manager
                    .getPackageInfo(context.packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                    .signingInfo
            return signing?.apkContentsSigners.orEmpty().any { digest(it.toByteArray()) == expected }
        }

    private fun digest(certificate: ByteArray): String =
        MessageDigest
            .getInstance("SHA-256")
            .digest(certificate)
            .joinToString("") { "%02x".format(it) }
}
