package com.dlucuara.descansovisual

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import android.text.format.DateFormat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONObject
import java.util.Date

/**
 * Break alarms (ADR 0008, ADR 0009):
 * - the next break: one alarm, plus a countdown notification until then.
 *   When it fires, [BreakSession] covers other apps if allowed; otherwise a
 *   notification opens the app;
 * - the end of a break shown by the app itself: a "break over" notice.
 *
 * Dart sends a break plan (see `break_alarms.dart`) with the localized
 * texts. It is kept in shared preferences so the next break can be
 * scheduled again after a reboot, an app update or a change of the
 * exact-alarm permission.
 */
object BreakAlarms {
    const val ACTION_BREAK_END = "com.dlucuara.descansovisual.BREAK_END"
    const val ACTION_SESSION_END = "com.dlucuara.descansovisual.SESSION_END"

    private const val PREFS = "break_alarm"
    private const val PREFS_END = "break_end"

    const val CHANNEL_BREAKS = "breaks"
    const val CHANNEL_COUNTDOWN = "countdown"
    const val CHANNEL_BREAK_END = "break_end"
    const val CHANNEL_ONGOING = "ongoing"

    const val ID_BREAK = 1
    const val ID_BREAK_END = 2
    const val ID_COUNTDOWN = 3
    const val ID_ONGOING = 4

    /** While the user is busy, how often to look again, and how long they
     * must have been free before the break shows. */
    private const val BUSY_CHECK_MS = 15_000L
    private const val BUSY_GRACE_MS = 30_000L

    private const val REQUEST_ALARM = 1
    private const val REQUEST_OPEN = 2
    private const val REQUEST_END = 3
    private const val REQUEST_SESSION_END = 4

    /** Whether alarms can fire at the exact time (Android 12+ asks the user). */
    fun canScheduleExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            alarmManager(context).canScheduleExactAlarms()

    /** Schedules the next break, replacing any, and shows the countdown. */
    fun schedule(context: Context, atMillis: Long, plan: JSONObject) {
        BreakPush.saveTemplate(context, plan)
        prefs(context).edit().clear()
            .putLong("at", atMillis)
            .putString("plan", plan.toString())
            .commit()
        setAlarm(context, atMillis, alarmIntent(context))
        showCountdown(context)
    }

    /** Cancels the next break and removes its notifications. */
    fun cancel(context: Context) {
        prefs(context).edit().clear().apply()
        alarmManager(context).cancel(alarmIntent(context))
        val notifications = NotificationManagerCompat.from(context)
        notifications.cancel(ID_BREAK)
        notifications.cancel(ID_COUNTDOWN)
    }

    /** Schedules the stored next break again, if any (after boot or update). */
    fun restore(context: Context) {
        val at = prefs(context).getLong("at", 0L)
        if (at > 0L) {
            setAlarm(context, at, alarmIntent(context))
            showCountdown(context)
        }
        BreakSession.restore(context)
    }

    /**
     * The next-break alarm fired: cover other apps when allowed, otherwise
     * remind with a notification that opens the app. While the user is busy
     * the break waits.
     */
    fun fire(context: Context) {
        val prefs = prefs(context)
        val plan = prefs.getString("plan", null)?.let(::JSONObject) ?: return
        val now = System.currentTimeMillis()
        // A break in progress on another device shows for what is left.
        val endsAt = plan.optLong("endsAt", 0L)
        if (endsAt in 1..now) {
            prefs.edit().clear().commit()
            BreakSession.scheduleFollowUp(context, plan, endsAt)
            return
        }
        if (waitWhileBusy(context, plan, now)) return
        if (endsAt > 0L) {
            plan.put("durationMs", endsAt - now)
            plan.remove("endsAt")
        }
        prefs.edit().clear().commit()
        NotificationManagerCompat.from(context).cancel(ID_COUNTDOWN)
        if (BreakSession.start(context, plan)) return
        notifyBreak(context, plan)
    }

    /**
     * Whether the due break of [plan] waits because the user is busy or was
     * until just now; it then looks again soon. The plan stays stored, so it
     * also survives a reboot. The alarm does not wake a sleeping device:
     * there is nobody to show the break to.
     */
    private fun waitWhileBusy(context: Context, plan: JSONObject, now: Long): Boolean {
        if (!plan.optBoolean("waitWhileBusy", true)) return false
        val prefs = prefs(context)
        if (spentAway(context, plan, now)) {
            prefs.edit().clear().commit()
            BreakSession.recordAway(context, plan, now)
            return true
        }
        val busy = Busy.isBusy(context)
        if (busy) prefs.edit().putLong("busyAt", now).commit()
        if (!busy && now - prefs.getLong("busyAt", 0L) !in 0 until BUSY_GRACE_MS) return false
        NotificationManagerCompat.from(context).cancel(ID_COUNTDOWN)
        setAlarm(context, now + BUSY_CHECK_MS, alarmIntent(context), wakeUp = false)
        return true
    }

    /**
     * Whether the user spent the waiting break with the screen off for at
     * least its duration (a night with Do Not Disturb, for example): then it
     * counts as the break. Checks while the phone is awake see the screen
     * off; a phone that slept skipped checks, so a long gap since the last
     * one also means the screen was off. A break joined from another device
     * ([fire]'s `endsAt`) is recorded there, not here.
     */
    private fun spentAway(context: Context, plan: JSONObject, now: Long): Boolean {
        if (plan.optLong("endsAt", 0L) > 0L) return false
        val prefs = prefs(context)
        val lastCheck = prefs.getLong("checkAt", 0L)
        var offSince = prefs.getLong("offSince", 0L)
        if (offSince == 0L && lastCheck > 0L && now - lastCheck > 2 * BUSY_CHECK_MS) {
            offSince = lastCheck
        }
        val power = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        if (!power.isInteractive) {
            if (offSince == 0L) offSince = now
            prefs.edit().putLong("checkAt", now).putLong("offSince", offSince).commit()
            return false
        }
        val away = offSince > 0L && now - offSince >= plan.getLong("durationMs")
        prefs.edit().putLong("checkAt", now).remove("offSince").commit()
        return away
    }

    /** Reminds of a break with a notification that opens the app. */
    fun notifyBreak(context: Context, plan: JSONObject) {
        val texts = plan.getJSONObject("texts")
        val open = openAppIntent(context)
        ensureChannel(context, CHANNEL_BREAKS, texts.getString("channel"), NotificationManager.IMPORTANCE_HIGH)
        notify(
            context,
            ID_BREAK,
            NotificationCompat.Builder(context, CHANNEL_BREAKS)
                .setSmallIcon(R.drawable.ic_stat_eye)
                .setContentTitle(breakTitle(plan))
                .setContentText(texts.getString("body"))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setAutoCancel(true)
                .setContentIntent(open)
                .addAction(0, texts.getString("action"), open)
                .build(),
        )
    }

    /** Schedules the "break over" notice for a break the app shows itself. */
    fun scheduleBreakEnd(context: Context, atMillis: Long, texts: JSONObject) {
        context.getSharedPreferences(PREFS_END, Context.MODE_PRIVATE).edit()
            .putString("texts", texts.toString())
            .apply()
        setAlarm(context, atMillis, endIntent(context))
    }

    fun cancelBreakEnd(context: Context) {
        context.getSharedPreferences(PREFS_END, Context.MODE_PRIVATE).edit().clear().apply()
        alarmManager(context).cancel(endIntent(context))
    }

    /** The break the app shows is over. */
    fun fireBreakEnd(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_END, Context.MODE_PRIVATE)
        val texts = prefs.getString("texts", null)?.let(::JSONObject) ?: return
        prefs.edit().clear().apply()
        notifyBreakOver(context, texts)
    }

    /** "Break over", with sound and vibration, also on the lock screen. */
    fun notifyBreakOver(context: Context, texts: JSONObject) {
        ensureChannel(
            context,
            CHANNEL_BREAK_END,
            texts.getString("breakOverChannel"),
            NotificationManager.IMPORTANCE_HIGH,
        )
        notify(
            context,
            ID_BREAK_END,
            NotificationCompat.Builder(context, CHANNEL_BREAK_END)
                .setSmallIcon(R.drawable.ic_stat_eye)
                .setContentTitle(texts.getString("breakOverTitle"))
                .setContentText(texts.getString("breakOverBody"))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setDefaults(Notification.DEFAULT_ALL)
                .setAutoCancel(true)
                .setContentIntent(openAppIntent(context))
                .build(),
        )
    }

    /** A silent, ongoing notification whose time the system counts down. */
    private fun showCountdown(context: Context) {
        val prefs = prefs(context)
        val at = prefs.getLong("at", 0L)
        val plan = prefs.getString("plan", null)?.let(::JSONObject) ?: return
        if (at <= System.currentTimeMillis()) return
        val texts = plan.getJSONObject("texts")
        val title = texts.getString(
            if (plan.getString("kind") == "active") "nextActive" else "nextMicro",
        )

        ensureChannel(
            context,
            CHANNEL_COUNTDOWN,
            texts.getString("countdownChannel"),
            NotificationManager.IMPORTANCE_LOW,
        )
        notify(
            context,
            ID_COUNTDOWN,
            NotificationCompat.Builder(context, CHANNEL_COUNTDOWN)
                .setSmallIcon(R.drawable.ic_stat_eye)
                .setContentTitle(title)
                .setContentText(formatPattern(context, texts.getString("atTimePattern"), at))
                .setWhen(at)
                .setShowWhen(true)
                .setUsesChronometer(true)
                .setChronometerCountDown(true)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setSilent(true)
                .setCategory(NotificationCompat.CATEGORY_STATUS)
                .setContentIntent(openAppIntent(context))
                .build(),
        )
    }

    /** "Active break" or "20-20-20 break". */
    fun breakTitle(plan: JSONObject): String = plan.getJSONObject("texts").getString(
        if (plan.getString("kind") == "active") "activeTitle" else "microTitle",
    )

    /** Replaces `%s` in [pattern] with [atMillis] as a local time. */
    fun formatPattern(context: Context, pattern: String, atMillis: Long): String =
        pattern.replace("%s", DateFormat.getTimeFormat(context).format(Date(atMillis)))

    fun notify(context: Context, id: Int, notification: Notification) {
        val notifications = NotificationManagerCompat.from(context)
        if (!notifications.areNotificationsEnabled()) return
        try {
            notifications.notify(id, notification)
        } catch (_: SecurityException) {
            // Notification permission revoked in the meantime.
        }
    }

    fun setAlarm(context: Context, atMillis: Long, intent: PendingIntent, wakeUp: Boolean = true) {
        val manager = alarmManager(context)
        val type = if (wakeUp) AlarmManager.RTC_WAKEUP else AlarmManager.RTC
        if (canScheduleExact(context)) {
            manager.setExactAndAllowWhileIdle(type, atMillis, intent)
        } else {
            // May arrive late while the device saves battery.
            manager.setAndAllowWhileIdle(type, atMillis, intent)
        }
    }

    fun cancelAlarm(context: Context, intent: PendingIntent) = alarmManager(context).cancel(intent)

    /** Opening the app shows the break screen when the break is due. */
    fun openAppIntent(context: Context): PendingIntent = PendingIntent.getActivity(
        context,
        REQUEST_OPEN,
        Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun alarmIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        REQUEST_ALARM,
        Intent(context, BreakAlarmReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun endIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        REQUEST_END,
        Intent(context, BreakAlarmReceiver::class.java).setAction(ACTION_BREAK_END),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /** Ends the overlay break even if the process was restarted meanwhile. */
    fun sessionEndIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        REQUEST_SESSION_END,
        Intent(context, BreakAlarmReceiver::class.java).setAction(ACTION_SESSION_END),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /** New channels are public on the lock screen (the user can change it). */
    fun ensureChannel(context: Context, id: String, name: String, importance: Int) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(id) != null) return
        manager.createNotificationChannel(
            NotificationChannel(id, name, importance).apply {
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            },
        )
    }

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun alarmManager(context: Context): AlarmManager =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
}
