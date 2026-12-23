package com.dlucuara.descansovisual

import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.WindowManager
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/**
 * The break that covers other apps (FR-10, ADR 0009): a full-screen
 * `TYPE_APPLICATION_OVERLAY` window drawn by a second Flutter engine
 * (`overlayMain` in `main.dart`), kept alive by [BreakService].
 *
 * The break lives in shared preferences, so it can still be finished (and
 * recorded) if Android restarts the process meanwhile. Ended breaks are
 * queued for the app, which records them in its history and scheduler.
 *
 * During a call (ringing or talking) the overlay steps aside; the audio
 * mode tells, so no phone permission is needed.
 */
object BreakSession {
    private const val PREFS = "break_session"
    private const val PREFS_RESULTS = "break_results"
    private const val CALL_CHECK_MS = 1000L

    private var engine: FlutterEngine? = null
    private var view: FlutterView? = null
    private var shown = false
    private val handler = Handler(Looper.getMainLooper())
    private var callCheck: Runnable? = null

    /** Called when a break ends; MainActivity tells Dart. */
    var onResults: (() -> Unit)? = null

    fun canDrawOverlays(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(context)

    /**
     * Starts the break described by [plan]. Returns false when the overlay
     * is not allowed. While a break runs, starting another keeps it.
     */
    fun start(context: Context, plan: JSONObject): Boolean {
        val app = context.applicationContext
        BreakPush.saveTemplate(app, plan)
        if (!canDrawOverlays(app)) return false
        finishStale(app)
        if (isRunning(app)) {
            if (engine != null) return true
            // The process was restarted mid-break: show it again.
        } else {
            val end = System.currentTimeMillis() + plan.getLong("durationMs")
            prefs(app).edit()
                .putString("plan", plan.toString())
                .putLong("end", end)
                .commit()
        }
        val end = prefs(app).getLong("end", 0L)
        // Android 15+ lets a background app start a foreground service only
        // while its overlay is visible: show it first.
        if (!show(app)) {
            prefs(app).edit().clear().commit()
            return false
        }
        BreakAlarms.setAlarm(app, end, BreakAlarms.sessionEndIntent(app))
        app.startForegroundService(Intent(app, BreakService::class.java))
        return true
    }

    /** Whether a break is running and not yet over. */
    fun isRunning(context: Context): Boolean =
        prefs(context).getLong("end", 0L) > System.currentTimeMillis()

    /** The running break, for [BreakService]: its plan and end time. */
    fun current(context: Context): Pair<JSONObject, Long>? {
        val prefs = prefs(context)
        val plan = prefs.getString("plan", null)?.let(::JSONObject) ?: return null
        return plan to prefs.getLong("end", 0L)
    }

    /** Shows the overlay again after a reboot or app update, or ends it. */
    fun restore(context: Context) {
        val app = context.applicationContext
        if (current(app) == null) return
        if (isRunning(app)) {
            val end = prefs(app).getLong("end", 0L)
            BreakAlarms.setAlarm(app, end, BreakAlarms.sessionEndIntent(app))
        } else {
            finish(app, "completed")
        }
    }

    /**
     * Ends the break: removes the overlay, queues the result for the app,
     * says "break over" when it [outcome] is completed and schedules the
     * follow-up break the plan carries.
     */
    /**
     * Ends the break. [outcome] is queued for the app; `null` when the break
     * ended on another device: then nothing is recorded or scheduled, the
     * app does it.
     */
    fun finish(context: Context, outcome: String?, notify: Boolean = true) {
        val app = context.applicationContext
        val (plan, end) = current(app) ?: return
        val now = System.currentTimeMillis()
        val at = if (outcome == "completed") minOf(now, end) else now
        prefs(app).edit().clear().commit()

        hide()
        stopCallCheck()
        // Detach first: touches still queued for the view must not reach a
        // destroyed engine.
        view?.detachFromFlutterEngine()
        engine?.destroy()
        engine = null
        view = null
        BreakAlarms.cancelAlarm(app, BreakAlarms.sessionEndIntent(app))
        app.stopService(Intent(app, BreakService::class.java))

        if (outcome == null) return
        addResult(app, plan.getString("kind"), outcome, at)
        if (outcome == "completed" && notify) {
            BreakAlarms.notifyBreakOver(app, plan.getJSONObject("texts"))
        }
        scheduleFollowUp(app, plan, at)
        onResults?.invoke()
    }

    /**
     * A waiting break that the user spent with the screen off: it counts as
     * the break ("away"), and the count starts over from [at].
     */
    fun recordAway(context: Context, plan: JSONObject, at: Long) {
        val app = context.applicationContext
        addResult(app, plan.getString("kind"), "away", at)
        scheduleFollowUp(app, plan, at)
        onResults?.invoke()
    }

    /** Breaks ended since the last call, oldest first. */
    fun takeResults(context: Context): List<Map<String, Any>> {
        val app = context.applicationContext
        finishStale(app)
        val prefs = app.getSharedPreferences(PREFS_RESULTS, Context.MODE_PRIVATE)
        val list = JSONArray(prefs.getString("list", "[]"))
        prefs.edit().clear().commit()
        return (0 until list.length()).map { i ->
            val r = list.getJSONObject(i)
            mapOf("kind" to r.getString("kind"), "outcome" to r.getString("outcome"), "at" to r.getLong("at"))
        }
    }

    /** Records a break whose end passed while the process was gone. */
    private fun finishStale(context: Context) {
        if (current(context) != null && !isRunning(context) && engine == null) {
            finish(context, "completed", notify = false)
        }
    }

    fun addResult(context: Context, kind: String, outcome: String, at: Long) {
        val prefs = context.getSharedPreferences(PREFS_RESULTS, Context.MODE_PRIVATE)
        val list = JSONArray(prefs.getString("list", "[]"))
        list.put(JSONObject().put("kind", kind).put("outcome", outcome).put("at", at))
        prefs.edit().putString("list", list.toString()).commit()
    }

    /**
     * Schedules the break after this one, so breaks keep coming with the app
     * closed. The app replaces it with its own schedule when it runs.
     */
    fun scheduleFollowUp(context: Context, plan: JSONObject, endedAt: Long) {
        val followUp = plan.optJSONObject("followUp") ?: return
        // A plan can come from a push: never a follow-up the app would not
        // schedule, such as one that repeats right after the break.
        if (!BreakLimits.isFollowUp(followUp)) return
        val next = JSONObject(plan.toString())
            .put("kind", followUp.getString("kind"))
            .put("durationMs", followUp.getLong("durationMs"))
        next.remove("endsAt")
        if (!followUp.getBoolean("repeat")) next.remove("followUp")
        BreakAlarms.schedule(context, endedAt + followUp.getLong("delayMs"), next)
    }

    /** Creates the engine and adds the overlay window. */
    private fun show(context: Context): Boolean {
        val (plan, end) = current(context) ?: return false
        val flutterEngine = FlutterEngine(context)
        val entrypoint = DartExecutor.DartEntrypoint(
            FlutterInjector.instance().flutterLoader().findAppBundlePath(),
            "overlayMain",
        )
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "descansovisual/overlay")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "emergencyExit" -> {
                        result.success(null)
                        // Let the reply reach Dart before the engine goes away.
                        handler.post { finish(context, "interrupted") }
                    }
                    "timeUp" -> {
                        result.success(null)
                        handler.post { if (!isRunning(context)) finish(context, "completed") }
                    }
                    "blinkCue" -> {
                        BlinkCues.vibrate(context, call.arguments as? String)
                        result.success(null)
                    }
                    "blinkShown" -> {
                        BlinkCues.saveShown(context, call.arguments as? String ?: "")
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        flutterEngine.dartExecutor.executeDartEntrypoint(
            entrypoint,
            listOf(
                plan.getString("kind"),
                end.toString(),
                plan.getLong("durationMs").toString(),
                plan.getString("timerStyle"),
                plan.getString("accent"),
                // Missing in a plan stored before the app had this choice.
                plan.optString("language", "system"),
                plan.optBoolean("guidedBlink", false).toString(),
                plan.optBoolean("blinkCues", true).toString(),
                BlinkCues.shown(context),
            ),
        )
        flutterEngine.lifecycleChannel.appIsResumed()

        val flutterView = FlutterView(context)
        flutterView.attachToFlutterEngine(flutterEngine)
        engine = flutterEngine
        view = flutterView
        return try {
            add()
            startCallCheck(context)
            true
        } catch (e: RuntimeException) {
            // The window was refused (permission revoked meanwhile).
            flutterView.detachFromFlutterEngine()
            flutterEngine.destroy()
            engine = null
            view = null
            false
        }
    }

    private fun add() {
        val flutterView = view ?: return
        if (shown) return
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON,
            PixelFormat.TRANSLUCENT,
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            params.layoutInDisplayCutoutMode =
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
        windowManager(flutterView.context).addView(flutterView, params)
        shown = true
    }

    private fun hide() {
        val flutterView = view ?: return
        if (!shown) return
        windowManager(flutterView.context).removeViewImmediate(flutterView)
        shown = false
    }

    /** Steps aside while the phone rings or a call is on. */
    private fun startCallCheck(context: Context) {
        stopCallCheck()
        val check = object : Runnable {
            override fun run() {
                if (Busy.inCall(context)) hide() else add()
                handler.postDelayed(this, CALL_CHECK_MS)
            }
        }
        callCheck = check
        handler.post(check)
    }

    private fun stopCallCheck() {
        callCheck?.let(handler::removeCallbacks)
        callCheck = null
    }

    private fun windowManager(context: Context) =
        context.getSystemService(Context.WINDOW_SERVICE) as WindowManager

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}
