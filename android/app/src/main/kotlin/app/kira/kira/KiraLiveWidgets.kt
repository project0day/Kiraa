package app.kira.kira

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Bundle
import android.os.SystemClock
import android.widget.RemoteViews
import android.view.View
import java.time.DayOfWeek
import java.time.LocalDate
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sin

// ══════════════════════════════════════════════════════════════════════
// Widgets with a countdown that ticks every second (v1.10.0): 4 compact and
// 4 medium ones. The colors are picked per widget in WidgetConfigActivity
// (`wi_theme_<id>`). The seconds are counted by the launcher itself
// (Chronometer); the pictures are redrawn by WidgetTick.
// ══════════════════════════════════════════════════════════════════════

/** Colors of a live widget. */
enum class LiveLook(
    val key: String,
    val text: Int,
    val muted: Int,
    val accent: Int,
    val line: Int,
    val onAccent: Int,
    val cell: Int,
    private val opaque: Int,
    private val semi: Int,
    private val clear: Int,
) {
    DARK(
        "dark", 0xFFF5F0E6.toInt(), 0xFFA8B6BC.toInt(), 0xFFD9B77A.toInt(), 0x59D9B77A, 0xFF0A2622.toInt(),
        R.drawable.widget_cell_gold,
        R.drawable.widget_bg_dark, R.drawable.widget_bg_dark_semi, R.drawable.widget_bg_dark_trans,
    ),
    LIGHT(
        "light", 0xFF1B2A33.toInt(), 0xFF5C6B73.toInt(), 0xFF855F20.toInt(), 0x59855F20, 0xFFFFFFFF.toInt(),
        R.drawable.widget_cell_bronze,
        R.drawable.widget_bg_light, R.drawable.widget_bg_light_semi, R.drawable.widget_bg_light_trans,
    ),
    GOLD(
        "gold", 0xFFF5F0E6.toInt(), 0xFFE8CE9A.toInt(), 0xFFD9B77A.toInt(), 0x80D9B77A.toInt(), 0xFF0A2622.toInt(),
        R.drawable.widget_cell_gold,
        R.drawable.widget_bg_gold, R.drawable.widget_bg_gold_semi, R.drawable.widget_bg_gold_trans,
    ),
    GLASS(
        "glass", 0xFFFFFFFF.toInt(), 0xFFE3EAEC.toInt(), 0xFFF0D49B.toInt(), 0x59FFFFFF, 0xFF0A2622.toInt(),
        R.drawable.widget_cell_gold,
        R.drawable.widget_bg_glass, R.drawable.widget_bg_glass, R.drawable.widget_bg_glass,
    );

    fun background(alpha: Int): Int = when {
        alpha >= 250 -> opaque
        alpha >= 140 -> semi
        else -> clear
    }

    companion object {
        /** The look of a widget; a new one takes the look picked in the app. */
        fun of(data: SharedPreferences, id: Int): LiveLook {
            val own = data.getString("wi_theme_$id", null)
            val key = own ?: data.getString("wi_theme_new", null) ?: DARK.key
            if (own == null) data.edit().putString("wi_theme_$id", key).apply()
            return entries.firstOrNull { it.key == key } ?: DARK
        }
    }
}

abstract class LiveWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.LIVE
    override val bgOpaque: Int get() = R.drawable.widget_bg_dark
    override val bgSemi: Int get() = R.drawable.widget_bg_dark_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_dark_trans

    /** False for a widget with its own background and colors. */
    open val themed: Boolean get() = true

    /** The coming prayer. [index] counts the sunrise too: 0..5. */
    protected class Coming(
        val index: Int,
        val name: String,
        val time: String,
        val at: Long,
        val from: Long,
        val times: List<String>,
        val epochs: List<Long>,
        val date: LocalDate,
        val isToday: Boolean,
    )

    protected abstract fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int)

    final override fun renderOne(context: Context, manager: AppWidgetManager, id: Int, data: SharedPreferences) {
        val look = if (themed) LiveLook.of(data, id) else LiveLook.DARK
        val views = RemoteViews(context.packageName, layoutRes)
        if (themed) {
            views.setInt(R.id.widget_root, "setBackgroundResource", look.background(data.getInt("wi_alpha_$id", 255)))
        }
        val size: Bundle? = manager.getAppWidgetOptions(id)
        val w = size?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) ?: 0
        val h = size?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        paint(context, views, data, look, coming(data), if (w > 0) w else 320, if (h > 0) h else 150)
        views.setOnClickPendingIntent(R.id.widget_root, openApp(context))
        manager.updateAppWidget(id, views)
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        super.onAppWidgetOptionsChanged(context, manager, id, options)
        renderOne(context, manager, id, WidgetTick.data(context)) // a new size
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        super.onDeleted(context, ids)
        val edit = WidgetTick.data(context).edit()
        for (id in ids) edit.remove("wi_theme_$id").remove("wi_alpha_$id")
        edit.apply()
    }

    private fun coming(data: SharedPreferences): Coming? {
        val days = plan(data)
        val (day, i) = nextSlot(data) ?: return null
        val before = if (i == 0) {
            days.getOrNull(days.indexOf(day) - 1)?.epochs?.lastOrNull() ?: (day.epochs.last() - DAY)
        } else {
            day.epochs[if (i == 2) 0 else i - 1]
        }
        val date = try {
            LocalDate.parse(day.date)
        } catch (_: Exception) {
            today(data)
        }
        return Coming(
            i, name(data, i, date), day.times[i], day.epochs[i], before,
            day.times, day.epochs, date, date == today(data),
        )
    }

    protected fun name(data: SharedPreferences, i: Int, date: LocalDate?) = nameOn(data, i, date?.toString())

    private fun isFriday(date: LocalDate?) = date?.dayOfWeek == DayOfWeek.FRIDAY
    private fun arabic(slot: Int, date: LocalDate?) = if (slot == 2 && isFriday(date)) "الجمعة" else ARABIC[slot]
    protected fun city(data: SharedPreferences) = data.getString("wi_city", "") ?: ""

    protected fun text(v: RemoteViews, id: Int, text: String, color: Int) {
        v.setTextViewText(id, text)
        v.setTextColor(id, color)
    }

    /** "2:53:44", counted down by the launcher. */
    protected fun countdown(v: RemoteViews, next: Coming?, color: Int) = countdown(v, next?.at, color)

    protected fun countdown(v: RemoteViews, at: Long?, color: Int) {
        v.setTextColor(R.id.lw_left, color)
        if (at == null) {
            v.setChronometer(R.id.lw_left, SystemClock.elapsedRealtime(), null, false)
            v.setTextViewText(R.id.lw_left, "—")
            return
        }
        v.setChronometerCountDown(R.id.lw_left, true)
        v.setChronometer(
            R.id.lw_left,
            SystemClock.elapsedRealtime() + at - System.currentTimeMillis(),
            null,
            true,
        )
    }

    /** "Zuhr [calligraphy] 13:09" as one picture that always fits its row. */
    protected fun title(c: Context, v: RemoteViews, next: Coming?, text: Int, accent: Int) {
        if (next == null) return
        v.setImageViewBitmap(
            R.id.lw_title,
            words(c, listOf(Word(next.name, 17f, text), Word(arabic(next.index, next.date), 27f, accent, true), Word(next.time, 17f, text)), 9f),
        )
        v.setContentDescription(R.id.lw_title, "${next.name} ${next.time}")
    }

    protected fun calligraphy(c: Context, v: RemoteViews, id: Int, slot: Int, date: LocalDate?, color: Int) =
        script(c, v, id, arabic(slot, date), 32f, color)

    protected fun script(c: Context, v: RemoteViews, id: Int, text: String, size: Float, color: Int) {
        v.setImageViewBitmap(id, words(c, listOf(Word(text, size, color, true)), 0f))
    }

    private class Word(val text: String, val size: Float, val color: Int, val arabic: Boolean = false)

    /** Words in one line, each centered by its own ink. */
    private fun words(c: Context, words: List<Word>, gap: Float): Bitmap {
        val d = c.resources.displayMetrics.density
        val paints = words.map {
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = it.color
                textSize = it.size * d
                typeface = if (it.arabic) thuluth(c) else BOLD
            }
        }
        val ink = words.mapIndexed { i, w -> Rect().also { paints[i].getTextBounds(w.text, 0, w.text.length, it) } }
        val pad = 2 * d
        val width = ink.sumOf { it.width() } + gap * d * (words.size - 1) + pad * 2
        val height = ink.maxOf { it.height() } + pad * 2
        val bmp = Bitmap.createBitmap(max(1, width.roundToInt()), max(1, height.roundToInt()), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        var x = pad
        for (i in words.indices) {
            canvas.drawText(words[i].text, x - ink[i].left, height / 2 - ink[i].exactCenterY(), paints[i])
            x += ink[i].width() + gap * d
        }
        return bmp
    }

    companion object {
        private const val DAY = 24L * 60 * 60 * 1000
        private val BOLD: Typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
        private val ARABIC = arrayOf("الفجر", "الشروق", "الظهر", "العصر", "المغرب", "العشاء")

        /** The five prayers among the six times of a day. */
        @JvmStatic
        protected val PRAYERS = intArrayOf(0, 2, 3, 4, 5)

        private var font: Typeface? = null

        private fun thuluth(c: Context): Typeface = font ?: try {
            Typeface.createFromAsset(c.assets, "flutter_assets/assets/fonts/ArefRuqaa-Bold.ttf").also { font = it }
        } catch (_: Exception) {
            Typeface.DEFAULT_BOLD
        }
    }
}

// ── COMPACT ────────────────────────────────────────────────────────────

/** 2×2: name, calligraphy, time, a line, the countdown, the city. */
class CountWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_count
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        title(c, v, next, look.text, look.accent)
        v.setInt(R.id.lw_line, "setBackgroundColor", look.line)
        countdown(v, next, look.accent)
        text(v, R.id.wi_city, city(d), look.muted)
    }
}

/** 2×2: the countdown inside a ring that fills up until the prayer. */
class RingWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_ring
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        val done = if (next == null) 0f else {
            ((System.currentTimeMillis() - next.from).toFloat() / max(1L, next.at - next.from)).coerceIn(0f, 1f)
        }
        v.setImageViewBitmap(R.id.lw_ring, ring(look, done))
        if (next != null) {
            calligraphy(c, v, R.id.lw_arabic, next.index, next.date, look.accent)
            text(v, R.id.lw_label, "${next.name} · ${next.time}", look.muted)
        }
        countdown(v, next, look.text)
    }

    private fun ring(look: LiveLook, done: Float): Bitmap {
        val size = 420f
        val bmp = Bitmap.createBitmap(size.toInt(), size.toInt(), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 17f
            strokeCap = Paint.Cap.ROUND
            color = look.line
        }
        val box = RectF(12f, 12f, size - 12f, size - 12f)
        canvas.drawOval(box, p)
        p.color = look.accent
        canvas.drawArc(box, -90f, max(2f, 360f * done), false, p)
        return bmp
    }
}

/** 4×1: everything in one line. */
class StripWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_strip
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        if (next != null) calligraphy(c, v, R.id.lw_arabic, next.index, next.date, look.accent)
        text(v, R.id.lw_name, next?.name ?: "KIRAA", look.text)
        text(v, R.id.wi_city, city(d), look.muted)
        text(v, R.id.lw_time, next?.time ?: "", look.text)
        countdown(v, next, look.accent)
    }
}

/** 2×1: the smallest one. */
class MiniWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_mini
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        if (next != null) calligraphy(c, v, R.id.lw_arabic, next.index, next.date, look.accent)
        // Squeezed, the calligraphy names the prayer and the time stays whole.
        text(v, R.id.lw_label, if (next == null) "" else if (w < 125) next.time else "${next.name} · ${next.time}", look.muted)
        countdown(v, next, look.text)
    }
}

/** 2×2: one of the 99 names, a new one every day. */
class NamesWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_names
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        val names = (d.getString("wi_names", "") ?: "").split("\n").filter { it.isNotEmpty() }
        if (names.isEmpty()) return
        val (arabic, sound, meaning) = names[Math.floorMod(today(d).toEpochDay(), names.size.toLong()).toInt()].split("|")
        text(v, R.id.lw_label, d.getString("wi_names_label", "") ?: "", look.muted)
        script(c, v, R.id.lw_arabic, arabic, 44f, look.accent)
        text(v, R.id.lw_name, sound, look.text)
        text(v, R.id.lw_time, meaning, look.muted)
    }
}

// ── MEDIUM ─────────────────────────────────────────────────────────────

/** 4×2: the mosque of the app under the sky of the hour. */
class SkyWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_sky
    override val themed: Boolean get() = false

    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        val white = Color.WHITE
        title(c, v, next, white, 0xFFF6DDA8.toInt())
        countdown(v, next, white)
        text(v, R.id.wi_city, "${city(d)} · ${gregLabel(d)}", white)
        val date = today(d).toString()
        val day = plan(d).firstOrNull { it.date == date }
        v.setImageViewBitmap(R.id.lw_sky, sky(c, d.getString("wi_mosque", null) ?: "lake", day?.epochs, w, h))
    }

    private fun sky(c: Context, art: String, epochs: List<Long>?, wDp: Int, hDp: Int): Bitmap {
        val scale = min(c.resources.displayMetrics.density, 1100f / wDp)
        val w = max(1f, wDp * scale)
        val h = max(1f, hDp * scale)
        val now = System.currentTimeMillis()
        val rise = epochs?.getOrNull(1) ?: 0L
        val set = epochs?.getOrNull(4) ?: 0L
        val near = 40L * 60 * 1000
        val twilight = epochs != null && (abs(now - rise) < near || abs(now - set) < near)
        val day = epochs == null || now in rise until set
        val colors = when {
            twilight -> intArrayOf(0xFF1D3357.toInt(), 0xFF8A5A78.toInt(), 0xFFF0A868.toInt())
            day -> intArrayOf(0xFF1C5F80.toInt(), 0xFF5FA0AE.toInt(), 0xFFEBC48C.toInt())
            else -> intArrayOf(0xFF040E1E.toInt(), 0xFF0C2440.toInt(), 0xFF1D4560.toInt())
        }
        val bmp = Bitmap.createBitmap(w.roundToInt(), h.roundToInt(), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        canvas.clipPath(Path().apply { addRoundRect(RectF(0f, 0f, w, h), 22 * scale, 22 * scale, Path.Direction.CW) })
        val p = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        p.shader = LinearGradient(0f, 0f, 0f, h, colors, floatArrayOf(0f, .6f, 1f), Shader.TileMode.CLAMP)
        canvas.drawRect(0f, 0f, w, h, p)
        p.shader = null
        if (!day && !twilight) {
            p.color = Color.WHITE
            for (i in 0 until 38) { // always the same stars
                p.alpha = 90 + i * 53 % 150
                canvas.drawCircle((i * 97 % 101) / 101f * w, (i * 61 % 83) / 83f * h * .7f, (.5f + i % 3 * .3f) * scale, p)
            }
            p.alpha = 255
        }
        val name = "flutter_assets/assets/images/mosque_${art}_${if (day) "day" else "night"}.webp"
        val mosque = try {
            c.assets.open(name).use { BitmapFactory.decodeStream(it, null, BitmapFactory.Options().apply { inSampleSize = 2 }) }
        } catch (_: Exception) {
            null
        }
        if (mosque != null) {
            val mh = min(h * 1.02f, w * .56f)
            val mw = mh * mosque.width / mosque.height
            canvas.drawBitmap(mosque, null, RectF(w - mw + 6 * scale, h - mh + 5 * scale, w + 6 * scale, h + 5 * scale), p)
        }
        p.shader = LinearGradient(
            0f, 0f, w, 0f,
            intArrayOf(0xB8041C28.toInt(), 0x8C041C28.toInt(), 0x00041C28),
            floatArrayOf(0f, .48f, .74f), Shader.TileMode.CLAMP,
        )
        canvas.drawRect(0f, 0f, w, h, p)
        return bmp
    }
}

/** 4×2: the countdown on the left, all five prayers on the right. */
class DayWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_day
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        title(c, v, next, look.text, look.accent)
        v.setInt(R.id.lw_line, "setBackgroundColor", look.line)
        v.setInt(R.id.lw_divider, "setBackgroundColor", look.line)
        countdown(v, next, look.accent)
        text(v, R.id.wi_city, city(d), look.muted)
        PRAYERS.forEachIndexed { row, slot ->
            val on = next?.index == slot
            text(v, NAMES[row], name(d, slot, next?.date), if (on) look.onAccent else look.text)
            text(v, TIMES[row], next?.times?.getOrNull(slot) ?: "—", if (on) look.onAccent else look.muted)
            v.setInt(ROWS[row], "setBackgroundResource", if (on) look.cell else 0)
        }
    }

    private companion object {
        val ROWS = intArrayOf(R.id.lw_cell_0, R.id.lw_cell_1, R.id.lw_cell_2, R.id.lw_cell_3, R.id.lw_cell_4)
        val NAMES = intArrayOf(R.id.lw_name_0, R.id.lw_name_1, R.id.lw_name_2, R.id.lw_name_3, R.id.lw_name_4)
        val TIMES = intArrayOf(R.id.lw_time_0, R.id.lw_time_1, R.id.lw_time_2, R.id.lw_time_3, R.id.lw_time_4)
    }
}

/** 4×2: the way of the sun over the prayers of the day. */
class ArcWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_arc
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        title(c, v, next, look.text, look.accent)
        countdown(v, next, look.accent)
        text(v, R.id.wi_city, city(d), look.muted)
        if (next != null) v.setImageViewBitmap(R.id.lw_arc, arc(c, look, next, w - 32f, max(40f, h - 82f)))
    }

    private fun arc(c: Context, look: LiveLook, next: Coming, wDp: Float, hDp: Float): Bitmap {
        val s = min(c.resources.displayMetrics.density, 1000f / wDp)
        val bmp = Bitmap.createBitmap(max(1, (wDp * s).roundToInt()), max(1, (hDp * s).roundToInt()), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        canvas.scale(s, s)
        val first = next.epochs[0]
        val span = max(1L, next.epochs[5] - first).toFloat()
        fun x(t: Float) = 14 + (wDp - 28) * t
        fun y(t: Float) = hDp - 9 - (hDp - 24) * sin(PI * t).toFloat()
        val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2.5f
            color = look.line
        }
        canvas.drawPath(Path().apply {
            moveTo(x(0f), y(0f))
            for (i in 1..60) lineTo(x(i / 60f), y(i / 60f))
        }, p)
        for (slot in PRAYERS) {
            val t = (next.epochs[slot] - first) / span
            val on = slot == next.index
            p.style = Paint.Style.FILL
            p.color = if (on || (next.isToday && next.epochs[slot] < System.currentTimeMillis())) look.accent else look.muted
            canvas.drawCircle(x(t), y(t), if (on) 6.5f else 4.5f, p)
            if (on) {
                p.style = Paint.Style.STROKE
                p.strokeWidth = 1.5f
                canvas.drawCircle(x(t), y(t), 10f, p)
            }
        }
        val now = System.currentTimeMillis()
        val t = (now - first) / span
        if (next.isToday && t in 0f..1f) {
            val sun = now in next.epochs[1] until next.epochs[4]
            p.style = Paint.Style.FILL
            p.color = if (sun) 0xFFF5B942.toInt() else 0xFFB9C9D6.toInt()
            p.alpha = 70
            canvas.drawCircle(x(t), y(t), 14f, p)
            p.alpha = 255
            canvas.drawCircle(x(t), y(t), 8f, p)
        }
        return bmp
    }
}

/** 4×2: all five prayers in calligraphy, the coming one on gold. */
class FiveWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_five
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        text(v, R.id.wi_city, "${city(d)} · ${gregLabel(d, next?.date ?: today(d))}", look.muted)
        countdown(v, next, look.accent)
        PRAYERS.forEachIndexed { i, slot ->
            val on = next?.index == slot
            calligraphy(c, v, ARABICS[i], slot, next?.date, if (on) look.onAccent else look.accent)
            text(v, NAMES[i], name(d, slot, next?.date), if (on) look.onAccent else look.text)
            text(v, TIMES[i], next?.times?.getOrNull(slot) ?: "—", if (on) look.onAccent else look.muted)
            v.setInt(CELLS[i], "setBackgroundResource", if (on) look.cell else 0)
        }
    }

    private companion object {
        val CELLS = intArrayOf(R.id.lw_cell_0, R.id.lw_cell_1, R.id.lw_cell_2, R.id.lw_cell_3, R.id.lw_cell_4)
        val ARABICS = intArrayOf(R.id.lw_arabic_0, R.id.lw_arabic_1, R.id.lw_arabic_2, R.id.lw_arabic_3, R.id.lw_arabic_4)
        val NAMES = intArrayOf(R.id.lw_name_0, R.id.lw_name_1, R.id.lw_name_2, R.id.lw_name_3, R.id.lw_name_4)
        val TIMES = intArrayOf(R.id.lw_time_0, R.id.lw_time_1, R.id.lw_time_2, R.id.lw_time_3, R.id.lw_time_4)
    }
}

/** 4×2: the time until iftar or the end of suhoor; the days until Ramadan. */
class RamadanWidget : LiveWidget() {
    override val layoutRes: Int get() = R.layout.widget_ramadan
    override fun paint(c: Context, v: RemoteViews, d: SharedPreferences, look: LiveLook, next: Coming?, w: Int, h: Int) {
        // First epoch day, length; then the words of the app's language.
        val month = (d.getString("wi_ramadan", "") ?: "").split("|").mapNotNull { it.toLongOrNull() }
        val words = (d.getString("wi_ramadan_words", "") ?: "").split("|")
        if (month.size < 2 || words.size < 6) return
        val today = today(d)
        val number = today.toEpochDay() - month[0] + 1 // 1 is the first day
        val days = plan(d)
        val i = days.indexOfFirst { it.date == today.toString() }
        val day = days.getOrNull(i)
        val now = System.currentTimeMillis()
        val running = number in 1..month[1]
        val target = when {
            !running || day == null -> null
            day.epochs[0] > now -> day.epochs[0] to words[2]
            day.epochs[4] > now -> day.epochs[4] to words[1]
            number < month[1] -> days.getOrNull(i + 1)?.let { it.epochs[0] to words[2] }
            else -> null
        }
        script(c, v, R.id.lw_arabic, "رمضان", 32f, look.accent)
        v.setInt(R.id.lw_line, "setBackgroundColor", look.line)
        v.setViewVisibility(R.id.lw_left, if (running) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.lw_name, if (running) View.GONE else View.VISIBLE)
        if (running) {
            val name = words[5].replace("{n}", "$number")
            text(v, R.id.lw_label, if (target == null) name else "$name · ${target.second}", look.muted)
            countdown(v, target?.first, look.accent)
        } else {
            text(v, R.id.lw_label, words[0], look.muted)
            text(v, R.id.lw_name, if (number < 1) "${1 - number}" else "—", look.accent)
        }
        text(v, R.id.lw_name_0, words[3], look.muted)
        text(v, R.id.lw_time_0, day?.times?.getOrNull(0) ?: "—", look.text)
        text(v, R.id.lw_name_1, words[4], look.muted)
        text(v, R.id.lw_time_1, day?.times?.getOrNull(4) ?: "—", look.text)
    }
}
