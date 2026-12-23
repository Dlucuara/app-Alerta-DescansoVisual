package com.dlucuara.descansovisual

import android.content.Context
import android.media.AudioAttributes
import android.os.VibrationEffect
import android.os.Vibrator

/**
 * Guided blinking (FR-19): the vibration of each step, to follow it with the
 * eyes closed, and when it was shown (the overlay runs without the app's
 * database). The rule for showing it is in Dart (`BlinkGuide`).
 */
object BlinkCues {
    private const val PREFS = "blink"

    /** Short to close, long to squeeze, two short ones to open. */
    fun vibrate(context: Context, step: String?) {
        val effect = when (step) {
            "close" -> VibrationEffect.createOneShot(120, VibrationEffect.DEFAULT_AMPLITUDE)
            "squeeze" -> VibrationEffect.createOneShot(400, VibrationEffect.DEFAULT_AMPLITUDE)
            "open" -> VibrationEffect.createWaveform(longArrayOf(0, 90, 110, 90), -1)
            else -> return
        }
        val vibrator = context.getSystemService(Vibrator::class.java) ?: return
        // As an alarm: the overlay belongs to an app in the background.
        val alarm = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build()
        @Suppress("DEPRECATION")
        vibrator.vibrate(effect, alarm)
    }

    /** Times it was shown, as Dart wrote them. */
    fun shown(context: Context): String = prefs(context).getString("shown", "") ?: ""

    fun saveShown(context: Context, times: String) =
        prefs(context).edit().putString("shown", times).apply()

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}
