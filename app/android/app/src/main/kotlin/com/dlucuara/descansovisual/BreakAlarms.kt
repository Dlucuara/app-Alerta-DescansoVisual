package com.dlucuara.descansovisual

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * The single break alarm (ADR 0008). Dart sends the next break; it is kept in
 * shared preferences so it can be scheduled again after a reboot, an app
 * update or a change of the exact-alarm permission.
 */
object BreakAlarms {
    private const val PREFS = "break_alarm"
    private const val KEY_AT = "at"
    private const val KEY_TITLE = "title"
    private const val KEY_BODY = "body"
    private const val KEY_ACTION = "action"
    private const val KEY_CHANNEL = "channel"
    private const val CHANNEL_ID = "breaks"
    private const val NOTIFICATION_ID = 1
    private const val REQUEST_ALARM = 1
    private const val REQUEST_OPEN = 2

    /** Whether alarms can fire at the exact time (Android 12+ asks the user). */
    fun canScheduleExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            alarmManager(context).canScheduleExactAlarms()

    fun schedule(
        context: Context,
        atMillis: Long,
        title: String,
        body: String,
        action: String,
        channel: String,
    ) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putLong(KEY_AT, atMillis)
            .putString(KEY_TITLE, title)
            .putString(KEY_BODY, body)
            .putString(KEY_ACTION, action)
            .putString(KEY_CHANNEL, channel)
            .apply()
        setAlarm(context, atMillis)
    }

    fun cancel(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().clear().apply()
        alarmManager(context).cancel(alarmIntent(context))
        NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
    }

    /** Schedules the stored alarm again, if any (after boot or update). */
    fun restore(context: Context) {
        val at = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getLong(KEY_AT, 0L)
        if (at > 0L) setAlarm(context, at)
    }

    /** The alarm fired: show the break notification. */
    fun fire(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val title = prefs.getString(KEY_TITLE, null) ?: return
        val body = prefs.getString(KEY_BODY, "") ?: ""
        val action = prefs.getString(KEY_ACTION, title) ?: title
        val channel = prefs.getString(KEY_CHANNEL, title) ?: title
        prefs.edit().clear().apply()

        val notifications = NotificationManagerCompat.from(context)
        if (!notifications.areNotificationsEnabled()) return
        ensureChannel(context, channel)
        // Opening the app shows the break screen, since the break is due.
        val open = PendingIntent.getActivity(
            context,
            REQUEST_OPEN,
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_eye)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setAutoCancel(true)
            .setContentIntent(open)
            .addAction(0, action, open)
            .build()
        try {
            notifications.notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // Notification permission revoked in the meantime.
        }
    }

    private fun setAlarm(context: Context, atMillis: Long) {
        val manager = alarmManager(context)
        val intent = alarmIntent(context)
        if (canScheduleExact(context)) {
            manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
        } else {
            // May arrive late while the device saves battery.
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
        }
    }

    private fun alarmIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        REQUEST_ALARM,
        Intent(context, BreakAlarmReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun ensureChannel(context: Context, name: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        manager.createNotificationChannel(
            NotificationChannel(CHANNEL_ID, name, NotificationManager.IMPORTANCE_HIGH),
        )
    }

    private fun alarmManager(context: Context): AlarmManager =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
}
