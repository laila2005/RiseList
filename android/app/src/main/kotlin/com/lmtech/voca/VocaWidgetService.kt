package com.lmtech.voca

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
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

    data class TaskItem(val id: String, val title: String, val category: String, val priority: String)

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
                    tasks.add(TaskItem(parts[0], parts[1], parts[2], parts[3]))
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
        
        views.setTextViewText(R.id.item_text, task.title)
        views.setTextColor(R.id.item_text, textColor)
        views.setTextColor(R.id.item_icon, textColor)

        // Set fill-in intent for deep linking
        val fillInIntent = Intent().apply {
            data = Uri.parse("voca://route/task/${task.id}")
        }
        views.setOnClickFillInIntent(R.id.item_root, fillInIntent)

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
