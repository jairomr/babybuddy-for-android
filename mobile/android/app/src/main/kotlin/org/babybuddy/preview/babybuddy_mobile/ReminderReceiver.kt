package org.babybuddy.preview.babybuddy_mobile

import android.Manifest
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

/** Local reminders contain no credentials and never submit an administration. */
object Reminders {
    private const val CHANNEL = "care_reminders"
    private fun prefs(c: Context) = c.getSharedPreferences("care_reminders", Context.MODE_PRIVATE)
    private fun manager(c: Context) = c.getSystemService(NotificationManager::class.java)
    private fun alarms(c: Context) = c.getSystemService(AlarmManager::class.java)
    private fun localized(c: Context): Context {
        val tag = c.getSharedPreferences("app_language", Context.MODE_PRIVATE).getString("tag", null) ?: return c
        val config = android.content.res.Configuration(c.resources.configuration)
        config.setLocale(java.util.Locale.forLanguageTag(tag))
        return c.createConfigurationContext(config)
    }
    fun channel(c: Context) {
        manager(c).createNotificationChannel(NotificationChannel(CHANNEL,
            localized(c).getString(R.string.reminder_channel), NotificationManager.IMPORTANCE_HIGH))
    }
    fun allowed(c: Context): Boolean {
        channel(c)
        return manager(c).areNotificationsEnabled() &&
            manager(c).getNotificationChannel(CHANNEL).importance != NotificationManager.IMPORTANCE_NONE &&
            (Build.VERSION.SDK_INT < 33 || c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED)
    }
    fun exact(c: Context) = Build.VERSION.SDK_INT < 31 || alarms(c).canScheduleExactAlarms()
    fun status(c: Context): Map<String, Any> = mapOf(
        "enabled" to prefs(c).getBoolean("enabled", false), "allowed" to allowed(c),
        "exact" to exact(c), "until" to prefs(c).getLong("until", 0),
        "syncedAt" to prefs(c).getLong("syncedAt", 0),
        "count" to items(c).length())
    fun enable(c: Context, value: Boolean) {
        if (!value) clear(c, clearHistory = false) else {
            prefs(c).edit().putBoolean("enabled", true).apply()
            DiaperStockSync.schedule(c)
        }
    }
    private fun items(c: Context) = JSONArray(prefs(c).getString("items", "[]"))
    private fun pending(c: Context, key: String): PendingIntent = PendingIntent.getBroadcast(c, 0,
        Intent(c, ReminderReceiver::class.java).setAction("CARE_REMINDER")
            .setData(Uri.parse("maria-morgana://reminder/${Uri.encode(key)}"))
            .putExtra("key", key), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    fun replace(c: Context, data: Map<*, *>) {
        if (!prefs(c).getBoolean("enabled", false)) return
        val next = JSONArray(data["items"] as List<*>)
        val keys = (0 until next.length()).map { next.getJSONObject(it).getString("key") }.toSet()
        val previous = items(c)
        for (i in 0 until previous.length()) {
            val key = previous.getJSONObject(i).getString("key")
            alarms(c).cancel(pending(c, key))
            if (key !in keys) manager(c).cancel(key, 0)
        }
        val delivered = prefs(c).getStringSet("delivered", emptySet())!!.intersect(keys)
        prefs(c).edit().putString("items", next.toString()).putStringSet("delivered", delivered)
            .putLong("until", (data["until"] as Number).toLong())
            .putLong("syncedAt", (data["syncedAt"] as Number).toLong()).apply()
        restore(c)
    }
    fun updateCountdown(c: Context, row: Map<*, *>) {
        if (!prefs(c).getBoolean("enabled", false)) return
        val key = row["key"] as String
        val previous = items(c)
        val next = (0 until previous.length()).map { previous.getJSONObject(it) }
            .filter { it.getString("key") != key }.map { item ->
                item.keys().asSequence().associateWith { item.get(it) as Any? }
            }.toMutableList()
        if (row["cancelled"] != true) next.add(row.entries.associate { it.key.toString() to it.value })
        replace(c, mapOf("items" to next, "until" to prefs(c).getLong("until", 0),
            "syncedAt" to prefs(c).getLong("syncedAt", 0)))
    }
    fun removeDose(c: Context, data: Map<*, *>) {
        val prefix = data["prefix"] as String
        require(prefix.isNotEmpty())
        val previous = items(c)
        val next = (0 until previous.length()).map { previous.getJSONObject(it) }
            .filterNot { it.getString("kind") == "doses" && it.getString("key").startsWith(prefix) }
            .map { item -> item.keys().asSequence().associateWith { item.get(it) as Any? } }
        replace(c, mapOf("items" to next, "until" to prefs(c).getLong("until", 0),
            "syncedAt" to prefs(c).getLong("syncedAt", 0)))
    }
    fun replaceCareGaps(c: Context, data: Map<*, *>) {
        val previous = items(c)
        val next = (0 until previous.length()).map { previous.getJSONObject(it) }
            .filter { it.getString("kind") !in listOf("feeding_gap", "diaper_gap") }.map { item ->
                item.keys().asSequence().associateWith { item.get(it) as Any? }
            }.toMutableList()
        for (row in data["items"] as List<*>) next.add((row as Map<*, *>).entries.associate { it.key.toString() to it.value })
        replace(c, mapOf("items" to next, "until" to prefs(c).getLong("until", 0),
            "syncedAt" to prefs(c).getLong("syncedAt", 0)))
    }
    fun replaceDiaperStock(c: Context, data: Map<*, *>) {
        val previous = items(c)
        val next = (0 until previous.length()).map { previous.getJSONObject(it) }
            .filter { it.getString("kind") != "diaper_stock" }.map { item ->
                item.keys().asSequence().associateWith { item.get(it) as Any? }
            }.toMutableList()
        for (row in data["items"] as List<*>) next.add((row as Map<*, *>).entries.associate { it.key.toString() to it.value })
        replace(c, mapOf("items" to next, "until" to prefs(c).getLong("until", 0),
            "syncedAt" to prefs(c).getLong("syncedAt", 0)))
    }
    fun restore(c: Context) {
        DiaperStockSync.schedule(c)
        if (!prefs(c).getBoolean("enabled", false) || !allowed(c)) return
        val rows = items(c)
        val delivered = prefs(c).getStringSet("delivered", emptySet())!!
        val now = System.currentTimeMillis()
        for (i in 0 until rows.length()) {
            val row = rows.getJSONObject(i)
            val key = row.getString("key")
            if (key in delivered || row.getLong("expires") <= now) continue
            val at = maxOf(now + 1000, row.getLong("at"))
            val pi = pending(c, key)
            try {
                if (exact(c)) alarms(c).setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
                else alarms(c).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            } catch (_: SecurityException) {
                alarms(c).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            }
        }
    }
    fun show(c: Context, key: String) {
        if (!prefs(c).getBoolean("enabled", false) || !allowed(c)) return
        val delivered = prefs(c).getStringSet("delivered", emptySet())!!.toMutableSet()
        if (key in delivered) return
        val rows = items(c)
        val row = (0 until rows.length()).map { rows.getJSONObject(it) }.firstOrNull { it.getString("key") == key } ?: return
        if (row.getLong("expires") <= System.currentTimeMillis()) return
        val intent = Intent(c, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val open = PendingIntent.getActivity(c, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val label = localized(c).getString(when (row.getString("kind")) {
            "feeding_gap" -> R.string.reminder_feeding_gap
            "diaper_gap" -> R.string.reminder_diaper_gap
            "doses" -> R.string.reminder_medication
            "countdowns" -> R.string.reminder_countdown
            else -> R.string.reminder_event
        })
        val title = if (row.getString("kind") == "diaper_stock") row.getString("title") else "$label: ${row.getString("title")}"
        val notification = Notification.Builder(c, CHANNEL)
            .setSmallIcon(R.drawable.ic_reminder).setContentTitle(title)
            .setContentText(row.getString("body")).setStyle(Notification.BigTextStyle().bigText(row.getString("body")))
            .setContentIntent(open).setAutoCancel(true).setOnlyAlertOnce(true)
            .setVisibility(Notification.VISIBILITY_PRIVATE).setCategory(Notification.CATEGORY_REMINDER).build()
        try {
            manager(c).notify(key, 0, notification)
            NotificationHistory.record(c, key, title, row.getString("body"))
            delivered.add(key)
            prefs(c).edit().putStringSet("delivered", delivered).apply()
        } catch (_: SecurityException) { /* Permission can be revoked between checks. */ }
    }
    fun clear(c: Context, clearHistory: Boolean = true) {
        DiaperStockSync.cancel(c)
        if (clearHistory) NotificationHistory.clear(c)
        val rows = items(c)
        for (i in 0 until rows.length()) {
            val key = rows.getJSONObject(i).getString("key")
            alarms(c).cancel(pending(c, key))
            manager(c).cancel(key, 0)
        }
        prefs(c).edit().clear().apply()
    }
}

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == "CARE_REMINDER") intent.getStringExtra("key")?.let { Reminders.show(context, it) }
        else if (intent.action in listOf(Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED,
                Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED, AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED)) Reminders.restore(context)
    }
}
