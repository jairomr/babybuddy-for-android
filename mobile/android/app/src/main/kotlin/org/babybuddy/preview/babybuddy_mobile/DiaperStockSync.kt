package org.babybuddy.preview.babybuddy_mobile

import android.app.job.*
import android.content.*
import android.os.*
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

/** Periodic reconciliation is independent of home widgets and bounded by Android. */
object DiaperStockSync {
    const val JOB_ID = 410
    private fun prefs(c: Context) = c.getSharedPreferences("diaper_stock_sync", Context.MODE_PRIVATE)
    fun generation(c: Context) = prefs(c).getString("generation", "")!!
    fun schedule(c: Context) {
        if (Reminders.status(c)["enabled"] != true) return
        if (generation(c).isEmpty()) prefs(c).edit().putString("generation", UUID.randomUUID().toString()).apply()
        val jobs = c.getSystemService(JobScheduler::class.java)
        if (jobs.getPendingJob(JOB_ID) == null) jobs.schedule(
            JobInfo.Builder(JOB_ID, ComponentName(c, DiaperStockSyncJob::class.java))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .setPeriodic(15 * 60 * 1000L).setPersisted(true).build())
    }
    fun cancel(c: Context) {
        prefs(c).edit().putString("generation", UUID.randomUUID().toString()).apply()
        c.getSystemService(JobScheduler::class.java).cancel(JOB_ID)
    }
    fun apply(c: Context, generation: String, data: Map<*, *>): Boolean {
        if (generation != generation(c) || Reminders.status(c)["enabled"] != true) return false
        Reminders.replaceDiaperStock(c, data)
        return true
    }
}

class DiaperStockSyncJob : JobService() {
    private var engine: FlutterEngine? = null
    private val handler = Handler(Looper.getMainLooper())
    private var timeout: Runnable? = null
    override fun onStartJob(params: JobParameters): Boolean {
        if (Reminders.status(this)["enabled"] != true) return false
        val generation = DiaperStockSync.generation(this)
        fun finish() { stopEngine(); jobFinished(params, false) }
        timeout = Runnable { finish() }.also { handler.postDelayed(it, 60000) }
        try {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(this)
            loader.ensureInitializationComplete(this, null)
            val worker = FlutterEngine(this)
            engine = worker
            MethodChannel(worker.dartExecutor.binaryMessenger, "org.babybuddy.preview/diaper-stock-sync")
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "language" -> result.success(getSharedPreferences("app_language", MODE_PRIVATE).getString("tag", "en"))
                        "done" -> {
                            DiaperStockSync.apply(this, generation, call.arguments as Map<*, *>)
                            result.success(null)
                            handler.post { finish() }
                        }
                        "expired", "failed" -> {
                            if (call.method == "expired" && generation == DiaperStockSync.generation(this)) Reminders.clear(this)
                            result.success(null)
                            handler.post { finish() }
                        }
                        else -> result.notImplemented()
                    }
                }
            worker.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "diaperStockSyncMain"))
        } catch (_: Exception) { stopEngine(); return false }
        return true
    }
    private fun stopEngine() {
        timeout?.let { handler.removeCallbacks(it) }
        timeout = null
        engine?.destroy(); engine = null
    }
    override fun onStopJob(params: JobParameters): Boolean { stopEngine(); return true }
}
