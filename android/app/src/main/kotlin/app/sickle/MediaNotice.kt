package app.sickle

import android.Manifest
import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.support.v4.media.MediaMetadataCompat
import android.support.v4.media.session.MediaSessionCompat
import android.support.v4.media.session.PlaybackStateCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.media.app.NotificationCompat.MediaStyle
import org.mozilla.geckoview.MediaSession

class MediaNotice(
    private val activity: Activity,
) {
    private val compat = MediaSessionCompat(activity, "sickle")
    private var playing: MediaSession? = null
    private var title = ""
    private var active = false
    private var asked = false

    private val controls =
        object : BroadcastReceiver() {
            override fun onReceive(
                context: Context,
                intent: Intent,
            ) {
                when (intent.action) {
                    PLAY -> playing?.play()
                    PAUSE -> playing?.pause()
                }
            }
        }

    init {
        val channel = NotificationChannel(CHANNEL, "Media", NotificationManager.IMPORTANCE_LOW)
        activity.getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        ContextCompat.registerReceiver(
            activity,
            controls,
            IntentFilter().apply {
                addAction(PLAY)
                addAction(PAUSE)
            },
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        compat.setCallback(
            object : MediaSessionCompat.Callback() {
                override fun onPlay() {
                    playing?.play()
                }

                override fun onPause() {
                    playing?.pause()
                }
            },
        )
    }

    fun played(
        media: MediaSession,
        nowPlaying: Boolean,
        page: String,
    ) {
        if (media !== playing || title.isEmpty()) title = page
        playing = media
        active = nowPlaying
        post()
    }

    fun titled(
        media: MediaSession,
        title: String?,
    ) {
        if (media !== playing) return
        this.title = title.orEmpty()
        post()
    }

    fun stopped(media: MediaSession) {
        if (media !== playing) return
        playing = null
        compat.isActive = false
        NotificationManagerCompat.from(activity).cancel(NOTICE)
    }

    private fun permitted(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
        val granted =
            ContextCompat.checkSelfPermission(activity, Manifest.permission.POST_NOTIFICATIONS) ==
                PackageManager.PERMISSION_GRANTED
        if (!granted && !asked) {
            asked = true
            activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTICE)
        }
        return granted
    }

    private fun post() {
        compat.isActive = true
        compat.setMetadata(
            MediaMetadataCompat
                .Builder()
                .putString(MediaMetadataCompat.METADATA_KEY_TITLE, title)
                .build(),
        )
        val state = if (active) PlaybackStateCompat.STATE_PLAYING else PlaybackStateCompat.STATE_PAUSED
        compat.setPlaybackState(
            PlaybackStateCompat
                .Builder()
                .setActions(PlaybackStateCompat.ACTION_PLAY_PAUSE)
                .setState(state, PlaybackStateCompat.PLAYBACK_POSITION_UNKNOWN, 1f)
                .build(),
        )
        if (!permitted()) return
        val action = if (active) PAUSE else PLAY
        val toggle =
            PendingIntent.getBroadcast(
                activity,
                0,
                Intent(action).setPackage(activity.packageName),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
        val open =
            PendingIntent.getActivity(
                activity,
                0,
                Intent(activity, MainActivity::class.java),
                PendingIntent.FLAG_IMMUTABLE,
            )
        val notice =
            NotificationCompat
                .Builder(activity, CHANNEL)
                .setSmallIcon(android.R.drawable.ic_media_play)
                .setContentTitle(title.ifEmpty { "Playing in Sickle" })
                .setContentIntent(open)
                .setOngoing(active)
                .addAction(
                    if (active) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play,
                    if (active) "Pause" else "Play",
                    toggle,
                ).setStyle(MediaStyle().setMediaSession(compat.sessionToken).setShowActionsInCompactView(0))
                .build()
        runCatching { NotificationManagerCompat.from(activity).notify(NOTICE, notice) }
    }

    fun release() {
        activity.unregisterReceiver(controls)
        compat.release()
    }

    private companion object {
        const val CHANNEL = "media"
        const val NOTICE = 7
        const val PLAY = "app.sickle.PLAY"
        const val PAUSE = "app.sickle.PAUSE"
    }
}
