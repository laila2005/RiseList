package com.lmtech.voca

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import es.antonborri.home_widget.HomeWidgetBackgroundReceiver

/**
 * Routes a tap on a task row in the list widget.
 *
 * A ListView inside RemoteViews can carry exactly one PendingIntent template,
 * and every row fills in its own data against it. That is a problem here,
 * because the two things a row can do want completely different destinations:
 * ticking the checkbox must *not* open the app, and tapping the text must.
 *
 * So the single template points here, and this decides:
 *
 *  - `voca://toggle/<id>?done=1` hands off to home_widget's background worker,
 *    which spins up a headless Dart isolate. No activity, no app launch — the
 *    store listing promises tasks can be ticked "without opening the app", and
 *    this is what makes that true.
 *  - anything else opens MainActivity on the deep link, as before.
 *
 * The template must be created with FLAG_MUTABLE, or the per-row fill-in data
 * is silently discarded and every row behaves identically.
 */
class VocaWidgetActionReceiver : BroadcastReceiver() {

    companion object {
        const val ACTION = "com.lmtech.voca.WIDGET_ACTION"
        private const val TOGGLE_HOST = "toggle"

        /** home_widget's own action, which its receiver checks for. */
        private const val HOME_WIDGET_BACKGROUND_ACTION =
            "es.antonborri.home_widget.action.BACKGROUND"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val uri = intent.data ?: return

        if (uri.host == TOGGLE_HOST) {
            // Explicit component, so this reaches home_widget's receiver even
            // though it is not exported.
            val background = Intent(context, HomeWidgetBackgroundReceiver::class.java).apply {
                action = HOME_WIDGET_BACKGROUND_ACTION
                data = uri
            }
            context.sendBroadcast(background)
            return
        }

        val open = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            data = uri
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        context.startActivity(open)
    }
}
