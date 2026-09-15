package com.lmtech.voca

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.text.SpannableString
import android.text.Spanned
import android.text.style.StrikethroughSpan
import android.widget.RemoteViews
import android.widget.RemoteViewsService

class VocaWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return VocaWidgetFactory(this.applicationContext)
    }
}

class VocaWidgetFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {

    private var tasks = mutableListOf<TaskItem>()
    private var textColor = Color.WHITE

    data class TaskItem(
        val id: String,
        val title: String,
        val category: String,
        val priority: String,
        val done: Boolean,
    )

    override fun onCreate() {
        // Init
    }

    override fun onDataSetChanged() {
        // Read data from SharedPreferences
        val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val tasksString = prefs.getString("widget_tasks", "") ?: ""
        textColor = prefs.getLong("widget_text_color", Color.WHITE.toLong()).toInt()

        tasks.clear()
        if (tasksString.isNotEmpty()) {
            val lines = tasksString.split("\n")
            for (line in lines) {
                if (line.trim().isEmpty()) continue
                val parts = line.split("|")
                if (parts.size >= 4) {
                    // The done flag is a fifth field appended later; a payload
                    // written by an older build simply has no fifth part, and
                    // everything in it was undone by definition.
                    tasks.add(
                        TaskItem(
                            parts[0],
                            parts[1],
                            parts[2],
                            parts[3],
                            parts.getOrNull(4) == "1",
                        )
                    )
                }
            }
        }
    }

    override fun onDestroy() {
        tasks.clear()
    }

    override fun getCount(): Int {
        return tasks.size
    }

    override fun getViewAt(position: Int): RemoteViews {
        if (position >= tasks.size) return RemoteViews(context.packageName, R.layout.voca_widget_list_item)

        val task = tasks[position]
        val views = RemoteViews(context.packageName, R.layout.voca_widget_list_item)

        if (task.done) {
            // A StrikethroughSpan rather than setPaintFlags: RemoteViews only
            // permits reflective calls into methods marked @RemotableViewMethod,
            // and setPaintFlags is not one. Standard spans are Parcelable and
            // survive the trip to the launcher process intact.
            val struck = SpannableString(task.title)
            struck.setSpan(StrikethroughSpan(), 0, struck.length, Spanned.SPAN_INCLUSIVE_EXCLUSIVE)
            views.setTextViewText(R.id.item_text, struck)
            views.setTextColor(R.id.item_text, WidgetStyle.dim(textColor, 0.30f))
            views.setImageViewResource(R.id.item_check, R.drawable.widget_check_on)
        } else {
            views.setTextViewText(R.id.item_text, task.title)
            views.setTextColor(R.id.item_text, WidgetStyle.dim(textColor, 0.78f))
            views.setImageViewResource(R.id.item_check, R.drawable.widget_check_off)
        }

        // Two targets in one row. The checkbox ticks the task off in place;
        // everything else opens it. The checkbox's fill-in is set on the padded
        // wrapper rather than the 14dp image, because 14dp is well under the
        // 48dp minimum touch target and the row underneath would swallow most
        // attempts to hit it.
        //
        // The URI carries the state we want, not "flip it" — a second tap
        // while the first write is still in flight then lands on the same
        // answer the user is looking at rather than undoing it.
        views.setOnClickFillInIntent(
            R.id.item_check_target,
            Intent().apply {
                data = Uri.parse("voca://toggle/${task.id}?done=${if (task.done) 0 else 1}")
            },
        )
        // Deliberately NOT on item_root. A fill-in intent on the item's root
        // covers the whole row and swallows the checkbox's own tap, so every
        // tap opened the task and nothing could be ticked. The text view fills
        // the remaining width, so this loses no usable area.
        views.setOnClickFillInIntent(
            R.id.item_text,
            Intent().apply { data = Uri.parse("voca://route/task/${task.id}") },
        )

        return views
    }

    override fun getLoadingView(): RemoteViews? {
        return null
    }

    override fun getViewTypeCount(): Int {
        return 1
    }

    override fun getItemId(position: Int): Long {
        return position.toLong()
    }

    override fun hasStableIds(): Boolean {
        return true
    }
}
