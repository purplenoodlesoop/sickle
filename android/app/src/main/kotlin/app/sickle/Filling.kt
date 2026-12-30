package app.sickle

import android.content.Context
import android.view.View
import android.view.autofill.AutofillManager
import org.mozilla.geckoview.Autofill.Delegate
import org.mozilla.geckoview.Autofill.Node
import org.mozilla.geckoview.Autofill.NodeData
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoView

/** What Android's autofill hears of the page that is looked at, and of no other. */
class Filling(
    context: Context,
) {
    private val manager: AutofillManager? = context.getSystemService(AutofillManager::class.java)

    /**
     * A view for pages. Android leaves a view that was made without a layout out of what it shows to a service,
     * and all that is in it, unless the view says that it matters.
     */
    fun view(context: Context) = GeckoView(context).apply { importantForAutofill = View.IMPORTANT_FOR_AUTOFILL_YES }

    /** Shows [session] in [view], or nothing. What was offered for the page before ends with it. */
    fun show(
        view: GeckoView,
        session: GeckoSession?,
        private: Boolean,
    ) {
        leave()
        view.releaseSession()?.autofillDelegate = null
        if (session == null) return
        view.setSession(session)
        if (private) session.autofillDelegate = session.autofillDelegate?.let(::Unsaved)
    }

    fun leave() {
        manager?.cancel()
    }

    /**
     * Fills in like any other, but a login ends without the question whether to save it. Each call is passed on
     * by hand, since Kotlin's `by` leaves out what a Java interface has a body for.
     */
    private inner class Unsaved(
        private val usual: Delegate,
    ) : Delegate {
        override fun onSessionStart(session: GeckoSession) = usual.onSessionStart(session)

        override fun onSessionCommit(
            session: GeckoSession,
            node: Node,
            data: NodeData,
        ) = leave()

        override fun onSessionCancel(session: GeckoSession) = usual.onSessionCancel(session)

        override fun onNodeAdd(
            session: GeckoSession,
            node: Node,
            data: NodeData,
        ) = usual.onNodeAdd(session, node, data)

        override fun onNodeUpdate(
            session: GeckoSession,
            node: Node,
            data: NodeData,
        ) = usual.onNodeUpdate(session, node, data)

        override fun onNodeFocus(
            session: GeckoSession,
            focused: Node,
            data: NodeData,
        ) = usual.onNodeFocus(session, focused, data)

        override fun onNodeBlur(
            session: GeckoSession,
            prev: Node,
            data: NodeData,
        ) = usual.onNodeBlur(session, prev, data)
    }
}
