package app.sickle

import android.net.Uri
import org.mozilla.geckoview.GeckoSession.SessionState
import java.io.File
import java.util.concurrent.Executors

/**
 * What the engine says of the open pages of each tab: where they were, their way back and what was
 * typed in them. It is there again after Sickle ended, for an update or for want of memory. Nothing
 * of a private tab comes here.
 */
class Kept(
    private val folder: File,
) {
    fun keep(
        id: String,
        state: SessionState,
    ) {
        val text = state.toString()
        worker.execute {
            runCatching {
                folder.mkdirs()
                val fresh = File(folder, "${Uri.encode(id)}.new")
                fresh.writeText(text)
                fresh.renameTo(file(id))
            }
        }
    }

    /** Null where the tab went elsewhere since: then its address is the newer one. */
    fun of(
        id: String,
        url: String,
    ): SessionState? =
        runCatching {
            SessionState.fromString(file(id).readText())?.takeIf { it[it.currentIndex].uri == url }
        }.getOrNull()

    /** The oldest go first where there are too many. */
    fun keepOnly(ids: Set<String>) =
        worker.execute {
            val names = ids.map(Uri::encode).toSet()
            var room = ROOM
            folder.listFiles().orEmpty().sortedByDescending { it.lastModified() }.forEach { file ->
                room -= file.length()
                if (room < 0 || file.name !in names) file.delete()
            }
        }

    fun clear() = keepOnly(emptySet())

    private fun file(id: String) = File(folder, Uri.encode(id))

    private companion object {
        const val ROOM = 64L * 1024 * 1024
        val worker = Executors.newSingleThreadExecutor()
    }
}
