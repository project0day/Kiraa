package app.kira.kira

import android.graphics.Color

// ══════════════════════════════════════════════════════════════════════
// KIRAA home-screen widgets (v1.4.0) — 5 families × 3 themes.
// Background transparency (opaque / semi / transparent) is picked in
// WidgetConfigActivity when the widget is added; each instance stores
// its own `wi_alpha_<id>`.
// ══════════════════════════════════════════════════════════════════════

// ── NEXT PRAYER (2×2) ───────────────────────────────────────────────────

/** 2x2 "Next prayer" — dark frosted theme. */
class NextDarkWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.NEXT
    override val layoutRes: Int get() = R.layout.widget_next
    override val bgOpaque: Int get() = R.drawable.widget_bg_dark
    override val bgSemi: Int get() = R.drawable.widget_bg_dark_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_dark_trans
}

/** 2x2 "Next prayer" — light ivory theme. */
class NextLightWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.NEXT
    override val layoutRes: Int get() = R.layout.widget_next
    override val bgOpaque: Int get() = R.drawable.widget_bg_light
    override val bgSemi: Int get() = R.drawable.widget_bg_light_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_light_trans
    override val textColor: Int get() = Color.parseColor("#1B2A33")
    override val accentColor: Int get() = Color.parseColor("#8F6A2A")
    override val mutedColor: Int get() = Color.parseColor("#5C6B73")
}

/** 2x2 "Next prayer" — gold theme. */
class NextGoldWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.NEXT
    override val layoutRes: Int get() = R.layout.widget_next
    override val bgOpaque: Int get() = R.drawable.widget_bg_gold
    override val bgSemi: Int get() = R.drawable.widget_bg_gold_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_gold_trans
    override val mutedColor: Int get() = Color.parseColor("#E8CE9A")
}

// ── PRAYER TIMES (4×3) ─────────────────────────────────────────────────

/** 4x3 "Prayer times" — dark frosted theme. */
class ScheduleDarkWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.SCHEDULE
    override val layoutRes: Int get() = R.layout.widget_schedule
    override val bgOpaque: Int get() = R.drawable.widget_bg_dark
    override val bgSemi: Int get() = R.drawable.widget_bg_dark_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_dark_trans
}

/** 4x3 "Prayer times" — light ivory theme. */
class ScheduleLightWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.SCHEDULE
    override val layoutRes: Int get() = R.layout.widget_schedule
    override val bgOpaque: Int get() = R.drawable.widget_bg_light
    override val bgSemi: Int get() = R.drawable.widget_bg_light_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_light_trans
    override val textColor: Int get() = Color.parseColor("#1B2A33")
    override val accentColor: Int get() = Color.parseColor("#8F6A2A")
    override val mutedColor: Int get() = Color.parseColor("#5C6B73")
}

/** 4x3 "Prayer times" — gold theme. */
class ScheduleGoldWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.SCHEDULE
    override val layoutRes: Int get() = R.layout.widget_schedule
    override val bgOpaque: Int get() = R.drawable.widget_bg_gold
    override val bgSemi: Int get() = R.drawable.widget_bg_gold_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_gold_trans
    override val mutedColor: Int get() = Color.parseColor("#E8CE9A")
}

// ── DATE — GREGORIAN + HIJRI (2×2) ─────────────────────────────────────

/** 2x2 "Date" — dark frosted theme. */
class DateDarkWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.DATE
    override val layoutRes: Int get() = R.layout.widget_date
    override val bgOpaque: Int get() = R.drawable.widget_bg_dark
    override val bgSemi: Int get() = R.drawable.widget_bg_dark_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_dark_trans
}

/** 2x2 "Date" — light ivory theme. */
class DateLightWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.DATE
    override val layoutRes: Int get() = R.layout.widget_date
    override val bgOpaque: Int get() = R.drawable.widget_bg_light
    override val bgSemi: Int get() = R.drawable.widget_bg_light_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_light_trans
    override val textColor: Int get() = Color.parseColor("#1B2A33")
    override val accentColor: Int get() = Color.parseColor("#8F6A2A")
    override val mutedColor: Int get() = Color.parseColor("#5C6B73")
}

/** 2x2 "Date" — gold theme. */
class DateGoldWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.DATE
    override val layoutRes: Int get() = R.layout.widget_date
    override val bgOpaque: Int get() = R.drawable.widget_bg_gold
    override val bgSemi: Int get() = R.drawable.widget_bg_gold_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_gold_trans
    override val mutedColor: Int get() = Color.parseColor("#E8CE9A")
}

// ── QIBLA (2×2) ────────────────────────────────────────────────────────

/** 2x2 "Qibla" — dark frosted theme. */
class QiblaDarkWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.QIBLA
    override val layoutRes: Int get() = R.layout.widget_qibla
    override val bgOpaque: Int get() = R.drawable.widget_bg_dark
    override val bgSemi: Int get() = R.drawable.widget_bg_dark_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_dark_trans
}

/** 2x2 "Qibla" — light ivory theme. */
class QiblaLightWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.QIBLA
    override val layoutRes: Int get() = R.layout.widget_qibla
    override val bgOpaque: Int get() = R.drawable.widget_bg_light
    override val bgSemi: Int get() = R.drawable.widget_bg_light_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_light_trans
    override val textColor: Int get() = Color.parseColor("#1B2A33")
    override val accentColor: Int get() = Color.parseColor("#8F6A2A")
    override val mutedColor: Int get() = Color.parseColor("#5C6B73")
}

/** 2x2 "Qibla" — gold theme. */
class QiblaGoldWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.QIBLA
    override val layoutRes: Int get() = R.layout.widget_qibla
    override val bgOpaque: Int get() = R.drawable.widget_bg_gold
    override val bgSemi: Int get() = R.drawable.widget_bg_gold_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_gold_trans
    override val mutedColor: Int get() = Color.parseColor("#E8CE9A")
}

// ── VERSE OF THE DAY (4×2) ──────────────────────────────────────────────

/** 4x2 "Verse of the day" — dark frosted theme. */
class QuoteDarkWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.QUOTE
    override val layoutRes: Int get() = R.layout.widget_quote
    override val bgOpaque: Int get() = R.drawable.widget_bg_dark
    override val bgSemi: Int get() = R.drawable.widget_bg_dark_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_dark_trans
}

/** 4x2 "Verse of the day" — light ivory theme. */
class QuoteLightWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.QUOTE
    override val layoutRes: Int get() = R.layout.widget_quote
    override val bgOpaque: Int get() = R.drawable.widget_bg_light
    override val bgSemi: Int get() = R.drawable.widget_bg_light_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_light_trans
    override val textColor: Int get() = Color.parseColor("#1B2A33")
    override val accentColor: Int get() = Color.parseColor("#8F6A2A")
    override val mutedColor: Int get() = Color.parseColor("#5C6B73")
}

/** 4x2 "Verse of the day" — gold theme. */
class QuoteGoldWidget : KiraWidgetProvider() {
    override val kind: WidgetKind get() = WidgetKind.QUOTE
    override val layoutRes: Int get() = R.layout.widget_quote
    override val bgOpaque: Int get() = R.drawable.widget_bg_gold
    override val bgSemi: Int get() = R.drawable.widget_bg_gold_semi
    override val bgTrans: Int get() = R.drawable.widget_bg_gold_trans
    override val mutedColor: Int get() = Color.parseColor("#E8CE9A")
}
