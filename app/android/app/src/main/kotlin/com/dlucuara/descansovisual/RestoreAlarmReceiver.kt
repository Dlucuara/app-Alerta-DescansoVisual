package com.dlucuara.descansovisual

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Schedules the stored break alarm again: alarms are lost on reboot and app
 * update, and switch between exact and inexact when the permission changes.
 */
class RestoreAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = BreakAlarms.restore(context)
}
