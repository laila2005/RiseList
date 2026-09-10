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

            // Read preferences
            val bgColor = widgetData.getLong("widget_bg_color", android.graphics.Color.parseColor("#E6000000").toLong()).toInt()
            val textColor = widgetData.getLong("widget_text_color", android.graphics.Color.WHITE.toLong()).toInt()
            val opacityLong = widgetData.getLong("widget_opacity", java.lang.Double.doubleToRawLongBits(0.8))
            val opacity = java.lang.Double.longBitsToDouble(opacityLong).toFloat()
            
            val alphaInt = (opacity * 255).toInt().coerceIn(0, 255)
            val colorWithAlpha = android.graphics.Color.argb(
                alphaInt, 
                android.graphics.Color.red(bgColor), 
                android.graphics.Color.green(bgColor), 
                android.graphics.Color.blue(bgColor)
            )
            
            views.setInt(R.id.widget_root, "setBackgroundColor", colorWithAlpha)
            views.setTextColor(R.id.widget_text, textColor)
            views.setTextColor(R.id.widget_icon, textColor)

            // Prefer the app's in-app language over the device locale that
            // the layout's own string resource follows.
            widgetData.getString("widget_tap_to_plan", null)?.let {
                views.setTextViewText(R.id.widget_text, it)
            }

            // Intent to open the app with a specific deep link or route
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
