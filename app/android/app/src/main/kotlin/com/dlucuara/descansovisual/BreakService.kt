package com.dlucuara.descansovisual

import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat

/**
 * Keeps the process alive while [BreakSession] covers other apps, with an
 * ongoing notification that counts down to the end of the break.
 */
class BreakService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val (plan, end) = BreakSession.current(this) ?: run {
            stopSelf()
            return START_NOT_STICKY
        }
        val texts = plan.getJSONObject("texts")
        BreakAlarms.ensureChannel(
            this,
            BreakAlarms.CHANNEL_ONGOING,
            texts.getString("ongoingChannel"),
            NotificationManager.IMPORTANCE_LOW,
        )
        val notification = NotificationCompat.Builder(this, BreakAlarms.CHANNEL_ONGOING)
            .setSmallIcon(R.drawable.ic_stat_eye)
            .setContentTitle(BreakAlarms.breakTitle(plan))
            .setContentText(BreakAlarms.formatPattern(this, texts.getString("endsAtPattern"), end))
            .setWhen(end)
            .setShowWhen(true)
            .setUsesChronometer(true)
            .setChronometerCountDown(true)
            .setOngoing(true)
            .setSilent(true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .build()
        ServiceCompat.startForeground(
            this,
            BreakAlarms.ID_ONGOING,
            notification,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            } else {
                0
            },
        )
        return START_NOT_STICKY
    }
}
