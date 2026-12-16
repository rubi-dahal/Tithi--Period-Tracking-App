package com.tithi.periodtracker

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.time.LocalDate
import org.json.JSONException
import org.json.JSONObject

/**
 * The home-screen widget: cycle day and phase (or, in discreet mode, only
 * the day number). Tithi's Dart code prepares the text for each of the
 * coming days; this class only picks today's entry, so the widget is right
 * after midnight even if the app has not been opened.
 */
class TithiWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val json = widgetData.getString(DATA_KEY, null)
        val layout = when (paletteOf(json)) {
            "plum" -> R.layout.tithi_widget_plum
            "lavender" -> R.layout.tithi_widget_lavender
            else -> R.layout.tithi_widget
        }
        val (title, body) = linesFor(
            json,
            LocalDate.now().toEpochDay(),
            context.getString(R.string.widget_fallback_title) to
                context.getString(R.string.widget_fallback_body),
        )
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, layout).apply {
                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_body, body)
                setContentDescription(R.id.widget_root, "$title. $body")
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    /** A time zone or clock change can move "today": redraw at once. */
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_TIME_CHANGED -> {
                val manager = AppWidgetManager.getInstance(context)
                val ids = manager.getAppWidgetIds(
                    ComponentName(context, TithiWidgetProvider::class.java),
                )
                if (ids.isNotEmpty()) onUpdate(context, manager, ids)
            }
        }
    }

    /** The last widget was removed: forget what it showed. */
    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .edit()
            .remove(DATA_KEY)
            .apply()
    }

    companion object {
        /** Must match `HomeWidgetPluginGateway.dataKey` in Dart. */
        const val DATA_KEY = "tithi_widget"

        /** The home_widget plugin's storage (app-private). */
        private const val PREFERENCES = "HomeWidgetPreferences"

        /** The palette name in the stored JSON, or "dustyRose". */
        fun paletteOf(json: String?): String {
            if (json == null) return "dustyRose"
            return try {
                JSONObject(json).optString("palette", "dustyRose")
            } catch (e: JSONException) {
                "dustyRose"
            }
        }

        /**
         * Today's title and body from the stored JSON, else its fallback,
         * else [default] (no data yet, or data that cannot be read).
         */
        fun linesFor(
            json: String?,
            epochDay: Long,
            default: Pair<String, String>,
        ): Pair<String, String> {
            if (json == null) return default
            return try {
                val root = JSONObject(json)
                val fallback = root.optJSONArray("fallback")
                    ?.takeIf { it.length() == 2 }
                    ?.let { it.getString(0) to it.getString(1) }
                    ?: default
                root.optJSONObject("days")
                    ?.optJSONArray(epochDay.toString())
                    ?.takeIf { it.length() == 2 }
                    ?.let { it.getString(0) to it.getString(1) }
                    ?: fallback
            } catch (e: JSONException) {
                default
            }
        }
    }
}
