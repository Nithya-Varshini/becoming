package com.becoming.becoming

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.os.Bundle
import android.util.Log
import android.widget.RemoteViews
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/**
 * The streak on the home screen. It starts as a square, 3 x 2 on most
 * phones, and the user can give it another size.
 *
 * The app saves what to show on each of the next days, so all rules stay in
 * lib/features/tasks/services/widget_plan.dart. Here the right day and part of
 * the day are picked, also when the app isn't opened.
 */
class SmallStreakWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { show(context, manager, it) }
        wakeLater(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = show(context, manager, id)

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            NEXT, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED -> refresh(context)
        }
    }

    override fun onDisabled(context: Context) {
        alarms(context).cancel(next(context))
    }

    companion object {
        /** A tap on the widget. */
        const val OPEN = "com.becoming.becoming.OPEN_TODAY"

        /** A new part of the day has started. */
        private const val NEXT = "com.becoming.becoming.WIDGET_NEXT"
        private const val FILE = "widget"
        private const val PLAN = "plan"

        /** The hours at which the coach can get another mood. */
        private const val NOON = 12
        private const val EVENING = 18
        private const val LATE = 21
        private const val NEARLY_SQUARE = 1.4f

        fun save(context: Context, plan: String) {
            context.getSharedPreferences(FILE, Context.MODE_PRIVATE)
                .edit().putString(PLAN, plan).apply()
            refresh(context)
        }

        fun refresh(context: Context) {
            val ids = idsOf(context)
            if (ids.isEmpty()) return
            val manager = AppWidgetManager.getInstance(context)
            ids.forEach { show(context, manager, it) }
            wakeLater(context)
        }

        private fun idsOf(context: Context): IntArray =
            AppWidgetManager.getInstance(context)
                ?.getAppWidgetIds(ComponentName(context, SmallStreakWidget::class.java))
                ?: IntArray(0)

        private fun show(context: Context, manager: AppWidgetManager, id: Int) {
            val views = try {
                val size = manager.getAppWidgetOptions(id)
                fun of(width: String, height: String) =
                    views(context, size.getInt(width), size.getInt(height))
                // A phone gives the size it has upright and the one on its side.
                val upright = of(
                    AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH,
                    AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT,
                )
                val onItsSide = of(
                    AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH,
                    AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT,
                )
                RemoteViews(onItsSide, upright)
            } catch (e: Exception) {
                Log.w("Becoming", "The widget could not be drawn", e)
                empty(context)
            }
            manager.updateAppWidget(id, views)
        }

        /** What it looks like before the app was opened: only the flame. */
        private fun empty(context: Context) =
            RemoteViews(context.packageName, R.layout.streak_widget).apply {
                setOnClickPendingIntent(R.id.streak_widget, open(context))
            }

        private fun views(context: Context, width: Int, height: Int): RemoteViews {
            val views = empty(context)
            val saved = context.getSharedPreferences(FILE, Context.MODE_PRIVATE)
                .getString(PLAN, null) ?: return views
            val plan = JSONObject(saved)
            val now = Calendar.getInstance()
            val day = dayOf(plan, now) ?: return views
            val part = when (now.get(Calendar.HOUR_OF_DAY)) {
                in 0 until NOON -> 0
                in NOON until EVENING -> 1
                in EVENING until LATE -> 2
                else -> 3
            }
            val look = plan.getJSONObject("looks")
                .getJSONObject(day.getJSONArray("moods").getString(part))
            val word = day.getJSONArray("words").getString(part)
            // Some launchers don't say how large it is.
            val high = if (height > 0) height else 170
            val place = if (width > 0) width else high
            // A place that is only a bit too wide still gets a square.
            val wide = if (place > high && place < high * NEARLY_SQUARE) high else place
            val picture: Bitmap =
                WidgetPainter(context, plan.getString("belt"), look, day, word).paint(wide, high)
            views.setImageViewBitmap(R.id.streak_picture, picture)
            views.setContentDescription(
                R.id.streak_picture,
                "${day.getString("count")} ${day.getString("unit")}. $word",
            )
            return views
        }

        /** Today, or the last day before it that was saved. */
        private fun dayOf(plan: JSONObject, now: Calendar): JSONObject? {
            val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(now.time)
            val days = plan.getJSONArray("days")
            var found = days.optJSONObject(0)
            for (i in 0 until days.length()) {
                val day = days.getJSONObject(i)
                if (day.getString("day") <= today) found = day
            }
            return found
        }

        /** Waits for the next part of the day, without waking the phone. */
        private fun wakeLater(context: Context) {
            val now = Calendar.getInstance()
            val at = now.clone() as Calendar
            val hour = when (now.get(Calendar.HOUR_OF_DAY)) {
                in 0 until NOON -> NOON
                in NOON until EVENING -> EVENING
                in EVENING until LATE -> LATE
                else -> {
                    at.add(Calendar.DAY_OF_MONTH, 1)
                    0
                }
            }
            at.set(Calendar.HOUR_OF_DAY, hour)
            at.set(Calendar.MINUTE, 0)
            at.set(Calendar.SECOND, 5)
            alarms(context).set(AlarmManager.RTC, at.timeInMillis, next(context))
        }

        private fun alarms(context: Context) =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        private fun next(context: Context) = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, SmallStreakWidget::class.java).setAction(NEXT),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        private fun open(context: Context) = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .setAction(OPEN)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
