package app.kira.kira

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.InsetDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.Window
import android.view.WindowManager
import android.widget.Button
import android.widget.RadioGroup

/**
 * Configuration activity shown by the launcher when a KIRAA widget is
 * added to the home screen (all 15 widgets). Lets the user pick the
 * background transparency — opaque (default), semi-transparent or
 * fully transparent — stores it per widget instance
 * (`wi_alpha_<appWidgetId>` in "HomeWidgetPreferences") and renders
 * the widget immediately so the choice is visible.
 *
 * Cancel → RESULT_CANCELED: the launcher aborts adding the widget.
 */
class WidgetConfigActivity : Activity() {

    public override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // The launcher passes the id of the widget being added.
        val extras = intent?.extras
        val id = extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        // Invalid id (or activity reopened oddly) → abort without adding.
        if (id == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        requestWindowFeature(Window.FEATURE_NO_TITLE)
        setContentView(R.layout.widget_config)
        // A card as wide as the screen at the bottom: the default dialog window
        // is so narrow that some of the choices did not fit.
        window?.apply {
            val margin = (12 * resources.displayMetrics.density).toInt()
            setBackgroundDrawable(InsetDrawable(ColorDrawable(Color.TRANSPARENT), margin))
            setLayout(WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.WRAP_CONTENT)
            setGravity(Gravity.BOTTOM)
        }

        // Default: cancelled — OK must explicitly report success.
        setResult(
            RESULT_CANCELED,
            Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id),
        )

        val group = findViewById<RadioGroup>(R.id.alpha_group)
        // Opened again for a widget already on the screen: show its choice.
        val current = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            .getInt("wi_alpha_$id", 255)
        group.check(
            when {
                current >= 250 -> R.id.rb_opaque
                current >= 140 -> R.id.rb_semi
                else -> R.id.rb_trans
            },
        )
        // The live widgets also have colors; glass has no transparency of its own.
        val prefs = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val themes = findViewById<RadioGroup>(R.id.theme_group)
        val live = (providerOf(id) as? LiveWidget)?.themed == true
        val looks = listOf(
            LiveLook.DARK to R.id.rb_dark,
            LiveLook.LIGHT to R.id.rb_light,
            LiveLook.GOLD to R.id.rb_gold,
            LiveLook.GLASS to R.id.rb_glass,
        )
        fun showAlpha(visible: Boolean) {
            val v = if (visible) View.VISIBLE else View.GONE
            findViewById<View>(R.id.alpha_title).visibility = v
            group.visibility = v
        }
        if (live) {
            val look = LiveLook.of(prefs, id)
            themes.check(looks.first { it.first == look }.second)
            showAlpha(look != LiveLook.GLASS)
            themes.setOnCheckedChangeListener { _, picked -> showAlpha(picked != R.id.rb_glass) }
        } else {
            themes.visibility = View.GONE
            findViewById<View>(R.id.theme_title).visibility = View.GONE
        }

        findViewById<Button>(R.id.btn_cancel).setOnClickListener { finish() }

        findViewById<Button>(R.id.btn_ok).setOnClickListener {
            val alpha = when (group.checkedRadioButtonId) {
                R.id.rb_opaque -> 255
                R.id.rb_semi -> 160
                else -> 80
            }
            prefs.edit().apply {
                putInt("wi_alpha_$id", alpha)
                if (live) putString("wi_theme_$id", looks.first { it.second == themes.checkedRadioButtonId }.first.key)
            }.apply()

            // Render this instance right away with the chosen background,
            // so the user sees the transparency they picked.
            val manager = AppWidgetManager.getInstance(this)
            try {
                providerOf(id)?.renderOne(this, manager, id, prefs)
            } catch (_: Exception) {
                // Launcher may not have the widget fully registered yet —
                // the next onUpdate pass will render it regardless.
            }

            setResult(
                RESULT_OK,
                Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id),
            )
            finish()
        }
    }

    private fun providerOf(id: Int): KiraWidgetProvider? = try {
        AppWidgetManager.getInstance(this).getAppWidgetInfo(id)?.provider?.let {
            Class.forName(it.className).getDeclaredConstructor().newInstance() as? KiraWidgetProvider
        }
    } catch (_: Exception) {
        null
    }
}
