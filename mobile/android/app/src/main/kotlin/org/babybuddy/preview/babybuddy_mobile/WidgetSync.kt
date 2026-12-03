package org.babybuddy.preview.babybuddy_mobile

import android.app.*
import android.app.job.*
import android.content.*
import android.os.*
import androidx.core.app.NotificationCompat
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/** One read-only SSE owner for all configured widgets, with scheduled recovery. */
object WidgetSync {
    const val JOB_ID = 409
    var running = false
    fun schedule(context: Context) {
        val scheduler = context.getSystemService(JobScheduler::class.java)
        if (CareWidgets.widgetChildren(context).isEmpty()) {
            scheduler.cancel(JOB_ID)
            context.stopService(Intent(context, WidgetSyncService::class.java))
            return
        }
        if (scheduler.getPendingJob(JOB_ID) == null) scheduler.schedule(
            JobInfo.Builder(JOB_ID, ComponentName(context, WidgetSyncJob::class.java))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .setPeriodic(15 * 60 * 1000L).setPersisted(true).build())
    }
    fun start(context: Context) {
        schedule(context)
        if (CareWidgets.widgetChildren(context).isEmpty() || !CareWidgets.catalog(context).optBoolean("supportsCareEvents")) return
        try { context.startForegroundService(Intent(context, WidgetSyncService::class.java)) }
        catch (error: IllegalStateException) { android.util.Log.i("WidgetSync", "event=background_start_deferred") }
        catch (error: SecurityException) { android.util.Log.i("WidgetSync", "event=service_permission_denied") }
    }
}

class WidgetSyncRunner(private val context: Context, private val once: Boolean, private val done: () -> Unit) {
    private val scope = CareWidgets.catalog(context).optString("scope")
    private var engine: FlutterEngine? = null
    private var channel: MethodChannel? = null
    fun start() {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(context)
        loader.ensureInitializationComplete(context, null)
        val worker = FlutterEngine(context)
        engine = worker
        channel = MethodChannel(worker.dartExecutor.binaryMessenger, "org.babybuddy.preview/widget-sync").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "mode" -> result.success(if (once) "once" else "live")
                    "targets" -> result.success(if (CareWidgets.catalog(context).optString("scope") == scope) CareWidgets.syncTargets(context) else null)
                    "records" -> result.success(CareWidgets.applyBackground(context, call.arguments as Map<*, *>))
                    "done", "expired" -> {
                        result.success(null)
                        Handler(Looper.getMainLooper()).post {
                            if (call.method == "expired" && CareWidgets.catalog(context).optString("scope") == scope) CareWidgets.clear(context)
                            done()
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        }
        worker.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "widgetSyncMain"))
    }
    fun close() {
        channel?.invokeMethod("stop", null)
        channel?.setMethodCallHandler(null)
        channel = null
        engine?.destroy()
        engine = null
    }
}

class WidgetSyncService : Service() {
    private var activeScope = ""
    private var runner: WidgetSyncRunner? = null
    private val handler = Handler(Looper.getMainLooper())
    private val stop = Runnable { stopSelf() }
    override fun onBind(intent: Intent?): IBinder? = null
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val currentScope = CareWidgets.catalog(this).optString("scope")
        if (runner != null && activeScope == currentScope) return START_NOT_STICKY
        runner?.close(); runner = null
        handler.removeCallbacks(stop)
        activeScope = currentScope
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(NotificationChannel("widget-sync", CareWidgets.text(this, R.string.widget_sync_title), NotificationManager.IMPORTANCE_LOW))
        val open = PendingIntent.getActivity(this, 409, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        startForeground(409, NotificationCompat.Builder(this, "widget-sync")
            .setSmallIcon(R.drawable.widget_diaper)
            .setContentTitle(CareWidgets.text(this, R.string.widget_sync_title))
            .setContentText(CareWidgets.text(this, R.string.widget_sync_detail))
            .setContentIntent(open).setOngoing(true).build())
        if (CareWidgets.widgetChildren(this).isEmpty()) { stopSelf(); return START_NOT_STICKY }
        WidgetSync.running = true
        // Do not exhaust Android 15's six-hour background dataSync allowance.
        handler.postDelayed(stop, 5 * 60 * 60 * 1000L)
        try { runner = WidgetSyncRunner(this, false) { if (activeScope == currentScope) stopSelf() }.also { it.start() } }
        catch (error: Exception) { android.util.Log.w("WidgetSync", "event=engine_start_failed type=${error.javaClass.simpleName}"); stopSelf() }
        return START_NOT_STICKY
    }
    override fun onTimeout(startId: Int, fgsType: Int) { stopSelf() }
    override fun onDestroy() {
        handler.removeCallbacks(stop)
        runner?.close(); runner = null
        WidgetSync.running = false
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }
}

class WidgetSyncJob : JobService() {
    private var runner: WidgetSyncRunner? = null
    private val handler = Handler(Looper.getMainLooper())
    private var deadline: Runnable? = null
    override fun onStartJob(params: JobParameters): Boolean {
        if (WidgetSync.running || CareWidgets.widgetChildren(this).isEmpty()) return false
        val finish = {
            deadline?.let { handler.removeCallbacks(it) }
            runner?.close(); runner = null
            jobFinished(params, false)
        }
        deadline = Runnable { finish() }.also { handler.postDelayed(it, 90000) }
        try { runner = WidgetSyncRunner(this, true, finish).also { it.start() } }
        catch (error: Exception) { finish(); return false }
        return true
    }
    override fun onStopJob(params: JobParameters): Boolean {
        deadline?.let { handler.removeCallbacks(it) }
        runner?.close(); runner = null
        return true
    }
}
