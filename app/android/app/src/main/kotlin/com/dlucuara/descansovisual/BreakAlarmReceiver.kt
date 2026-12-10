package com.dlucuara.descansovisual

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Fired by the next-break alarm and by the break-end alarms. */
class BreakAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            BreakAlarms.ACTION_BREAK_END -> BreakAlarms.fireBreakEnd(context)
            BreakAlarms.ACTION_SESSION_END -> BreakSession.finish(context, "completed")
            else -> BreakAlarms.fire(context)
        }
    }
}
