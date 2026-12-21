package com.dlucuara.descansovisual

import org.json.JSONObject

/**
 * The values a break plan may hold when it comes from a push or from a
 * follow-up stored with an earlier break. The app never sends others; a
 * plan outside them is dropped, so a crafted push cannot show an overlay
 * without an exit, longer than any break, or again right after it ends.
 *
 * Keep in step with `BreakSettings` in Dart.
 */
object BreakLimits {
    private val KINDS = setOf("active", "micro")

    /** `BreakSettings.maxActiveDuration`; the micro break is 20 s. */
    const val MAX_DURATION_MS = 15 * 60_000L

    /**
     * A follow-up repeats only after an active break with micro breaks off,
     * so its delay is the active interval: at least
     * `BreakSettings.minActiveInterval`.
     */
    const val MIN_REPEAT_DELAY_MS = 30 * 60_000L

    /** A follow-up further away than this is not one the app computes. */
    const val MAX_DELAY_MS = 30 * 24 * 60 * 60_000L

    /** How far ahead of this device's clock a change time may be. */
    const val MAX_CLOCK_AHEAD_MS = 24 * 60 * 60_000L

    /** Whether [info] has a known `kind` and a `durationMs` a break can last. */
    fun isBreak(info: JSONObject): Boolean =
        info.optString("kind") in KINDS &&
            info.has("durationMs") &&
            info.optLong("durationMs", 0L) in 1..MAX_DURATION_MS

    /** Whether [info] is a valid break whose follow-up, if any, is valid too. */
    fun isBreakWithFollowUp(info: JSONObject): Boolean {
        if (!isBreak(info)) return false
        // Absent or JSON null: no follow-up.
        if (info.isNull("followUp")) return true
        val followUp = info.optJSONObject("followUp") ?: return false
        return isFollowUp(followUp)
    }

    /** Whether [followUp] is a break the app could have scheduled after another. */
    fun isFollowUp(followUp: JSONObject): Boolean {
        if (!isBreak(followUp) || !followUp.has("delayMs")) return false
        val repeat = followUp.opt("repeat") as? Boolean ?: return false
        val delay = followUp.optLong("delayMs", -1L)
        val min = if (repeat) MIN_REPEAT_DELAY_MS else 0L
        return delay in min..MAX_DELAY_MS
    }
}
