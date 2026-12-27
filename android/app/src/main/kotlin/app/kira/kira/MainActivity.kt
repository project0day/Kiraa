package app.kira.kira

import android.graphics.Color
import android.os.Build
import android.os.Bundle
import com.ryanheise.audioservice.AudioServiceActivity

/** Shares its engine with the media service, so that audio outlives it. */
class MainActivity : AudioServiceActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        clearNavigationBar()
    }

    override fun onPostResume() {
        super.onPostResume()
        clearNavigationBar()
    }

    /** Otherwise Android lays its own dark veil under the buttons. */
    @Suppress("DEPRECATION")
    private fun clearNavigationBar() {
        window.navigationBarColor = Color.TRANSPARENT
        if (Build.VERSION.SDK_INT >= 29) window.isNavigationBarContrastEnforced = false
    }
}
