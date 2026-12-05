package org.babybuddy.preview.babybuddy_mobile

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/** Only notifications actually posted by this app; never scheduled future care. */
object NotificationHistory {
    private const val RETENTION_MS = 72L * 60 * 60 * 1000
    private fun prefs(c: Context) = c.getSharedPreferences("notification_history", Context.MODE_PRIVATE)
    private fun rows(c: Context): List<JSONObject> {
        val data = JSONArray(prefs(c).getString("items", "[]"))
        val cutoff = System.currentTimeMillis() - RETENTION_MS
        val all = (0 until data.length()).map { data.getJSONObject(it) }
        val retained = all.filter { it.getLong("at") > cutoff }
        if (retained.size != all.size) save(c, retained)
        return retained
    }
    private fun save(c: Context, rows: List<JSONObject>) {
        prefs(c).edit().putString("items", JSONArray(rows).toString()).apply()
    }
    @Synchronized fun record(c: Context, key: String, title: String, body: String) {
        val previous = rows(c)
        if (previous.any { it.getString("key") == key }) return
        save(c, (listOf(JSONObject().put("key", key).put("title", title).put("body", body)
            .put("at", System.currentTimeMillis()).put("read", false)) + previous).take(100))
    }
    @Synchronized fun list(c: Context, scope: String): List<Map<String, Any>> = rows(c)
        .filter { it.getString("key").startsWith("$scope|") }
        .map { row -> mapOf("key" to row.getString("key"), "title" to row.getString("title"),
            "body" to row.getString("body"), "at" to row.getLong("at"), "read" to row.getBoolean("read")) }
    @Synchronized fun markRead(c: Context, scope: String, key: String) {
        if (!key.startsWith("$scope|")) return
        val items = rows(c)
        items.firstOrNull { it.getString("key") == key }?.put("read", true)
        save(c, items)
    }
    @Synchronized fun clear(c: Context) { prefs(c).edit().clear().apply() }
}
