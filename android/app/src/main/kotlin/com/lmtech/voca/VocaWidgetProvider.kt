package com.lmtech.voca

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class VocaWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.voca_widget)

            WidgetStyle.applyCard(views, R.id.widget_card_fill, widgetData)

            val textColor = WidgetStyle.textColor(widgetData)
            views.setTextColor(R.id.widget_text, WidgetStyle.dim(textColor, 0.90f))
            views.setTextColor(R.id.widget_hint, WidgetStyle.dim(textColor, 0.20f))

            // The layout's own strings follow the *device* locale, while the
            // app has its own language setting that can differ. Prefer what
            // Dart sent; fall back to the resource before the first sync.
            widgetData.getString("widget_capture_title", null)?.let {
                views.setTextViewText(R.id.widget_text, it)
            }
            widgetData.getString("widget_tap_to_begin", null)?.let {
                views.setTextViewText(R.id.widget_hint, it)
            }

            val intent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = Uri.parse("voca://route/voice?autostart=true")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }

            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
