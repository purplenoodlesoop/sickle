package app.sickle

import android.content.Context
import android.view.MotionEvent
import android.widget.FrameLayout

class PassThrough(
    context: Context,
) : FrameLayout(context) {
    var covered = false
    var barHeight = 0

    override fun dispatchTouchEvent(event: MotionEvent): Boolean {
        val above = event.y < height - barHeight
        if (event.actionMasked == MotionEvent.ACTION_DOWN && !covered && above) return false
        return super.dispatchTouchEvent(event)
    }
}
