package app.kira.kira

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.time.LocalDate
import java.time.ZoneId
import java.time.chrono.HijrahDate
import java.time.temporal.ChronoField
import java.util.concurrent.TimeUnit
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.roundToInt
import kotlin.math.sin

/** What a concrete provider renders. */
enum class WidgetKind { NEXT, SCHEDULE, DATE, QIBLA, QUOTE, LIVE }

/**
 * Base class for the 15 KIRAA home-screen widgets (v1.4.0):
 * 5 families (next prayer, schedule, date, qibla, verse) × 3 themes
 * (dark, light, gold), each individually configurable with a background
 * transparency picked at install time (opaque / semi / transparent).
 *
 * The Flutter side pushes a small localized payload into the
 * "HomeWidgetPreferences" SharedPreferences via home_widget. Android
 * refreshes widgets every 30 minutes (updatePeriodMillis) and on every
 * HomeWidget.updateWidget() from the app. Time-critical values are
 * recomputed NATIVELY so they stay fresh between app launches:
 *  * the next prayer, its countdown and today's times from `wi_plan`;
 *  * the Gregorian date via java.time (day + localized month names);
 *  * the Hijri date via java.time.chrono.HijrahDate (Umm al-Qura);
 *  * the Qibla bearing + rotated arrow from `wi_lat`/`wi_lng`.
 *
 * Tapping a widget opens the app.
 */
abstract class KiraWidgetProvider : HomeWidgetProvider() {

    /** What this provider renders. */
    protected abstract val kind: WidgetKind

    /** Inflated layout (next / schedule / date / qibla / quote). */
    protected abstract val layoutRes: Int

    /** Rounded background drawable per transparency level. */
    protected abstract val bgOpaque: Int
    protected abstract val bgSemi: Int
    protected abstract val bgTrans: Int

    protected open val accentColor: Int = Color.parseColor("#D9B77A")
    protected open val textColor: Int = Color.parseColor("#F5F0E6")
    protected open val mutedColor: Int = Color.parseColor("#A8B6BC")

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            renderOne(context, appWidgetManager, id, widgetData)
        }
        WidgetTick.schedule(context)
    }

    /**
     * Renders ONE widget instance. Public so the configuration activity
     * can apply a freshly picked transparency immediately.
     */
    open fun renderOne(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        data: SharedPreferences,
    ) {
        val views = RemoteViews(context.packageName, layoutRes)

        // Theme: background (per-instance transparency) + text roles.
        views.setInt(R.id.widget_root, "setBackgroundResource", bgFor(data, id))
        views.setTextColor(R.id.wi_app, accentColor)
        views.setTextColor(R.id.wi_city, mutedColor)

        when (kind) {
            WidgetKind.NEXT -> renderNext(views, data)
            WidgetKind.SCHEDULE -> renderSchedule(views, data)
            WidgetKind.DATE -> renderDate(views, data)
            WidgetKind.QIBLA -> renderQibla(views, data)
            WidgetKind.QUOTE -> renderQuote(views, data)
            WidgetKind.LIVE -> Unit // see LiveWidget
        }

        views.setOnClickPendingIntent(R.id.widget_root, openApp(context))
        manager.updateAppWidget(id, views)
    }

    protected fun openApp(context: Context): PendingIntent {
        val launch: Intent? =
            context.packageManager.getLaunchIntentForPackage(context.packageName)
        return PendingIntent.getActivity(
            context,
            0,
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /** Background drawable matching the transparency picked at install. */
    private fun bgFor(data: SharedPreferences, id: Int): Int {
        val alpha = data.getInt("wi_alpha_$id", 255)
        return when {
            alpha >= 250 -> bgOpaque
            alpha >= 140 -> bgSemi
            else -> bgTrans
        }
    }

    // ── 14-DAY PLAN (pushed by the app, resolved here at every refresh) ──

    protected class PlanDay(val date: String, val times: List<String>, val epochs: List<Long>)

    protected fun plan(data: SharedPreferences): List<PlanDay> = try {
        (data.getString("wi_plan", "") ?: "").split(";").filter { it.isNotEmpty() }.map {
            val (date, times, epochs) = it.split("|")
            PlanDay(date, times.split(","), epochs.split(",").map(String::toLong))
        }
    } catch (_: Exception) {
        emptyList()
    }

    /** Today's calendar date in the timezone of the chosen city. */
    protected fun today(data: SharedPreferences): LocalDate = try {
        LocalDate.now(ZoneId.of(data.getString("wi_tz", null)))
    } catch (_: Exception) {
        LocalDate.now()
    }

    /** Next prayer as (day, slot); sunrise (slot 1) is not a prayer. */
    protected fun nextSlot(data: SharedPreferences): Pair<PlanDay, Int>? {
        val now = System.currentTimeMillis()
        for (day in plan(data)) {
            for (i in day.epochs.indices) {
                if (i != 1 && day.epochs[i] > now) return day to i
            }
        }
        return null
    }

    /** The name of a time on an ISO date: the noon prayer of a Friday is the Jumu'ah. */
    protected fun nameOn(data: SharedPreferences, i: Int, date: String?): String {
        val friday = i == 2 && try {
            LocalDate.parse(date).dayOfWeek == java.time.DayOfWeek.FRIDAY
        } catch (_: Exception) {
            false
        }
        return (if (friday) data.getString("wi_name_jumua", null) else null)
            ?: data.getString("wi_name_$i", "") ?: ""
    }

    // ── NEXT ────────────────────────────────────────────────────────────

    private fun renderNext(views: RemoteViews, data: SharedPreferences) {
        val city = data.getString("wi_city", "") ?: ""
        val slot = nextSlot(data)
        val nextName = slot?.let { nameOn(data, it.second, it.first.date) } ?: ""
        val nextTime = slot?.let { it.first.times[it.second] } ?: "—"
        val nextAt = slot?.let { it.first.epochs[it.second] } ?: 0L

        views.setTextViewText(R.id.wi_city, city)
        views.setTextColor(R.id.wi_next_name, textColor)
        views.setTextColor(R.id.wi_next_time, accentColor)
        views.setTextColor(R.id.wi_countdown, mutedColor)
        views.setTextViewText(R.id.wi_next_name, nextName)
        views.setTextViewText(R.id.wi_next_time, nextTime)
        views.setTextViewText(R.id.wi_countdown, countdownLabel(data, nextAt))
    }

    /** "in 2 h 15 min" — recomputed natively from the stored epoch. */
    private fun countdownLabel(data: SharedPreferences, nextAt: Long): String {
        if (nextAt <= 0L) return ""
        val diff = nextAt - System.currentTimeMillis()
        if (diff <= 0) return ""
        val h = TimeUnit.MILLISECONDS.toHours(diff)
        val m = TimeUnit.MILLISECONDS.toMinutes(diff) % 60
        val fmtH = data.getString("wi_fmt_h", "in {h} h {m} min") ?: "in {h} h {m} min"
        val fmtM = data.getString("wi_fmt_m", "in {m} min") ?: "in {m} min"
        return if (h > 0) {
            fmtH.replace("{h}", h.toString()).replace("{m}", m.toString())
        } else {
            fmtM.replace("{m}", m.toString())
        }
    }

    // ── SCHEDULE ────────────────────────────────────────────────────────

    private fun renderSchedule(views: RemoteViews, data: SharedPreferences) {
        val city = data.getString("wi_city", "") ?: ""
        val date = gregLabel(data)
        views.setTextViewText(R.id.wi_city, if (city.isEmpty()) "" else "$city · $date")
        fillRows(views, data)
    }

    private fun fillRows(views: RemoteViews, data: SharedPreferences) {
        val rows = data.getInt("wi_rows", 0)
        val date = today(data).toString()
        val day = plan(data).firstOrNull { it.date == date }
        val nextIdx = nextSlot(data)?.takeIf { it.first.date == date }?.second ?: -1
        val nameIds = intArrayOf(
            R.id.wi_row_name_0, R.id.wi_row_name_1, R.id.wi_row_name_2,
            R.id.wi_row_name_3, R.id.wi_row_name_4, R.id.wi_row_name_5,
        )
        val timeIds = intArrayOf(
            R.id.wi_row_time_0, R.id.wi_row_time_1, R.id.wi_row_time_2,
            R.id.wi_row_time_3, R.id.wi_row_time_4, R.id.wi_row_time_5,
        )
        for (i in nameIds.indices) {
            if (i < rows) {
                val isNext = i == nextIdx
                val name = nameOn(data, i, date).ifEmpty { "—" }
                val time = day?.times?.getOrNull(i) ?: data.getString("wi_time_$i", "—") ?: "—"
                views.setTextViewText(nameIds[i], (if (isNext) "▸ " else "") + name)
                views.setTextColor(nameIds[i], if (isNext) accentColor else textColor)
                views.setTextViewText(timeIds[i], time)
                views.setTextColor(timeIds[i], if (isNext) accentColor else mutedColor)
            } else {
                views.setViewVisibility(nameIds[i], View.GONE)
                views.setViewVisibility(timeIds[i], View.GONE)
            }
        }
    }

    // ── DATE (Gregorian + Hijri, recomputed natively at every refresh) ──

    private fun renderDate(views: RemoteViews, data: SharedPreferences) {
        val city = data.getString("wi_city", "") ?: ""
        views.setTextViewText(R.id.wi_city, city)
        views.setTextColor(R.id.wi_date_greg, textColor)
        views.setTextColor(R.id.wi_date_hijri, accentColor)
        views.setTextViewText(R.id.wi_date_greg, gregLabel(data))
        views.setTextViewText(R.id.wi_date_hijri, hijriLabel(data))
    }

    /** "5 mai" — today + localized month name pushed by the Flutter side. */
    protected fun gregLabel(data: SharedPreferences, date: LocalDate = today(data)): String {
        val months = (data.getString("wi_months_greg", "") ?: "").split(",")
        return try {
            val m = date.monthValue
            val name = if (months.size >= m) months[m - 1].trim() else date.month.name.lowercase()
            "${date.dayOfMonth} $name"
        } catch (_: Exception) {
            data.getString("wi_date", "") ?: ""
        }
    }

    /** "21 Chawwal 1447" — HijrahDate (Umm al-Qura) + localized month names. */
    private fun hijriLabel(data: SharedPreferences): String {
        val months = (data.getString("wi_months_hijri", "") ?: "").split(",")
        return try {
            val h = HijrahDate.from(today(data).plusDays(data.getString("wi_hijri_adjust", null)?.toLongOrNull() ?: 0L))
            val d = h.get(ChronoField.DAY_OF_MONTH)
            val m = h.get(ChronoField.MONTH_OF_YEAR)
            val y = h.get(ChronoField.YEAR)
            val name = if (months.size >= m) months[m - 1].trim() else "H$m"
            "$d $name $y"
        } catch (_: Exception) {
            // Desugared java.time unavailable / chronology failure —
            // fall back to the string pre-formatted by the Flutter side.
            data.getString("wi_hijri", "") ?: ""
        }
    }

    // ── QIBLA (bearing + rotated arrow, computed natively) ───────────────

    private fun renderQibla(views: RemoteViews, data: SharedPreferences) {
        val city = data.getString("wi_city", "") ?: ""
        // Coordinates are pushed as STRINGS by the Flutter side (home_widget
        // persists Double as raw bits — strings avoid that format entirely).
        val lat = (data.getString("wi_lat", null) ?: "").toDoubleOrNull() ?: 0.0
        val lng = (data.getString("wi_lng", null) ?: "").toDoubleOrNull() ?: 0.0

        val bearing = if (lat != 0.0 || lng != 0.0) qiblaBearing(lat, lng) else null
        if (bearing != null) {
            views.setImageViewBitmap(R.id.wi_qibla_arrow, arrowBitmap(bearing))
            views.setTextViewText(R.id.wi_qibla_deg, "${bearing.roundToInt()}°")
        } else {
            views.setImageViewBitmap(R.id.wi_qibla_arrow, arrowBitmap(0.0))
            views.setTextViewText(R.id.wi_qibla_deg, "—")
        }
        views.setTextViewText(R.id.wi_city, city)
        views.setTextColor(R.id.wi_qibla_deg, textColor)
    }

    /** Great-circle initial bearing from (lat,lng) to the Kaaba, degrees. */
    private fun qiblaBearing(lat: Double, lng: Double): Double {
        val kaabaLat = Math.toRadians(21.4225)
        val kaabaLng = Math.toRadians(39.8262)
        val phi = Math.toRadians(lat)
        val dLng = kaabaLng - Math.toRadians(lng)
        val y = sin(dLng)
        val x = cos(phi) * kotlin.math.tan(kaabaLat) - sin(phi) * cos(dLng)
        val bearing = Math.toDegrees(atan2(y, x))
        return (bearing + 360.0) % 360.0
    }

    /** Arrow needle pointing to the bearing (0° = up/north). */
    private fun arrowBitmap(bearing: Double): Bitmap {
        val size = 96
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        canvas.rotate(bearing.toFloat(), size / 2f, size / 2f)

        val needle = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accentColor }
        val tail = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = mutedColor }
        val head = Path().apply {
            moveTo(size / 2f, 10f)
            lineTo(size / 2f - 13f, 34f)
            lineTo(size / 2f + 13f, 34f)
            close()
        }
        val stroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = mutedColor
            style = Paint.Style.STROKE
            strokeWidth = 3f
        }

        // Tail (south half, muted) + head (north half, accent).
        canvas.drawCircle(size / 2f, 62f, 3.5f, tail)
        val tailLine = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = mutedColor
            strokeWidth = 5f
            strokeCap = Paint.Cap.ROUND
        }
        canvas.drawLine(size / 2f, 48f, size / 2f, 62f, tailLine)
        canvas.drawLine(size / 2f, 34f, size / 2f, 48f, needle.apply {
            style = Paint.Style.STROKE
            strokeWidth = 5f
            strokeCap = Paint.Cap.ROUND
        })
        canvas.drawPath(head, needle.apply { style = Paint.Style.FILL })

        // Outer ring.
        stroke.strokeWidth = 2f
        canvas.drawCircle(size / 2f, size / 2f, 44f, stroke)
        return bmp
    }

    // ── QUOTE (verse of the day, pre-formatted by the Flutter side) ──────

    private fun renderQuote(views: RemoteViews, data: SharedPreferences) {
        val text = data.getString("wi_quote_text", "") ?: ""
        val ref = data.getString("wi_quote_ref", "") ?: ""
        views.setTextViewText(R.id.wi_quote_text, text)
        views.setTextViewText(R.id.wi_quote_ref, ref)
        views.setTextColor(R.id.wi_quote_text, textColor)
        views.setTextColor(R.id.wi_quote_ref, mutedColor)
    }

    companion object {
        /** When the next prayer comes, if the plan still knows it. */
        fun nextTime(data: SharedPreferences): Long? {
            val now = System.currentTimeMillis()
            return (data.getString("wi_plan", "") ?: "").split(";")
                .flatMap { day -> day.substringAfterLast('|', "").split(",").filterIndexed { i, _ -> i != 1 } }
                .mapNotNull { it.toLongOrNull() }
                .firstOrNull { it > now }
        }
    }
}
