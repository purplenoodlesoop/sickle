package app.sickle

import android.net.Uri
import org.mozilla.geckoview.WebRequestError

object ErrorPage {
    private const val PAGE = "resource://android/assets/sickle-error/page.html"

    fun of(
        uri: String,
        error: WebRequestError,
    ): String {
        val (title, reason) = words(uri, error.code)
        return Uri
            .parse(PAGE)
            .buildUpon()
            .appendQueryParameter("title", title)
            .appendQueryParameter("reason", reason)
            .appendQueryParameter("url", uri)
            .appendQueryParameter("certificate", (error.code == WebRequestError.ERROR_SECURITY_BAD_CERT).toString())
            .build()
            .toString()
    }

    private fun words(
        uri: String,
        code: Int,
    ): Pair<String, String> {
        val host = Uri.parse(uri).host ?: uri
        return when (code) {
            WebRequestError.ERROR_UNKNOWN_HOST -> {
                "Can't find this site" to "$host doesn't seem to exist. Check the address for typos."
            }

            WebRequestError.ERROR_OFFLINE -> {
                "You're offline" to "Connect to the internet, then try again."
            }

            WebRequestError.ERROR_CONNECTION_REFUSED -> {
                "Can't connect" to "$host refused the connection."
            }

            WebRequestError.ERROR_NET_TIMEOUT -> {
                "This site is taking too long" to "$host didn't answer in time."
            }

            WebRequestError.ERROR_NET_RESET, WebRequestError.ERROR_NET_INTERRUPT -> {
                "The connection was interrupted" to "The connection to $host was lost while the page loaded."
            }

            WebRequestError.ERROR_SECURITY_BAD_CERT -> {
                "This connection isn't private" to
                    "$host's certificate can't be trusted. Someone may be trying to impersonate the site."
            }

            WebRequestError.ERROR_SECURITY_SSL, WebRequestError.ERROR_BAD_HSTS_CERT -> {
                "Secure connection failed" to "Sickle couldn't make a secure connection to $host."
            }

            WebRequestError.ERROR_REDIRECT_LOOP -> {
                "This page isn't redirecting properly" to "$host sends the page round in a loop."
            }

            WebRequestError.ERROR_MALFORMED_URI, WebRequestError.ERROR_UNKNOWN_PROTOCOL -> {
                "That address isn't valid" to "Check the address and try again."
            }

            WebRequestError.ERROR_CONTENT_CRASHED -> {
                "This page crashed" to "Something went wrong while showing $host."
            }

            else -> {
                "Can't open this page" to "Something went wrong loading $host."
            }
        }
    }
}
