package org.babybuddy.preview.babybuddy_mobile

import android.app.Application
import android.content.Intent
import org.json.JSONObject
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33], application = Application::class)
class CareWidgetsTest {
    private lateinit var app: Application
    private fun target() = JSONObject().put("scope", "server|parent").put("child", "1").put("action", "diaper")
    @Before fun setup() {
        app = RuntimeEnvironment.getApplication()
        app.getSharedPreferences("care_widgets", 0).edit().clear().commit()
        CareWidgets.sync(app, mapOf("scope" to "server|parent", "supportsCareEvents" to true, "children" to listOf(mapOf("id" to "1", "name" to "Child"))))
    }
    private fun saveWidget(id: Int) {
        CareWidgets.save(app, id, target())
        val started = shadowOf(app).nextStartedService
        if (CareWidgets.catalog(app).optBoolean("supportsCareEvents")) assertEquals(WidgetSyncService::class.java.name, started.component!!.className)
        else assertNull(started)
    }
    @Test fun accountIsolationAndLogoutInvalidateOldWidgets() {
        assertTrue(CareWidgets.allowed(app, target()))
        assertFalse(CareWidgets.allowed(app, target().put("scope", "server|other")))
        assertFalse(CareWidgets.allowed(app, target().put("child", "2")))
        CareWidgets.clear(app)
        assertFalse(CareWidgets.allowed(app, target()))
    }
    @Test fun explicitLaunchPreservesChildAndAction() {
        val data = CareWidgets.target(CareWidgets.intent(app, target()))!!
        assertEquals("1", data["child"])
        assertEquals("diaper", data["action"])
        assertNull(CareWidgets.target(Intent()))
        assertNull(CareWidgets.target(CareWidgets.intent(app, target().put("action", "delete"))))
    }
    @Test fun diaperSelectionIsLocalAndDoubleTapStartsOnlyOneWork() {
        val id = shadowOf(android.appwidget.AppWidgetManager.getInstance(app)).createWidget(CareWidgetProvider::class.java, R.layout.care_widget)
        saveWidget(id)
        CareWidgets.click(app, id, "wet")
        CareWidgets.click(app, id, "solid")
        CareWidgets.click(app, id, "color:black")
        CareWidgets.click(app, id, "cream:yes")
        assertNull(shadowOf(app).nextStartedService)
        CareWidgets.click(app, id, "saveDiaper")
        CareWidgets.click(app, id, "saveDiaper")
        val work = JSONObject(shadowOf(app).nextStartedService.getStringExtra("target")!!)
        assertTrue(work.getBoolean("wet")); assertTrue(work.getBoolean("solid"))
        assertEquals("black", work.getString("color"))
        assertTrue(work.getBoolean("rashCream"))
        assertNull(shadowOf(app).nextStartedService)
        CareWidgets.complete(app, work, JSONObject().put("saved", true), false, false)
        CareWidgets.click(app, id, "saveDiaper")
        assertNull(shadowOf(app).nextStartedService)
    }
    @Test fun pendingOfflineSaveKeepsOneIntentAndPreventsAnotherSubmission() {
        val id = shadowOf(android.appwidget.AppWidgetManager.getInstance(app)).createWidget(CareWidgetProvider::class.java, R.layout.care_widget)
        saveWidget(id)
        CareWidgets.click(app, id, "wet")
        CareWidgets.click(app, id, "saveDiaper")
        val work = JSONObject(shadowOf(app).nextStartedService.getStringExtra("target")!!)
        assertNotNull(java.util.UUID.fromString(work.getString("operationKey")))
        CareWidgets.complete(app, work, JSONObject().put("saved", true).put("pending", true), false, false)
        CareWidgets.click(app, id, "saveDiaper")
        assertNull(shadowOf(app).nextStartedService)
        val root = shadowOf(android.appwidget.AppWidgetManager.getInstance(app)).getViewFor(id)
        assertEquals(app.getString(R.string.widget_pending), root.findViewById<android.widget.TextView>(R.id.widget_status).text.toString())
    }
    @Test fun pendingFeedingStartKeepsTheStopShortcutEnabled() {
        val manager = shadowOf(android.appwidget.AppWidgetManager.getInstance(app))
        val id = manager.createWidget(CareWidgetProvider::class.java, R.layout.care_widget)
        CareWidgets.save(app, id, target().put("action", "feeding"))
        shadowOf(app).nextStartedService
        val work = target().put("action", "feeding").put("widgetId", id)
        CareWidgets.complete(app, work, JSONObject().put("startedAt", "2026-12-05T12:00:00Z").put("pending", true), false, false)
        val root = manager.getViewFor(id)
        assertTrue(root.findViewById<android.widget.Button>(R.id.widget_submit).isEnabled)
        assertEquals(android.view.View.VISIBLE, root.findViewById<android.view.View>(R.id.widget_submit_wrap).visibility)
    }
    @Test fun unknownResultDoesNotAutomaticallyRetry() {
        val id = shadowOf(android.appwidget.AppWidgetManager.getInstance(app)).createWidget(CareWidgetProvider::class.java, R.layout.care_widget)
        saveWidget(id)
        CareWidgets.click(app, id, "wet")
        CareWidgets.complete(app, target().put("widgetId", id), null, true, false)
        CareWidgets.click(app, id, "saveDiaper")
        assertNull(shadowOf(app).nextStartedService)
    }
    @Test
    @org.robolectric.annotation.GraphicsMode(org.robolectric.annotation.GraphicsMode.Mode.NATIVE)
    fun remoteViewsRenderControlsAndRetainSelectionAfterRecreation() {
        val catalog = mutableMapOf<String, Any>("scope" to "server|parent", "children" to listOf(mapOf("id" to "1", "name" to "Criança de teste")), "language" to "pt-BR", "feedingLabel" to "Alimentação", "diaperLabel" to "Troca de fralda", "foodLabel" to "Comida", "wetLabel" to "Xixi", "solidLabel" to "Cocô", "colorLabel" to "Cor", "colors" to mapOf("" to "Não registrada", "black" to "Preta"), "saveLabel" to "Salvar", "startLabel" to "Iniciar", "stopLabel" to "Parar", "elapsedLabel" to "Tempo da alimentação", "creamLabel" to "Passou pomada para assadura?", "yesLabel" to "Sim", "noLabel" to "Não", "sinceFeedingLabel" to "Desde o fim da última alimentação", "sinceDiaperLabel" to "Desde a última troca")
        catalog["colors"] = mapOf("" to "Não registrada", "black" to "Preta", "brown" to "Marrom", "gray" to "Cinza", "green" to "Verde", "orange" to "Laranja", "red" to "Vermelha", "white" to "Branca", "yellow" to "Amarela")
        val palettesFile = java.io.File("../../build/widget-palettes.json")
        if (palettesFile.exists()) {
            val palettes = JSONObject(palettesFile.readText())
            for (key in listOf("lightPalette", "darkPalette")) catalog[key] = palettes.getJSONObject(key)
        }
        CareWidgets.sync(app, catalog)
        val manager = shadowOf(android.appwidget.AppWidgetManager.getInstance(app))
        val id = manager.createWidget(CareWidgetProvider::class.java, R.layout.care_widget)
        saveWidget(id)
        CareWidgets.click(app, id, "wet")
        manager.reconstructWidgetViewAsIfPhoneWasRotated(id)
        val root = manager.getViewFor(id)
        assertEquals("✓ Xixi", root.findViewById<android.widget.Button>(R.id.widget_wet).text.toString())
        assertTrue(root.findViewById<android.widget.Button>(R.id.widget_submit).isEnabled)
        val directory = java.io.File("../build/widget-previews").apply { mkdirs() }
        fun render(name: String, heightDp: Int) {
            val view = manager.getViewFor(id)
            val density = app.resources.displayMetrics.density
            val width = (300 * density).toInt(); val height = (heightDp * density).toInt()
            view.measure(android.view.View.MeasureSpec.makeMeasureSpec(width, android.view.View.MeasureSpec.EXACTLY), android.view.View.MeasureSpec.makeMeasureSpec(height, android.view.View.MeasureSpec.EXACTLY))
            view.layout(0, 0, width, height)
            val bitmap = android.graphics.Bitmap.createBitmap(width, height, android.graphics.Bitmap.Config.ARGB_8888)
            view.draw(android.graphics.Canvas(bitmap))
            java.io.FileOutputStream(java.io.File(directory, name + ".png")).use { bitmap.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, it) }
            bitmap.recycle()
        }
        val now = System.currentTimeMillis()
        CareWidgets.records(app, mapOf("scope" to "server|parent", "child" to "1", "records" to mapOf("feedingLast" to now - 100 * 60000, "diaperLast" to now - 125 * 60000, "feedingMinutes" to 120, "diaperMinutes" to 120, "serverOffset" to 0)))
        CareWidgets.click(app, id, "color:yellow")
        CareWidgets.click(app, id, "cream:yes")
        for (mode in listOf("light", "dark")) {
            catalog["themeMode"] = mode
            CareWidgets.sync(app, catalog)
            saveWidget(id)
            render("diaper-" + mode, 550)
            assertEquals(if (mode == "dark") 0xffff8a80.toInt() else 0xffb3261e.toInt(), manager.getViewFor(id).findViewById<android.widget.Chronometer>(R.id.widget_last_elapsed).currentTextColor)
            CareWidgets.save(app, id, target().put("action", "feeding"))
            render("feeding-" + mode, 310)
            assertEquals(if (mode == "dark") 0xffffd54f.toInt() else 0xff8a6500.toInt(), manager.getViewFor(id).findViewById<android.widget.Chronometer>(R.id.widget_last_elapsed).currentTextColor)
            CareWidgets.save(app, id, target().put("action", "food"))
            render("food-" + mode, 128)
        }
        CareWidgets.clear(app)
        assertTrue(manager.getViewFor(id).findViewById<android.widget.Button>(R.id.widget_submit).isEnabled)
    }

    @Test fun intervalBoundariesAndLocalRepaintDoNotDependOnNotifications() {
        val now = System.currentTimeMillis()
        assertEquals(0, WidgetInterval.state(null, 100.0, now))
        assertEquals(0, WidgetInterval.state(now - 9000000, null, now))
        assertEquals(0, WidgetInterval.state(now - 79 * 60000, 100.0, now))
        assertEquals(1, WidgetInterval.state(now - 80 * 60000, 100.0, now))
        assertEquals(1, WidgetInterval.state(now - 100 * 60000, 100.0, now))
        assertEquals(2, WidgetInterval.state(now - 100 * 60000 - 1, 100.0, now))
        WidgetInterval.schedule(app, 77, now - 70 * 60000, 100.0, now)
        val alarms = shadowOf(app.getSystemService(android.app.AlarmManager::class.java))
        assertEquals(1, alarms.scheduledAlarms.size)
        WidgetInterval.cancel(app, 77)
        assertEquals(0, alarms.scheduledAlarms.size)
    }

    @Test fun lateReadCannotReplaceConfirmedRecordButNewerDeletionCanClearIt() {
        fun records(observed: Long, last: Long?) = CareWidgets.records(app, mapOf("scope" to "server|parent", "child" to "1", "records" to mapOf("observedAt" to observed, "diaperLast" to last)))
        records(20, 15)
        records(10, 5)
        var cache = JSONObject(app.getSharedPreferences("care_widgets", 0).getString("records:server|parent:1", "{}")!!)
        assertEquals(15, cache.getLong("diaperLast"))
        records(30, null)
        cache = JSONObject(app.getSharedPreferences("care_widgets", 0).getString("records:server|parent:1", "{}")!!)
        assertTrue(cache.isNull("diaperLast"))
    }

    @Test fun oldWidgetCatalogGetsLabelsForNewControls() {
        val manager = shadowOf(android.appwidget.AppWidgetManager.getInstance(app))
        val id = manager.createWidget(CareWidgetProvider::class.java, R.layout.care_widget)
        saveWidget(id)
        val root = manager.getViewFor(id)
        assertEquals("Used diaper rash cream?", root.findViewById<android.widget.TextView>(R.id.widget_cream_label).text.toString())
        assertEquals("Yes", root.findViewById<android.widget.Button>(R.id.widget_cream_yes).text.toString())
        assertEquals("Since the last diaper change", root.findViewById<android.widget.TextView>(R.id.widget_last_label).text.toString())
    }

}
