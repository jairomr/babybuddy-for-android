package org.babybuddy.preview.babybuddy_mobile

import android.app.Activity
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Bundle
import android.os.SystemClock
import android.view.View
import android.widget.Button
import android.widget.LinearLayout
import android.widget.RemoteViews
import android.widget.ScrollView
import android.widget.TextView
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

object CareWidgets {
    const val OPEN = "org.babybuddy.preview.OPEN_CARE"
    private fun prefs(context: Context) = context.getSharedPreferences("care_widgets", Context.MODE_PRIVATE)
    fun catalog(context: Context): JSONObject = JSONObject(prefs(context).getString("catalog", "{}")!!)
    fun text(context: Context, resource: Int): String {
        val tag = catalog(context).optString("language")
        if (tag.isEmpty()) return context.getString(resource)
        val configuration = android.content.res.Configuration(context.resources.configuration)
        configuration.setLocale(java.util.Locale.forLanguageTag(tag))
        return context.createConfigurationContext(configuration).getString(resource)
    }
    private fun advance(context: Context) {
        prefs(context).edit().putLong("generation", prefs(context).getLong("generation", 0) + 1).apply()
    }
    fun syncTargets(context: Context): Map<String, Any> {
        val current = catalog(context)
        return mapOf("generation" to prefs(context).getLong("generation", 0),
            "language" to current.optString("language", "en"),
            "targets" to widgetChildren(context).map { mapOf("scope" to current.optString("scope"), "child" to it) })
    }
    fun applyBackground(context: Context, data: Map<*, *>): Boolean {
        val busySince = prefs(context).getLong("busy", 0)
        if (busySince != 0L && System.currentTimeMillis() - busySince >= 100000) {
            val work = JSONObject(prefs(context).getString("activeWork", "{}")!!)
            complete(context, work, null, work.optString("operation") != "refresh", false)
        }
        val target = JSONObject(data)
        if (!allowed(context, target) || prefs(context).getLong("busy", 0) != 0L ||
            target.optLong("generation", -1) != prefs(context).getLong("generation", 0)) return false
        val result = JSONObject(data["result"] as Map<*, *>)
        val updates = result.optJSONObject("records") ?: return false
        val existing = JSONObject(prefs(context).getString(recordsKey(target), "{}")!!)
        if (updates.optLong("observedAt", 0) < existing.optLong("observedAt", 0)) return false
        mergeRecords(context, target, updates)
        if (result.has("startedAt")) {
            val next = result.optString("startedAt", "").takeUnless { it == "null" } ?: ""
            val before = prefs(context).getString(timerKey(target), "") ?: ""
            val same = runCatching { java.time.Instant.parse(before) == java.time.Instant.parse(next) }.getOrDefault(false)
            val editor = prefs(context).edit().putString(timerKey(target), next)
            if (!same) editor.remove("timer-stop:" + target.optString("scope") + ":" + target.optString("child"))
            editor.apply()
        }
        updateAll(context)
        return true
    }
    fun sync(context: Context, data: Map<*, *>) {
        advance(context)
        val editor = prefs(context).edit().putString("catalog", JSONObject(data).toString())
        val child = data["selectedChild"] as? String
        if (child != null) {
            editor.putString("timer:" + data["scope"] + ":" + child, data["startedAt"] as? String ?: "")
            editor.putString("timer-stop:" + data["scope"] + ":" + child, data["stoppedAt"] as? String ?: "")
        }
        editor.apply()
        updateAll(context)
    }
    fun clear(context: Context) {
        advance(context)
        prefs(context).edit().remove("catalog").putLong("busy", 0).remove("activeWork").apply()
        WidgetSync.schedule(context)
        updateAll(context)
    }
    fun allowed(context: Context, target: JSONObject): Boolean {
        val current = catalog(context)
        if (current.optString("scope").isEmpty() || current.optString("scope") != target.optString("scope")) return false
        val children = current.optJSONArray("children") ?: JSONArray()
        return (0 until children.length()).any { children.getJSONObject(it).optString("id") == target.optString("child") }
    }
    fun intent(context: Context, target: JSONObject) = Intent(context, MainActivity::class.java)
        .setAction(OPEN)
        .setData(Uri.parse("babybuddy-care://open/" + Uri.encode(target.toString())))
        .putExtra("target", target.toString())
        .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
    fun target(intent: Intent?): Map<String, String>? {
        if (intent?.action != OPEN) return null
        return try {
            val data = JSONObject(intent.getStringExtra("target") ?: return null)
            val action = data.optString("action")
            if (action !in listOf("child", "feeding", "diaper", "food")) return null
            mapOf("scope" to data.getString("scope"), "child" to data.getString("child"), "action" to action, "stoppedAt" to data.optString("stoppedAt"), "timerStart" to data.optString("timerStart"))
        } catch (_: Exception) { null }
    }
    fun save(context: Context, id: Int, target: JSONObject) {
        prefs(context).edit().putString("widget:$id", target.toString()).apply()
        WidgetSync.start(context)
        update(context, id)
    }
    fun delete(context: Context, id: Int) { WidgetInterval.cancel(context, id); prefs(context).edit().remove("widget:$id").remove("state:$id").apply(); WidgetSync.schedule(context) }
    private fun provider(action: String): Class<out CareWidgetProvider> = when (action) {
        "diaper" -> DiaperWidgetProvider::class.java
        "food" -> FoodWidgetProvider::class.java
        else -> FeedingWidgetProvider::class.java
    }
    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        listOf(CareWidgetProvider::class.java, FeedingWidgetProvider::class.java, DiaperWidgetProvider::class.java, FoodWidgetProvider::class.java).forEach { type ->
            manager.getAppWidgetIds(ComponentName(context, type)).forEach { update(context, it) }
        }
    }
    private fun state(context: Context, id: Int) = JSONObject(prefs(context).getString("state:$id", "{}")!!)
    private fun storeState(context: Context, id: Int, state: JSONObject) { prefs(context).edit().putString("state:$id", state.toString()).apply() }
    private fun recordsKey(target: JSONObject) = "records:" + target.optString("scope") + ":" + target.optString("child")
    fun records(context: Context, data: Map<*, *>) {
        val target = JSONObject(data)
        if (!allowed(context, target)) return
        mergeRecords(context, target, JSONObject(data["records"] as Map<*, *>))
        updateAll(context)
    }
    private fun mergeRecords(context: Context, target: JSONObject, updates: JSONObject) {
        val data = JSONObject(prefs(context).getString(recordsKey(target), "{}")!!)
        if (updates.optLong("observedAt", 0) < data.optLong("observedAt", 0)) return
        for (key in updates.keys()) data.put(key, updates.get(key))
        prefs(context).edit().putString(recordsKey(target), data.toString()).apply()
    }
    fun widgetChildren(context: Context): List<String> {
        return prefs(context).all.filterKeys { it.startsWith("widget:") }.values.mapNotNull {
            val data = JSONObject(it as String)
            if (allowed(context, data)) data.optString("child") else null
        }.distinct()
    }
    private fun timerKey(target: JSONObject) = "timer:" + target.optString("scope") + ":" + target.optString("child")
    fun setBusy(context: Context, target: JSONObject, busy: Boolean): Boolean {
        advance(context)
        // Persist the operation key before starting a background writer.
        val persisted = prefs(context).edit().putLong("busy", if (busy) System.currentTimeMillis() else 0).putString("activeWork", if (busy) target.toString() else "{}").commit()
        updateAll(context)
        return persisted
    }
    fun complete(context: Context, target: JSONObject, result: JSONObject?, uncertain: Boolean, login: Boolean) {
        if (!allowed(context, target)) {
            val active = JSONObject(prefs(context).getString("activeWork", "{}")!!)
            if (active.optString("scope") == target.optString("scope") && active.optString("child") == target.optString("child")) {
                setBusy(context, target, false)
            }
            return
        }
        val id = target.optInt("widgetId", -1)
        val state = state(context, id)
        if (result != null) {
            result.optJSONObject("records")?.let { mergeRecords(context, target, it) }
            if (result.optBoolean("pending")) state.put("pendingOperationKey", target.optString("pendingOperationKey", target.optString("operationKey")))
            else state.remove("pendingOperationKey")
            state.put("status", if (result.optBoolean("pending")) "pending" else if (result.optBoolean("saved")) "saved" else "")
            if (result.has("startedAt")) {
                val next = result.optString("startedAt", "").takeUnless { it == "null" } ?: ""
                val before = prefs(context).getString(timerKey(target), "") ?: ""
                val same = runCatching { java.time.Instant.parse(before) == java.time.Instant.parse(next) }.getOrDefault(false)
                val editor = prefs(context).edit().putString(timerKey(target), next)
                if (!same) editor.remove("timer-stop:" + target.optString("scope") + ":" + target.optString("child"))
                editor.apply()
            }
        } else state.put("status", if (login) "login" else if (uncertain) "uncertain" else "error")
        storeState(context, id, state)
        setBusy(context, target, false)
    }
    fun click(context: Context, id: Int, operation: String) {
        val target = JSONObject(prefs(context).getString("widget:$id", "{}")!!)
        if (!allowed(context, target)) return
        val busy = prefs(context).getLong("busy", 0)
        if (busy != 0L) {
            if (System.currentTimeMillis() - busy < 100000) return
            complete(context, JSONObject(prefs(context).getString("activeWork", "{}")!!), null, true, false)
            return
        }
        val state = state(context, id)
        if (operation.startsWith("color:")) {
            val color = operation.removePrefix("color:")
            if (color in listOf("", "black", "brown", "gray", "green", "orange", "red", "white", "yellow")) state.put("color", color)
        }
        when (operation) {
            "cream:yes", "cream:no" -> state.put("rashCream", operation == "cream:yes")
            "wet", "solid" -> state.put(operation, !state.optBoolean(operation))
            "color" -> {
                val colors = listOf("", "black", "brown", "gray", "green", "orange", "red", "white", "yellow")
                state.put("color", colors[(colors.indexOf(state.optString("color")) + 1) % colors.size])
            }
            "reset" -> { state.remove("status"); state.put("wet", false).put("solid", false).put("color", "").put("rashCream", false) }
            "start", "saveDiaper", "refresh" -> {
                if (operation != "refresh" && state.optString("status") in listOf("saved", "pending", "uncertain", "login")) return
                if (operation == "saveDiaper" && !state.optBoolean("wet") && !state.optBoolean("solid")) return
                target.put("operation", operation).put("widgetId", id).put("wet", state.optBoolean("wet")).put("solid", state.optBoolean("solid")).put("color", state.optString("color")).put("rashCream", state.optBoolean("rashCream")).put("language", catalog(context).optString("language", "en"))
                target.put("operationKey", java.util.UUID.randomUUID().toString())
                if (operation == "refresh" && state.has("pendingOperationKey")) target.put("pendingOperationKey", state.getString("pendingOperationKey"))
                if (!setBusy(context, target, true)) {
                    complete(context, target, null, false, false)
                    return
                }
                try { context.startForegroundService(Intent(context, WidgetActionService::class.java).putExtra("target", target.toString())) }
                catch (_: Exception) { complete(context, target, null, false, false) }
                return
            }
        }
        storeState(context, id, state)
        update(context, id)
    }
    fun update(context: Context, id: Int) {
        val target = JSONObject(prefs(context).getString("widget:$id", "{}")!!)
        val valid = allowed(context, target)
        val views = RemoteViews(context.packageName, R.layout.care_widget)
        val current = catalog(context)
        val dark = when (current.optString("themeMode", "system")) {
            "dark" -> true
            "light" -> false
            else -> context.resources.configuration.uiMode and android.content.res.Configuration.UI_MODE_NIGHT_MASK == android.content.res.Configuration.UI_MODE_NIGHT_YES
        }
        val palette = current.optJSONObject(if (dark) "darkPalette" else "lightPalette") ?: JSONObject()
        fun color(name: String, light: Long, night: Long = light) = palette.optLong(name, if (dark) night else light).toInt()
        fun label(key: String, fallback: Int) = current.optString(key).ifBlank { text(context, fallback) }
        val foreground = color("text", 0xff263533, 0xfff1eee8)
        val primary = color("primary", 0xff245c51, 0xff9dd7c6)
        val outline = color("outline", 0xffe3e6dd, 0xff43514f)
        val selected = color("selected", 0xffcce8df, 0xff324b45)
        val action = target.optString("action")
        val state = state(context, id)
        val busy = prefs(context).getLong("busy", 0) != 0L
        val started = prefs(context).getString(timerKey(target), "") ?: ""
        val records = JSONObject(prefs(context).getString(recordsKey(target), "{}")!!)
        val offset = records.optLong("serverOffset", 0)
        val children = current.optJSONArray("children") ?: JSONArray()
        val child = (0 until children.length()).map { children.getJSONObject(it) }.firstOrNull { it.optString("id") == target.optString("child") }
        fun tint(view: Int, value: Int) { views.setInt(view, "setColorFilter", value) }
        tint(R.id.widget_surface, if (action == "feeding") color("feeding", 0xfff8e3d5, 0xff513c34) else color("surface", 0xfffffdf9, 0xff191f22))
        tint(R.id.widget_border, outline)
        tint(R.id.widget_icon, foreground)
        for (view in listOf(R.id.widget_child, R.id.widget_action, R.id.widget_status, R.id.widget_color, R.id.widget_cream_label, R.id.widget_timer, R.id.widget_timer_label, R.id.widget_last_label, R.id.widget_last_at, R.id.widget_refresh)) views.setTextColor(view, foreground)
        views.setTextViewText(R.id.widget_child, if (valid) child?.optString("name") else text(context, R.string.widget_app_name))
        views.setTextViewText(R.id.widget_action, if (valid) current.optString(action + "Label") else text(context, R.string.widget_open_app))
        views.setImageViewResource(R.id.widget_icon, when (action) { "diaper" -> R.drawable.widget_nappy; "food" -> R.drawable.widget_food; else -> R.drawable.widget_breast })
        val open = if (valid) intent(context, target) else Intent(context, MainActivity::class.java).setAction(Intent.ACTION_MAIN)
        views.setOnClickPendingIntent(R.id.widget_title, PendingIntent.getActivity(context, id, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
        val status = state.optString("status")
        val statusResource = when {
            busy -> R.string.widget_saving
            status == "saved" -> R.string.widget_saved
            status == "pending" -> R.string.widget_pending
            status == "uncertain" -> R.string.widget_uncertain
            status == "login" -> R.string.widget_login
            status == "error" -> R.string.widget_error
            else -> R.string.widget_empty
        }
        views.setViewVisibility(R.id.widget_status, if (busy || status.isNotEmpty()) View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.widget_status, text(context, statusResource))
        views.setViewVisibility(R.id.widget_submit_wrap, if (valid && (status in listOf("saved", "uncertain") || (status == "pending" && action == "diaper"))) View.GONE else View.VISIBLE)
        views.setViewVisibility(R.id.widget_diaper_controls, if (valid && action == "diaper" && status !in listOf("saved", "pending", "uncertain", "login")) View.VISIBLE else View.GONE)
        fun command(viewId: Int, operation: String) {
            val click = Intent(context, CareWidgetProvider::class.java).setAction("org.babybuddy.preview.WIDGET_CLICK")
                .setData(Uri.parse("babybuddy-care://widget/$id/$operation")).putExtra("widgetId", id).putExtra("operation", operation)
            views.setOnClickPendingIntent(viewId, PendingIntent.getBroadcast(context, id, click, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
        }
        fun chip(view: Int, background: Int, label: String, chosen: Boolean, operation: String) {
            views.setTextViewText(view, (if (chosen) "✓ " else "") + label)
            views.setImageViewResource(background, if (chosen) R.drawable.widget_chip else R.drawable.widget_chip_outline)
            tint(background, if (chosen) selected else outline)
            views.setTextColor(view, if (chosen) color("onSelected", 0xff102e27, 0xffcce8df) else foreground)
            views.setBoolean(view, "setEnabled", !busy)
            command(view, operation)
        }
        chip(R.id.widget_wet, R.id.widget_wet_bg, current.optString("wetLabel"), state.optBoolean("wet"), "wet")
        chip(R.id.widget_solid, R.id.widget_solid_bg, current.optString("solidLabel"), state.optBoolean("solid"), "solid")
        views.setTextViewText(R.id.widget_color, current.optString("colorLabel"))
        val chosenColor = state.optString("color")
        val colors = listOf("", "black", "brown", "gray", "green", "orange", "red", "white", "yellow")
        val buttons = listOf(R.id.widget_color_none, R.id.widget_color_black, R.id.widget_color_brown, R.id.widget_color_gray, R.id.widget_color_green, R.id.widget_color_orange, R.id.widget_color_red, R.id.widget_color_white, R.id.widget_color_yellow)
        val backgrounds = listOf(R.id.widget_color_none_bg, R.id.widget_color_black_bg, R.id.widget_color_brown_bg, R.id.widget_color_gray_bg, R.id.widget_color_green_bg, R.id.widget_color_orange_bg, R.id.widget_color_red_bg, R.id.widget_color_white_bg, R.id.widget_color_yellow_bg)
        val dots = listOf(R.id.widget_color_black_dot, R.id.widget_color_brown_dot, R.id.widget_color_gray_dot, R.id.widget_color_green_dot, R.id.widget_color_orange_dot, R.id.widget_color_red_dot, R.id.widget_color_white_dot, R.id.widget_color_yellow_dot)
        val dotColors = listOf(0xff222222, 0xff795548, 0xff888888, 0xff518457, 0xffe79132, 0xffcc4444, 0xfff5f5f5, 0xffe6c341)
        for ((index, value) in colors.withIndex()) chip(buttons[index], backgrounds[index], current.optJSONObject("colors")?.optString(value) ?: value, chosenColor == value, "color:$value")
        for (index in dots.indices) tint(dots[index], dotColors[index].toInt())
        views.setTextViewText(R.id.widget_cream_label, label("creamLabel", R.string.widget_cream_label))
        chip(R.id.widget_cream_yes, R.id.widget_cream_yes_bg, label("yesLabel", R.string.widget_yes), state.optBoolean("rashCream"), "cream:yes")
        chip(R.id.widget_cream_no, R.id.widget_cream_no_bg, label("noLabel", R.string.widget_no), !state.optBoolean("rashCream"), "cream:no")
        command(R.id.widget_reset, "reset"); command(R.id.widget_refresh, "refresh")
        views.setContentDescription(R.id.widget_refresh, text(context, R.string.widget_refresh))
        views.setTextViewText(R.id.widget_reset, text(context, R.string.widget_new))
        views.setViewVisibility(R.id.widget_reset_wrap, if (valid && (status in listOf("saved", "uncertain") || (status == "pending" && action == "diaper"))) View.VISIBLE else View.GONE)
        tint(R.id.widget_reset_bg, outline); views.setTextColor(R.id.widget_reset, primary)
        views.setViewVisibility(R.id.widget_refresh, if (valid && action != "food") View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_timer, if (valid && action == "feeding") View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_timer_label, if (valid && action == "feeding") View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.widget_timer_label, label("elapsedLabel", R.string.widget_elapsed_label))
        if (started.isNotEmpty()) {
            try {
                val stop = prefs(context).getString("timer-stop:" + target.optString("scope") + ":" + target.optString("child"), "") ?: ""
                val start = java.time.Instant.parse(started).toEpochMilli()
                val duration = if (stop.isNotEmpty()) java.time.Instant.parse(stop).toEpochMilli() - start else System.currentTimeMillis() - (start - offset)
                views.setChronometer(R.id.widget_timer, SystemClock.elapsedRealtime() - duration.coerceAtLeast(0), "%s", stop.isEmpty())
            } catch (_: Exception) { }
        } else { views.setChronometer(R.id.widget_timer, SystemClock.elapsedRealtime(), "%s", false); views.setTextViewText(R.id.widget_timer, "00:00:00") }
        views.setViewVisibility(R.id.widget_last_group, if (valid && action in listOf("feeding", "diaper")) View.VISIBLE else View.GONE)
        val lastKey = if (action == "feeding") "feedingLast" else "diaperLast"
        val serverLast = if (records.has(lastKey) && !records.isNull(lastKey)) records.optLong(lastKey) else null
        val deviceLast = serverLast?.minus(offset)
        val now = System.currentTimeMillis()
        val last = deviceLast?.takeIf { it <= now }
        val minutes = records.optDouble(if (action == "feeding") "feedingMinutes" else "diaperMinutes", 0.0)
        views.setTextViewText(R.id.widget_last_label, if (action == "feeding") label("sinceFeedingLabel", R.string.widget_since_feeding) else label("sinceDiaperLabel", R.string.widget_since_diaper))
        views.setViewVisibility(R.id.widget_last_elapsed, if (last != null) View.VISIBLE else View.GONE)
        if (last != null) {
            views.setChronometer(R.id.widget_last_elapsed, SystemClock.elapsedRealtime() - (now - last), "%s", true)
            val intervalState = WidgetInterval.state(last, minutes, now)
            views.setTextColor(R.id.widget_last_elapsed, when (intervalState) { 1 -> color("warning", 0xff8a6500, 0xffffd54f); 2 -> color("overdue", 0xffb3261e, 0xffff8a80); else -> primary })
            val locale = java.util.Locale.forLanguageTag(current.optString("language", "en"))
            views.setTextViewText(R.id.widget_last_at, java.text.DateFormat.getDateTimeInstance(java.text.DateFormat.SHORT, java.text.DateFormat.SHORT, locale).format(java.util.Date(serverLast!!)))
        } else views.setTextViewText(R.id.widget_last_at, text(context, if (records.has(lastKey)) R.string.widget_no_record else R.string.widget_refresh_history))
        WidgetInterval.schedule(context, id, if (valid && action in listOf("feeding", "diaper")) last else null, minutes, now)
        val label = when {
            !valid -> text(context, R.string.widget_open_app)
            action == "food" -> current.optString("foodLabel")
            action == "diaper" -> current.optString("saveLabel")
            started.isEmpty() -> current.optString("startLabel")
            else -> current.optString("stopLabel")
        }
        views.setTextViewText(R.id.widget_submit, label)
        views.setImageViewResource(R.id.widget_submit_bg, R.drawable.widget_button)
        tint(R.id.widget_submit_bg, primary); views.setTextColor(R.id.widget_submit, color("onPrimary", 0xffffffff, 0xff00382e))
        val enabled = !valid || (!busy && (action != "diaper" || (state.optBoolean("wet") || state.optBoolean("solid"))) && status !in listOf("saved", "uncertain", "login") && (status != "pending" || (action == "feeding" && started.isNotEmpty())))
        views.setBoolean(R.id.widget_submit, "setEnabled", enabled)
        if (!enabled) { tint(R.id.widget_submit_bg, outline); views.setTextColor(R.id.widget_submit, foreground) }
        if (!valid || action == "food" || (action == "feeding" && started.isNotEmpty())) {
            val launch = if (valid) intent(context, JSONObject(target.toString()).put("timerStart", started).put("stoppedAt", "capture")) else open
            views.setOnClickPendingIntent(R.id.widget_submit, PendingIntent.getActivity(context, id + 100000, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
        } else command(R.id.widget_submit, if (action == "feeding") "start" else "saveDiaper")
        AppWidgetManager.getInstance(context).updateAppWidget(id, views)
    }
    fun pin(context: Context, data: Map<*, *>): Boolean {
        val target = JSONObject(data)
        if (!allowed(context, target)) return false
        if (target.optString("action") == "child") {
            val manager = context.getSystemService(ShortcutManager::class.java)
            if (!manager.isRequestPinShortcutSupported) return false
            val id = UUID.nameUUIDFromBytes((target.getString("scope") + ":" + target.getString("child")).toByteArray()).toString()
            return manager.requestPinShortcut(ShortcutInfo.Builder(context, id)
                .setShortLabel(target.getString("name"))
                .setIcon(Icon.createWithResource(context, R.mipmap.ic_launcher))
                .setIntent(intent(context, target)).build(), null)
        }
        if (target.optString("action") !in listOf("feeding", "diaper", "food")) return false
        val manager = AppWidgetManager.getInstance(context)
        if (!manager.isRequestPinAppWidgetSupported) return false
        // Each pending request owns its target, including when requests overlap.
        val callback = Intent(context, CareWidgetProvider::class.java)
            .setAction("org.babybuddy.preview.PIN_CARE_WIDGET")
            .setData(Uri.parse("babybuddy-care://pin/" + UUID.randomUUID()))
            .putExtra("target", target.toString())
        val pending = PendingIntent.getBroadcast(context, 0, callback, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE)
        return manager.requestPinAppWidget(ComponentName(context, provider(target.optString("action"))), null, pending)
    }
}

open class CareWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) { ids.forEach { CareWidgets.update(context, it) } }
    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) { CareWidgets.update(context, id) }
    override fun onDeleted(context: Context, ids: IntArray) { ids.forEach { CareWidgets.delete(context, it) } }
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == "org.babybuddy.preview.WIDGET_REPAINT") CareWidgets.update(context, intent.getIntExtra("widgetId", -1))
        if (intent.action in listOf(Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_CONFIGURATION_CHANGED, Intent.ACTION_MY_PACKAGE_REPLACED)) { CareWidgets.updateAll(context); WidgetSync.schedule(context) }
        if (intent.action == "org.babybuddy.preview.WIDGET_CLICK") {
            CareWidgets.click(context, intent.getIntExtra("widgetId", -1), intent.getStringExtra("operation") ?: "")
        }
        if (intent.action == "org.babybuddy.preview.PIN_CARE_WIDGET") {
            val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
            val target = intent.getStringExtra("target") ?: return
            if (id != AppWidgetManager.INVALID_APPWIDGET_ID) CareWidgets.save(context, id, JSONObject(target))
        }
    }
}

class FeedingWidgetProvider : CareWidgetProvider()
class DiaperWidgetProvider : CareWidgetProvider()
class FoodWidgetProvider : CareWidgetProvider()

class CareWidgetConfigureActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        if (id == AppWidgetManager.INVALID_APPWIDGET_ID) { finish(); return }
        val providerName = AppWidgetManager.getInstance(this).getAppWidgetInfo(id)?.provider?.className
        val widgetAction = when (providerName) {
            DiaperWidgetProvider::class.java.name -> "diaper"
            FoodWidgetProvider::class.java.name -> "food"
            else -> "feeding"
        }
        val data = CareWidgets.catalog(this)
        val layout = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(32, 32, 32, 32) }
        layout.addView(TextView(this).apply { text = CareWidgets.text(this@CareWidgetConfigureActivity, R.string.widget_choose); textSize = 22f })
        val children = data.optJSONArray("children") ?: JSONArray()
        if (children.length() == 0) {
            layout.addView(Button(this).apply {
                text = CareWidgets.text(this@CareWidgetConfigureActivity, R.string.widget_open_app)
                setOnClickListener { startActivity(Intent(this@CareWidgetConfigureActivity, MainActivity::class.java)); finish() }
            })
        }
        for (index in 0 until children.length()) {
            val child = children.getJSONObject(index)
            layout.addView(TextView(this).apply { text = child.getString("name"); textSize = 20f })
            for (action in listOf(widgetAction)) {
                layout.addView(Button(this).apply {
                    text = data.getString(action + "Label")
                    setOnClickListener {
                        CareWidgets.save(this@CareWidgetConfigureActivity, id, JSONObject().put("scope", data.getString("scope")).put("child", child.getString("id")).put("action", action))
                        setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id))
                        finish()
                    }
                })
            }
        }
        setContentView(ScrollView(this).apply { addView(layout) })
    }
}
