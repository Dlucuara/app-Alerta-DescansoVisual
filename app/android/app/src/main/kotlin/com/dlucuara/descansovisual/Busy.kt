package com.dlucuara.descansovisual

import android.app.NotificationManager
import android.content.Context
import android.media.AudioManager

/**
 * Whether the user should not be interrupted (FR-14): Do Not Disturb is on,
 * or there is a call. Neither needs a permission.
 */
object Busy {
    fun isBusy(context: Context): Boolean = inCall(context) || doNotDisturb(context)

    /** A call, ringing or on: a phone call or an internet one. */
    fun inCall(context: Context): Boolean {
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        return when (audio.mode) {
            AudioManager.MODE_RINGTONE,
            AudioManager.MODE_IN_CALL,
            AudioManager.MODE_IN_COMMUNICATION,
            -> true
            else -> false
        }
    }

    private fun doNotDisturb(context: Context): Boolean {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return when (manager.currentInterruptionFilter) {
            NotificationManager.INTERRUPTION_FILTER_PRIORITY,
            NotificationManager.INTERRUPTION_FILTER_ALARMS,
            NotificationManager.INTERRUPTION_FILTER_NONE,
            -> true
            else -> false
        }
    }
}
