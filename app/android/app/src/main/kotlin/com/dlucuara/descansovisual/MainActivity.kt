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
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    companion object {
        /** Whether the app is on screen; then it follows changes itself. */
        @Volatile
        var inForeground = false
    }

    private var channel: MethodChannel? = null

    override fun onResume() {
        super.onResume()
        inForeground = true
    }

    override fun onPause() {
        inForeground = false
        super.onPause()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val alarms = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "descansovisual/alarms")
        channel = alarms
        BreakSession.onResults = { channel?.invokeMethod("resultsReady", null) }
        alarms.setMethodCallHandler { call, result ->
            when (call.method) {
                "schedule" -> {
                    BreakAlarms.schedule(
                        this,
                        call.argument<Number>("at")!!.toLong(),
                        JSONObject(call.argument<Map<String, Any?>>("plan")!!),
                    )
                    result.success(null)
                }
                "cancel" -> {
                    BreakAlarms.cancel(this)
                    result.success(null)
                }
                "startBreak" -> result.success(
                    BreakSession.start(this, JSONObject(call.argument<Map<String, Any?>>("plan")!!)),
                )
                "takeResults" -> result.success(BreakSession.takeResults(this))
                "pushToken" -> BreakPush.token(this) { result.success(it) }
                "setPushAccount" -> {
                    BreakPush.setAccount(this, call.argument<String>("userId"))
                    result.success(null)
                }
                "isBreakShowing" -> result.success(BreakSession.isRunning(this))
                "isBusy" -> result.success(Busy.isBusy(this))
                "blinkCue" -> {
                    BlinkCues.vibrate(this, call.argument<String>("step"))
                    result.success(null)
                }
                "endBreak" -> {
                    BreakSession.finish(this, null)
                    result.success(null)
                }
                "scheduleBreakEnd" -> {
                    BreakAlarms.scheduleBreakEnd(
                        this,
                        call.argument<Number>("at")!!.toLong(),
                        JSONObject(call.argument<Map<String, Any?>>("texts")!!),
                    )
                    result.success(null)
                }
                "cancelBreakEnd" -> {
                    BreakAlarms.cancelBreakEnd(this)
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
                "canDrawOverlays" -> result.success(BreakSession.canDrawOverlays(this))
                "openOverlaySettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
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

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        BreakSession.onResults = null
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
