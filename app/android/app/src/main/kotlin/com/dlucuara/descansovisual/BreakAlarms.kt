package com.dlucuara.descansovisual

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * Break alarms (ADR 0008):
 * - the next break: one alarm, plus a countdown notification until then;
 * - the end of a running break: a "break over" notification that sounds.
 *
 * Dart sends the times and the localized texts. They are kept in shared
 * preferences so the next break can be scheduled again after a reboot, an
 * app update or a change of the exact-alarm permission.
 */
object BreakAlarms {
    const val ACTION_BREAK_END = "com.dlucuara.descansovisual.BREAK_END"

    private const val PREFS = "break_alarm"
    private const val PREFS_END = "break_end"

    private const val CHANNEL_BREAKS = "breaks"
    private const val CHANNEL_COUNTDOWN = "countdown"
    private const val CHANNEL_BREAK_END = "break_end"

    private const val ID_BREAK = 1
    private const val ID_BREAK_END = 2
    private const val ID_COUNTDOWN = 3

    private const val REQUEST_ALARM = 1
    private const val REQUEST_OPEN = 2
    private const val REQUEST_END = 3

    /** Whether alarms can fire at the exact time (Android 12+ asks the user). */
    fun canScheduleExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            alarmManager(context).canScheduleExactAlarms()

    /** Schedules the next break, replacing any, and shows the countdown. */
    fun schedule(context: Context, atMillis: Long, texts: Map<String, String>) {
        val editor = prefs(context).edit().clear().putLong("at", atMillis)
        texts.forEach { (key, value) -> editor.putString(key, value) }
        editor.apply()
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
        if (at <= 0L) return
        setAlarm(context, at, alarmIntent(context))
        showCountdown(context)
    }

    /** The next-break alarm fired: replace the countdown with the reminder. */
    fun fire(context: Context) {
        val prefs = prefs(context)
        val title = prefs.getString("title", null) ?: return
        val body = prefs.getString("body", "") ?: ""
        val action = prefs.getString("action", title) ?: title
        val channel = prefs.getString("channel", title) ?: title
        prefs.edit().clear().apply()

        NotificationManagerCompat.from(context).cancel(ID_COUNTDOWN)
        ensureChannel(context, CHANNEL_BREAKS, channel, NotificationManager.IMPORTANCE_HIGH)
        val open = openAppIntent(context)
        notify(
            context,
            ID_BREAK,
            NotificationCompat.Builder(context, CHANNEL_BREAKS)
                .setSmallIcon(R.drawable.ic_stat_eye)
                .setContentTitle(title)
                .setContentText(body)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setAutoCancel(true)
                .setContentIntent(open)
                .addAction(0, action, open)
                .build(),
        )
    }

    /** Schedules the "break over" notification at the end of the break. */
    fun scheduleBreakEnd(context: Context, atMillis: Long, title: String, body: String, channel: String) {
        context.getSharedPreferences(PREFS_END, Context.MODE_PRIVATE).edit()
            .putString("title", title)
            .putString("body", body)
            .putString("channel", channel)
            .apply()
        setAlarm(context, atMillis, endIntent(context))
    }

    fun cancelBreakEnd(context: Context) {
        context.getSharedPreferences(PREFS_END, Context.MODE_PRIVATE).edit().clear().apply()
        alarmManager(context).cancel(endIntent(context))
    }

    /** The break is over: notify with sound and vibration. */
    fun fireBreakEnd(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_END, Context.MODE_PRIVATE)
        val title = prefs.getString("title", null) ?: return
        val body = prefs.getString("body", "") ?: ""
        val channel = prefs.getString("channel", title) ?: title
        prefs.edit().clear().apply()

        ensureChannel(context, CHANNEL_BREAK_END, channel, NotificationManager.IMPORTANCE_HIGH)
        notify(
            context,
            ID_BREAK_END,
            NotificationCompat.Builder(context, CHANNEL_BREAK_END)
                .setSmallIcon(R.drawable.ic_stat_eye)
                .setContentTitle(title)
                .setContentText(body)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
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
        val title = prefs.getString("countdownTitle", null) ?: return
        val body = prefs.getString("countdownBody", "") ?: ""
        val channel = prefs.getString("countdownChannel", title) ?: title
        if (at <= System.currentTimeMillis()) return

        ensureChannel(context, CHANNEL_COUNTDOWN, channel, NotificationManager.IMPORTANCE_LOW)
        notify(
            context,
            ID_COUNTDOWN,
            NotificationCompat.Builder(context, CHANNEL_COUNTDOWN)
                .setSmallIcon(R.drawable.ic_stat_eye)
                .setContentTitle(title)
                .setContentText(body)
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

    private fun notify(context: Context, id: Int, notification: Notification) {
        val notifications = NotificationManagerCompat.from(context)
        if (!notifications.areNotificationsEnabled()) return
        try {
            notifications.notify(id, notification)
        } catch (_: SecurityException) {
            // Notification permission revoked in the meantime.
        }
    }

    private fun setAlarm(context: Context, atMillis: Long, intent: PendingIntent) {
        val manager = alarmManager(context)
        if (canScheduleExact(context)) {
            manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
        } else {
            // May arrive late while the device saves battery.
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
        }
    }

    /** Opening the app shows the break screen when the break is due. */
    private fun openAppIntent(context: Context): PendingIntent = PendingIntent.getActivity(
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

    private fun ensureChannel(context: Context, id: String, name: String, importance: Int) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(id) != null) return
        manager.createNotificationChannel(NotificationChannel(id, name, importance))
    }

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun alarmManager(context: Context): AlarmManager =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
}
