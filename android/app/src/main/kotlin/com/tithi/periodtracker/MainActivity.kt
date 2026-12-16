package com.tithi.periodtracker

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * A FragmentActivity so the fingerprint prompt (local_auth) can show.
 *
 * The "tithi/privacy" channel lets Dart:
 * - hide the app's content in the recent-apps screen, and
 * - switch the launcher between the normal and the discreet icon, and
 * - read whether battery saver is on (Tithi then reduces animation).
 *
 * The recent-apps choice is also saved here, so it applies from the very
 * first frame of the next start, before Dart has loaded the settings.
 */
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applyHideInRecents(prefs().getBoolean(KEY_HIDE, true))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setHideInRecents" -> {
                        val hide = call.arguments as Boolean
                        prefs().edit().putBoolean(KEY_HIDE, hide).apply()
                        applyHideInRecents(hide)
                        result.success(null)
                    }
                    "setDiscreetIcon" -> {
                        setDiscreetIcon(call.arguments as Boolean)
                        result.success(null)
                    }
                    "isDiscreetIcon" -> result.success(isDiscreetIcon())
                    "isPowerSaveMode" -> {
                        val power = getSystemService(POWER_SERVICE) as PowerManager
                        result.success(power.isPowerSaveMode)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun prefs() = getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /**
     * Android 13+ can blank the recent-apps preview on its own, which still
     * allows screenshots. Older versions need FLAG_SECURE, which also blocks
     * screenshots and screen recording.
     */
    private fun applyHideInRecents(hide: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(!hide)
        } else if (hide) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    /** Enables one launcher alias and disables the other, without killing the app. */
    private fun setDiscreetIcon(discreet: Boolean) {
        val pm = packageManager
        fun set(alias: String, on: Boolean) = pm.setComponentEnabledSetting(
            ComponentName(this, "$packageName$alias"),
            if (on) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP,
        )
        // Enable the new one first, so there is never a moment with no icon.
        if (discreet) {
            set(ALIAS_DISCREET, true)
            set(ALIAS_DEFAULT, false)
        } else {
            set(ALIAS_DEFAULT, true)
            set(ALIAS_DISCREET, false)
        }
    }

    private fun isDiscreetIcon(): Boolean =
        packageManager.getComponentEnabledSetting(
            ComponentName(this, "$packageName$ALIAS_DISCREET"),
        ) == PackageManager.COMPONENT_ENABLED_STATE_ENABLED

    companion object {
        private const val CHANNEL = "tithi/privacy"
        private const val PREFS = "tithi_privacy"
        private const val KEY_HIDE = "hide_in_recents"
        private const val ALIAS_DEFAULT = ".LauncherDefault"
        private const val ALIAS_DISCREET = ".LauncherDiscreet"
    }
}
