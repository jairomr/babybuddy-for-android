package org.babybuddy.preview.babybuddy_mobile

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.FlutterInjector
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/** One explicit widget tap, no automatic retries or periodic writes. */
class WidgetActionService : Service() {
    private var engine: FlutterEngine? = null
    private val handler = Handler(Looper.getMainLooper())
    private var target: JSONObject? = null
    private val timeout = Runnable { finishWork(null, target?.optString("operation") != "refresh", false) }
    override fun onBind(intent: Intent?): IBinder? = null
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (engine != null) return START_NOT_STICKY
        val data = try { JSONObject(intent?.getStringExtra("target") ?: "{}") } catch (_: Exception) { JSONObject() }
        if (!CareWidgets.allowed(this, data)) { stopSelf(); return START_NOT_STICKY }
        target = data
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(NotificationChannel("widget-actions", CareWidgets.text(this, R.string.widget_app_name), NotificationManager.IMPORTANCE_LOW))
        startForeground(407, NotificationCompat.Builder(this, "widget-actions")
            .setSmallIcon(R.drawable.widget_feeding).setContentTitle(CareWidgets.text(this, R.string.widget_saving)).setOngoing(true).build())
        CareWidgets.setBusy(this, data, true)
        try {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(this)
            loader.ensureInitializationComplete(this, null)
            val worker = FlutterEngine(this)
            engine = worker
            MethodChannel(worker.dartExecutor.binaryMessenger, "org.babybuddy.preview/reminders").setMethodCallHandler { call, result ->
                try {
                    if (call.method == "replaceCareGaps") {
                        Reminders.replaceCareGaps(this, call.arguments as Map<*, *>)
                        result.success(null)
                    } else result.notImplemented()
                } catch (_: Exception) { result.error("reminders_unavailable", "Cannot update reminders", null) }
            }
            MethodChannel(worker.dartExecutor.binaryMessenger, "org.babybuddy.preview/widget-work").setMethodCallHandler { call, result ->
                when (call.method) {
                    "work" -> result.success(data.keys().asSequence().associateWith { data.get(it) })
                    "done" -> { result.success(null); handler.post { finishWork(JSONObject(call.arguments as Map<*, *>), false, false) } }
                    "failed" -> {
                        val args = call.arguments as Map<*, *>
                        result.success(null)
                        handler.post { finishWork(null, args["uncertain"] == true, args["login"] == true) }
                    }
                    else -> result.notImplemented()
                }
            }
            handler.postDelayed(timeout, 90000)
            worker.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "widgetBackgroundMain"))
        } catch (_: Exception) { finishWork(null, true, false) }
        return START_NOT_STICKY
    }
    private fun finishWork(result: JSONObject?, uncertain: Boolean, login: Boolean) {
        handler.removeCallbacks(timeout)
        target?.let { CareWidgets.complete(this, it, result, uncertain, login) }
        target = null
        engine?.destroy(); engine = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }
    override fun onDestroy() {
        handler.removeCallbacks(timeout)
        target?.let { CareWidgets.complete(this, it, null, it.optString("operation") != "refresh", false) }
        engine?.destroy(); engine = null
        super.onDestroy()
    }
}
