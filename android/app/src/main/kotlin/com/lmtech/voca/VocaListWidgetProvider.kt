package com.lmtech.voca

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class VocaListWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.voca_list_widget)

            WidgetStyle.applyCard(views, R.id.widget_card_fill, widgetData)

            val textColor = WidgetStyle.textColor(widgetData)
            views.setTextColor(R.id.widget_title, WidgetStyle.dim(textColor, 0.85f))
            views.setTextColor(R.id.widget_date, WidgetStyle.dim(textColor, 0.20f))
            views.setTextColor(R.id.widget_empty_text, WidgetStyle.dim(textColor, 0.54f))

            // The layout's own strings follow the device locale. The app has
            // its own in-app language setting, which can differ, so prefer
            // what Dart sent and fall back to the resource when it has not
            // synced yet (first install, before the first task change).
            widgetData.getString("widget_title", null)?.let {
                views.setTextViewText(R.id.widget_title, it)
            }
            widgetData.getString("widget_empty", null)?.let {
                views.setTextViewText(R.id.widget_empty_text, it)
            }
            // Formatted in Dart rather than here: a date is the one piece of
            // chrome that would otherwise silently follow the device locale
            // and print Western digits on an Arabic widget.
            views.setTextViewText(R.id.widget_date, widgetData.getString("widget_date", "") ?: "")

            // Set up RemoteViewsService for ListView
            val intent = Intent(context, VocaWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            views.setRemoteAdapter(R.id.widget_list, intent)
            views.setEmptyView(R.id.widget_list, R.id.widget_empty_text)

            // Repainting the widget is not enough to refresh the rows. The
            // RemoteViewsFactory caches what it read in onDataSetChanged and
            // will happily serve it forever; only this tells it to read the
            // preferences again. Without it, ticking a task off from the
            // widget updated the stored payload and changed nothing on screen
            // — and an edit made inside the app only showed up once the
            // launcher happened to rebuild the factory.
            appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetId, R.id.widget_list)

            // One template for the whole collection; each row fills in its own
            // URI against it. It goes to a broadcast rather than straight to
            // MainActivity because a row has two jobs now — tick the checkbox
            // without opening the app, or open the task — and only
            // VocaWidgetActionReceiver can tell them apart.
            //
            // FLAG_MUTABLE is load-bearing: an immutable template ignores every
            // fill-in intent, so all rows would act on the same task.
            val clickIntent = Intent(context, VocaWidgetActionReceiver::class.java).apply {
                action = VocaWidgetActionReceiver.ACTION
            }
            val clickPendingIntent = PendingIntent.getBroadcast(
                context,
                0,
                clickIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
            )
            views.setPendingIntentTemplate(R.id.widget_list, clickPendingIntent)

            // Header click to open app
            val headerIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val headerPendingIntent = PendingIntent.getActivity(
                context,
                0,
                headerIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_title, headerPendingIntent)

            // The empty state invites a tap, so it has to answer one — straight
            // into the recorder, which is the thing it is asking for.
            val emptyIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = Uri.parse("voca://route/voice?autostart=true")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val emptyPendingIntent = PendingIntent.getActivity(
                context,
                1,
                emptyIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_empty_text, emptyPendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
