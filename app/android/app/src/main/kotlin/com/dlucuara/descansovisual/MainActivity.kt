package com.dlucuara.descansovisual

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "descansovisual/alarms")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedule" -> {
                        val keys = listOf(
                            "title", "body", "action", "channel",
                            "countdownTitle", "countdownBody", "countdownChannel",
                        )
                        BreakAlarms.schedule(
                            this,
                            call.argument<Number>("at")!!.toLong(),
                            keys.associateWith { call.argument<String>(it)!! },
                        )
                        result.success(null)
                    }
                    "scheduleBreakEnd" -> {
                        BreakAlarms.scheduleBreakEnd(
                            this,
                            call.argument<Number>("at")!!.toLong(),
                            call.argument<String>("title")!!,
                            call.argument<String>("body")!!,
                            call.argument<String>("channel")!!,
                        )
                        result.success(null)
                    }
                    "cancelBreakEnd" -> {
                        BreakAlarms.cancelBreakEnd(this)
                        result.success(null)
                    }
                    "cancel" -> {
                        BreakAlarms.cancel(this)
                        result.success(null)
                    }
                    "canScheduleExact" -> result.success(BreakAlarms.canScheduleExact(this))
                    "openExactAlarmSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            startActivity(
                                Intent(
                                    Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                                    Uri.parse("package:$packageName"),
                                ),
                            )
                        }
                        result.success(null)
                    }
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
