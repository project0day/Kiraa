package app.kira.kira

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import kotlin.math.min

/**
 * Keeps the widgets on the home screen fresh between the half-hourly updates
 * of Android: redraws them when a prayer comes and every few minutes. The
 * alarm never wakes the phone: a dark screen shows no widgets.
 */
object WidgetTick {
    private const val STEP = 5L * 60 * 1000

    fun data(context: Context): SharedPreferences =
        context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)

    private fun placed(context: Context, manager: AppWidgetManager) =
        manager.installedProviders
            .filter { it.provider.packageName == context.packageName }
            .map { it.provider to manager.getAppWidgetIds(it.provider) }
            .filter { it.second.isNotEmpty() }

    fun refresh(context: Context) {
        val manager = AppWidgetManager.getInstance(context) ?: return
        for ((provider, ids) in placed(context, manager)) {
            try {
                val widget = Class.forName(provider.className).getDeclaredConstructor().newInstance() as KiraWidgetProvider
                for (id in ids) widget.renderOne(context, manager, id, data(context))
            } catch (_: Exception) {
                // One broken widget must not stop the others.
            }
        }
        schedule(context)
    }

    fun schedule(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val manager = AppWidgetManager.getInstance(context) ?: return
        val tick = PendingIntent.getBroadcast(
            context, 7100, Intent(context, WidgetTickReceiver::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        if (placed(context, manager).isEmpty()) {
            alarms.cancel(tick)
            return
        }
        val now = System.currentTimeMillis()
        val prayer = KiraWidgetProvider.nextTime(data(context))
        val at = min(now + STEP, if (prayer == null) Long.MAX_VALUE else prayer + 500)
        try {
            alarms.setExact(AlarmManager.RTC, at, tick)
        } catch (_: SecurityException) {
            alarms.set(AlarmManager.RTC, at, tick)
        }
    }
}

/** The alarm of [WidgetTick], a new time or a new time zone. */
class WidgetTickReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = WidgetTick.refresh(context)
}
