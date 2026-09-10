package com.lmtech.voca

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import android.graphics.Color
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

            // Read preferences
            val bgColor = widgetData.getLong("widget_bg_color", Color.parseColor("#E6000000").toLong()).toInt()
            val textColor = widgetData.getLong("widget_text_color", Color.WHITE.toLong()).toInt()
            val opacityLong = widgetData.getLong("widget_opacity", java.lang.Double.doubleToRawLongBits(0.8))
            val opacity = java.lang.Double.longBitsToDouble(opacityLong).toFloat()
            // In Android, we can just use setInt for background color
            // Combine opacity with bgColor
            val alphaInt = (opacity * 255).toInt().coerceIn(0, 255)
            val colorWithAlpha = Color.argb(alphaInt, Color.red(bgColor), Color.green(bgColor), Color.blue(bgColor))
            
            views.setInt(R.id.widget_root, "setBackgroundColor", colorWithAlpha)
            views.setTextColor(R.id.widget_title, textColor)
            views.setTextColor(R.id.widget_empty_text, textColor)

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

            // Set up RemoteViewsService for ListView
            val intent = Intent(context, VocaWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            views.setRemoteAdapter(R.id.widget_list, intent)
            views.setEmptyView(R.id.widget_list, R.id.widget_empty_text)

            // Set up deep linking template for items
            // This intent fires when an item in the ListView is clicked
            val clickIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val clickPendingIntent = PendingIntent.getActivity(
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

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
