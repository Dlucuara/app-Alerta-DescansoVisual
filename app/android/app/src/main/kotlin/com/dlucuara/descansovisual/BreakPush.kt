package com.dlucuara.descansovisual

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import org.json.JSONException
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

    /**
     * The account signed in on this device, or `null` when signed out. Only
     * pushes that [userId] sent are followed, so a signed-out device, or an
     * account that stored this device's token as its own, cannot drive it.
     *
     * Firebase keeps this device registered only while signed in: without an
     * account the app sends nothing to it.
     */
    fun setAccount(context: Context, userId: String?) {
        if (FirebaseApp.getApps(context).isNotEmpty()) {
            FirebaseMessaging.getInstance().isAutoInitEnabled = userId != null
        }
        val prefs = context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (prefs.getString("account", null) == userId) return
        prefs.edit()
            .putString("account", userId)
            // Change times of another account do not hold back this one's.
            .remove("changedAt")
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

    /**
     * Handles a push from the account [sender] (set by the server from the
     * sender's session); called on a background thread, waits for the work.
     */
    fun handle(context: Context, payload: JSONObject, sender: String?) {
        val done = CountDownLatch(1)
        Handler(Looper.getMainLooper()).post {
            try {
                apply(context.applicationContext, payload, sender)
            } catch (e: JSONException) {
                // Not a payload the app sends: ignore it.
            } finally {
                done.countDown()
            }
        }
        done.await(10, TimeUnit.SECONDS)
    }

    private fun apply(context: Context, payload: JSONObject, sender: String?) {
        // The open app follows changes itself (realtime).
        if (MainActivity.inForeground) return
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        // Only the account signed in here; none when signed out.
        val account = prefs.getString("account", null) ?: return
        if (sender != account) return
        val now = System.currentTimeMillis()
        // The app never sends values outside the limits: drop the whole push.
        if (!isValid(payload, now)) return
        val template = prefs.getString("template", null)?.let(::JSONObject) ?: return
        // Pushes may arrive out of order: keep only the newest change.
        val changedAt = payload.optLong("changedAt", 0L)
        if (changedAt < prefs.getLong("changedAt", 0L)) return
        prefs.edit().putLong("changedAt", changedAt).apply()

        val ongoing = payload.optJSONObject("ongoing")
        if (ongoing != null) {
            val durationMs = ongoing.getLong("durationMs")
            val end = ongoing.getLong("startedAt") + durationMs
            if (end > now) {
                // A break never has more left than its length, also when the
                // sender's clock is ahead of this one.
                val left = minOf(end - now, durationMs)
                val plan = planFrom(template, ongoing).put("durationMs", left)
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

    /**
     * Whether [payload] holds only what the app sends (`push_payload.dart`):
     * known kinds, durations a break can last, follow-ups that do not come
     * back at once, and a change time that is not far in the future (one
     * would make this device drop every later push).
     */
    internal fun isValid(payload: JSONObject, now: Long): Boolean {
        if (!payload.has("changedAt")) return false
        if (payload.optLong("changedAt", Long.MAX_VALUE) > now + BreakLimits.MAX_CLOCK_AHEAD_MS) return false
        if (!payload.isNull("ongoing")) {
            val ongoing = payload.optJSONObject("ongoing") ?: return false
            if (!ongoing.has("startedAt") || !BreakLimits.isBreakWithFollowUp(ongoing)) return false
        }
        if (!payload.isNull("next")) {
            val next = payload.optJSONObject("next") ?: return false
            if (!next.has("at") || !BreakLimits.isBreakWithFollowUp(next)) return false
        }
        return true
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
