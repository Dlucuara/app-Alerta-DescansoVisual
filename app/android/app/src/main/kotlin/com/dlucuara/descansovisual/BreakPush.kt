package com.dlucuara.descansovisual

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import org.json.JSONObject
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Follows a change made on another device, received by push with the app
 * closed or in the background (ADR 0007): shows the break in progress,
 * removes one that ended elsewhere, and schedules the next break.
 *
 * The push carries the breaks computed by the sender, without texts or
 * appearance; those come from the last plan the app gave Android here.
 */
object BreakPush {
    private const val PREFS = "break_push"

    /** Keeps the texts and look of [plan] for breaks that arrive by push. */
    fun saveTemplate(context: Context, plan: JSONObject) {
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString("template", plan.toString())
            .apply()
    }

    /** This device's push token, or `null` without Firebase. */
    fun token(context: Context, callback: (String?) -> Unit) {
        if (FirebaseApp.getApps(context).isEmpty()) {
            callback(null)
            return
        }
        FirebaseMessaging.getInstance().token.addOnCompleteListener { task ->
            callback(if (task.isSuccessful) task.result else null)
        }
    }

    /** Handles a push; called on a background thread, waits for the work. */
    fun handle(context: Context, payload: JSONObject) {
        val done = CountDownLatch(1)
        Handler(Looper.getMainLooper()).post {
            try {
                apply(context.applicationContext, payload)
            } finally {
                done.countDown()
            }
        }
        done.await(10, TimeUnit.SECONDS)
    }

    private fun apply(context: Context, payload: JSONObject) {
        // The open app follows changes itself (realtime).
        if (MainActivity.inForeground) return
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val template = prefs.getString("template", null)?.let(::JSONObject) ?: return
        // Pushes may arrive out of order: keep only the newest change.
        val changedAt = payload.optLong("changedAt", 0L)
        if (changedAt < prefs.getLong("changedAt", 0L)) return
        prefs.edit().putLong("changedAt", changedAt).apply()

        val now = System.currentTimeMillis()
        val ongoing = payload.optJSONObject("ongoing")
        if (ongoing != null) {
            val end = ongoing.getLong("startedAt") + ongoing.getLong("durationMs")
            if (end > now) {
                val plan = planFrom(template, ongoing).put("durationMs", end - now)
                BreakAlarms.cancel(context)
                if (!BreakSession.isRunning(context) &&
                    plan.optBoolean("waitWhileBusy", true) &&
                    Busy.isBusy(context)
                ) {
                    // Busy on this device: the alarm waits and joins the
                    // break for what is left then.
                    BreakAlarms.schedule(context, now, plan.put("endsAt", end))
                    return
                }
                if (!BreakSession.start(context, plan)) BreakAlarms.notifyBreak(context, plan)
                return
            }
        }
        // No break in progress on the other devices: one showing here ended
        // there. The device that ended it recorded it.
        if (BreakSession.isRunning(context)) BreakSession.finish(context, null)

        val next = payload.optJSONObject("next")
        if (next == null) {
            BreakAlarms.cancel(context)
        } else {
            BreakAlarms.schedule(context, next.getLong("at"), planFrom(template, next))
        }
    }

    /** [template] with the kind, duration and follow-up of [breakInfo]. */
    private fun planFrom(template: JSONObject, breakInfo: JSONObject): JSONObject {
        val plan = JSONObject(template.toString())
            .put("kind", breakInfo.getString("kind"))
            .put("durationMs", breakInfo.getLong("durationMs"))
        plan.remove("endsAt")
        val followUp = breakInfo.optJSONObject("followUp")
        if (followUp != null) plan.put("followUp", followUp) else plan.remove("followUp")
        return plan
    }
}
