package com.lmtech.voca

import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews

/**
 * The card tint both widgets share.
 *
 * The design is glassmorphic — `backdrop-filter: blur(28px)` over the
 * wallpaper. A home-screen widget cannot blur what is behind it at any API
 * level, so the fill approximates it: a translucent dark wash under a hairline
 * rim. Over a photo wallpaper it still reads as glass.
 *
 * The fill is an ImageView rather than a background because `setColorFilter`
 * is remotable all the way back to API 16, while `setBackgroundTintList`
 * needs API 31 and this app ships to API 23. Tinting a background shape any
 * other way would mean giving up either the rounded corners or the rim.
 */
object WidgetStyle {
    /** The design's own glass tone, used until the user picks something. */
    private const val DEFAULT_FILL = 0xFF12101F.toInt()
    private const val DEFAULT_OPACITY = 0.82

    fun applyCard(views: RemoteViews, viewId: Int, data: SharedPreferences) {
        val color = data.getLong("widget_bg_color", DEFAULT_FILL.toLong()).toInt()
        val opacity = java.lang.Double.longBitsToDouble(
            data.getLong("widget_opacity", java.lang.Double.doubleToRawLongBits(DEFAULT_OPACITY))
        ).toFloat()

        // The colour filter multiplies the drawable's white, so only the RGB
        // matters here; alpha is carried separately by setImageAlpha.
        views.setInt(viewId, "setColorFilter", Color.rgb(Color.red(color), Color.green(color), Color.blue(color)))
        views.setInt(viewId, "setImageAlpha", (opacity * 255).toInt().coerceIn(0, 255))
    }

    fun textColor(data: SharedPreferences): Int =
        data.getLong("widget_text_color", Color.WHITE.toLong()).toInt()

    /** The same colour at reduced opacity, for secondary and completed text. */
    fun dim(color: Int, alpha: Float): Int =
        Color.argb((alpha * 255).toInt().coerceIn(0, 255), Color.red(color), Color.green(color), Color.blue(color))
}
