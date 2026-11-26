package com.example.todo_app

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val WIDGET_CHANNEL = "com.example.todo_app/widget"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "updateWidget") {
                    val prefs = applicationContext.getSharedPreferences(
                        TodoAppWidgetProvider.PREFS_NAME,
                        Context.MODE_PRIVATE
                    )
                    val editor = prefs.edit()
                    editor.putString("title", call.argument<String>("title") ?: "Today's Tasks")
                    editor.putString("date", call.argument<String>("date") ?: "")
                    editor.putString("progress", call.argument<String>("progress") ?: "0/0")
                    editor.putString("lines", call.argument<String>("lines") ?: "")
                    editor.putString("emptyText", call.argument<String>("emptyText") ?: "All clear for today!")
                    val accentNumber = call.argument<Number>("accentArgb")?.toInt() ?: 0xFF4F46E5.toInt()
                    editor.putInt("accentArgb", accentNumber)
                    editor.apply()

                    TodoAppWidgetProvider.updateAllWidgets(applicationContext)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
