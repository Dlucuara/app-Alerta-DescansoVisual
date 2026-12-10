package com.dlucuara.descansovisual

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Fired by the next-break alarm and by the break-end alarm. */
class BreakAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == BreakAlarms.ACTION_BREAK_END) {
            BreakAlarms.fireBreakEnd(context)
        } else {
            BreakAlarms.fire(context)
        }
    }
}
