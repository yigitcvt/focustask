package com.example.todo_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class TodoAppWidgetProvider : AppWidgetProvider() {
    companion object {
        const val PREFS_NAME = "todo_widget_prefs"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, TodoAppWidgetProvider::class.java)
            )
            if (ids.isNotEmpty()) {
                for (id in ids) {
                    updateAppWidget(context, manager, id)
                }
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val title = prefs.getString("title", "Today's Tasks") ?: "Today's Tasks"
            val date = prefs.getString("date", "") ?: ""
            val progress = prefs.getString("progress", "0/0") ?: "0/0"
            val lines = prefs.getString("lines", "") ?: ""
            val emptyText = prefs.getString("emptyText", "All clear for today!") ?: "All clear for today!"

            val views = RemoteViews(context.packageName, R.layout.todo_widget_layout)
            views.setTextViewText(R.id.widget_title, if (date.isNotEmpty()) "$title • $date" else title)
            views.setTextViewText(R.id.widget_progress, progress)
            views.setTextViewText(
                R.id.widget_tasks,
                if (lines.isNotBlank()) lines else emptyText
            )

            val intent = Intent(context, MainActivity::class.java).apply {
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

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }
}
