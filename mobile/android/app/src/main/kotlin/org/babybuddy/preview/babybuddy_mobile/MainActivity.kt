package org.babybuddy.preview.babybuddy_mobile

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private fun captureWidgetStop(intent: Intent?) {
        val raw = intent?.getStringExtra("target") ?: return
        try {
            val target = org.json.JSONObject(raw)
            if (target.optString("stoppedAt") == "capture") {
                target.put("stoppedAt", System.currentTimeMillis().toString())
                intent.putExtra("target", target.toString())
            }
        } catch (_: Exception) { }
    }
    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        captureWidgetStop(intent)
        super.onCreate(savedInstanceState)
    }
    private var widgetChannel: MethodChannel? = null
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        captureWidgetStop(intent)
        setIntent(intent)
        widgetChannel?.invokeMethod("launch", null)
    }
    private val noteFiles by lazy { NoteFiles(this) }
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        noteFiles.onResult(requestCode, resultCode, data)
    }
    override fun onDestroy() { noteFiles.close(); super.onDestroy() }
    private var permissionResult: MethodChannel.Result? = null
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 701) {
            val granted = Reminders.allowed(this)
            Reminders.enable(this, granted)
            permissionResult?.success(granted)
            permissionResult = null
        }
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.babybuddy.preview/app-updates")
            .setMethodCallHandler { call, result -> AppUpdates.handle(this, call, result) }
        widgetChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.babybuddy.preview/home-widgets").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "widgetChildren" -> result.success(CareWidgets.widgetChildren(this@MainActivity))
                        "records" -> { CareWidgets.records(this@MainActivity, call.arguments as Map<*, *>); result.success(null) }
                        "sync" -> { CareWidgets.sync(this@MainActivity, call.arguments as Map<*, *>); WidgetSync.start(this@MainActivity); result.success(null) }
                        "clear" -> { CareWidgets.clear(this@MainActivity); setIntent(Intent()); result.success(null) }
                        "pin" -> result.success(CareWidgets.pin(this@MainActivity, call.arguments as Map<*, *>))
                        "ack" -> { setIntent(Intent()); result.success(null) }
                        "consume" -> {
                            val target = CareWidgets.target(intent)
                            result.success(target)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) { result.error("widget_unavailable", "Cannot access home widgets", null) }
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.babybuddy.preview/note-files")
            .setMethodCallHandler { call, result -> noteFiles.handle(call, result) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.babybuddy.preview/reminders")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "language" -> {
                            getSharedPreferences("app_language", MODE_PRIVATE).edit()
                                .putString("tag", call.arguments as String).apply()
                            Reminders.channel(this)
                            result.success(null)
                        }
                        "notificationHistory" -> result.success(NotificationHistory.list(this, call.argument<String>("scope")!!))
                        "markNotificationRead" -> {
                            NotificationHistory.markRead(this, call.argument<String>("scope")!!, call.argument<String>("key")!!)
                            result.success(null)
                        }
                        "status" -> result.success(Reminders.status(this))
                        "enable" -> {
                            val enabled = call.arguments == true
                            if (enabled && android.os.Build.VERSION.SDK_INT >= 33 &&
                                checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                                if (permissionResult != null) result.error("busy", "Permission request in progress", null)
                                else {
                                    permissionResult = result
                                    requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 701)
                                }
                            } else {
                                Reminders.enable(this, enabled)
                                result.success(Reminders.allowed(this))
                            }
                        }
                        "replaceCareGaps" -> { Reminders.replaceCareGaps(this, call.arguments as Map<*, *>); result.success(null) }
                        "updateCountdown" -> { Reminders.updateCountdown(this, call.arguments as Map<*, *>); result.success(null) }
                        "replace" -> { Reminders.replace(this, call.arguments as Map<*, *>); result.success(null) }
                        "removeDose" -> { Reminders.removeDose(this, call.arguments as Map<*, *>); result.success(null) }
                        "clear" -> { Reminders.clear(this); result.success(null) }
                        "exactSettings" -> {
                            if (android.os.Build.VERSION.SDK_INT >= 31) startActivity(Intent(android.provider.Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName")))
                            result.success(null)
                        }
                        "notificationSettings" -> {
                            startActivity(Intent(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, packageName))
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) { result.error("reminders_unavailable", "Cannot configure reminders", null) }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.babybuddy.preview/browser")
            .setMethodCallHandler { call, result ->
                if (call.method != "open") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val uri = (call.arguments as? String)?.let(Uri::parse)
                if (uri == null || uri.scheme !in listOf("http", "https") ||
                    uri.host.isNullOrBlank() || uri.userInfo != null) {
                    result.error("invalid_url", "Invalid platform address", null)
                    return@setMethodCallHandler
                }
                try {
                    startActivity(Intent(Intent.ACTION_VIEW, uri).addCategory(Intent.CATEGORY_BROWSABLE))
                    result.success(null)
                } catch (_: ActivityNotFoundException) {
                    result.error("browser_unavailable", "No browser available", null)
                } catch (_: SecurityException) {
                    result.error("browser_unavailable", "Cannot open browser", null)
                }
            }
    }
}
