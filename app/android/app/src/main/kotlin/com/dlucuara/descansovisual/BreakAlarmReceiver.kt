package com.dlucuara.descansovisual

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Fired by the break alarm. */
class BreakAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = BreakAlarms.fire(context)
}
