package org.babybuddy.preview.babybuddy_mobile

import android.app.Application
import android.app.job.JobScheduler
import org.json.JSONObject
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], application = Application::class)
class WidgetSyncTest {
    private lateinit var app: Application
    private var widgetId = -1
    private val target = JSONObject().put("scope", "server|parent").put("child", "1").put("action", "diaper")
    @Before fun setup() {
        app = RuntimeEnvironment.getApplication()
        app.getSharedPreferences("care_widgets", 0).edit().clear().commit()
        CareWidgets.sync(app, mapOf("scope" to "server|parent", "supportsCareEvents" to true, "children" to listOf(mapOf("id" to "1", "name" to "Child"))))
        widgetId = shadowOf(android.appwidget.AppWidgetManager.getInstance(app)).createWidget(CareWidgetProvider::class.java, R.layout.care_widget)
        CareWidgets.save(app, widgetId, target)
    }
    private fun payload(generation: Any? = CareWidgets.syncTargets(app)["generation"], observed: Long = 1000L) = mapOf(
        "scope" to "server|parent", "child" to "1", "generation" to generation,
        "result" to mapOf("startedAt" to null, "records" to mapOf("observedAt" to observed, "diaperLast" to observed)))
    @Test fun periodicRecoveryAndLogoutCancellation() {
        val scheduler = app.getSystemService(JobScheduler::class.java)
        assertNotNull(scheduler.getPendingJob(WidgetSync.JOB_ID))
        assertTrue(scheduler.getPendingJob(WidgetSync.JOB_ID)!!.isPersisted)
        assertEquals(15 * 60 * 1000L, scheduler.getPendingJob(WidgetSync.JOB_ID)!!.intervalMillis)
        CareWidgets.clear(app)
        assertNull(scheduler.getPendingJob(WidgetSync.JOB_ID))
        assertFalse(CareWidgets.applyBackground(app, payload()))
    }
    @Test fun staleReadNeverOverwritesNewLocalAction() {
        val old = payload()
        CareWidgets.setBusy(app, target, true)
        assertFalse(CareWidgets.applyBackground(app, old))
        CareWidgets.setBusy(app, target, false)
        assertFalse(CareWidgets.applyBackground(app, old))
        assertTrue(CareWidgets.applyBackground(app, payload()))
        assertFalse(CareWidgets.applyBackground(app, payload(observed = 500L)))
        val data = JSONObject(app.getSharedPreferences("care_widgets", 0).getString("records:server|parent:1", "{}")!!)
        assertEquals(1000L, data.getLong("diaperLast"))
    }
    @Test fun deletingLastWidgetStopsRecoveryAndScopesTargets() {
        val targets = CareWidgets.syncTargets(app)["targets"] as List<*>
        assertEquals(1, targets.size)
        CareWidgets.delete(app, widgetId)
        assertNull(app.getSystemService(JobScheduler::class.java).getPendingJob(WidgetSync.JOB_ID))
    }
    @Test fun interruptedWriteRemainsUncertainButDoesNotBlockFutureReads() {
        val prefs = app.getSharedPreferences("care_widgets", 0)
        val work = JSONObject(target.toString()).put("widgetId", widgetId).put("operation", "saveDiaper")
        CareWidgets.setBusy(app, work, true)
        prefs.edit().putLong("busy", System.currentTimeMillis() - 120000).commit()
        val old = payload()
        assertFalse(CareWidgets.applyBackground(app, old))
        assertTrue(CareWidgets.applyBackground(app, payload()))
        assertEquals("uncertain", JSONObject(prefs.getString("state:$widgetId", "{}")!!).getString("status"))
    }
    @Test fun removedChildCompletionReleasesOnlyItsOwnBusyState() {
        CareWidgets.setBusy(app, target, true)
        CareWidgets.sync(app, mapOf("scope" to "server|parent", "children" to emptyList<Map<String,String>>()))
        CareWidgets.complete(app, target, null, true, false)
        assertEquals(0L, app.getSharedPreferences("care_widgets", 0).getLong("busy", -1))
        val other = JSONObject().put("scope", "other|parent").put("child", "2")
        CareWidgets.setBusy(app, other, true)
        CareWidgets.complete(app, target, null, true, false)
        assertTrue(app.getSharedPreferences("care_widgets", 0).getLong("busy", 0) > 0)
    }
    @Test fun oldBackendUsesScheduledReadsWithoutLiveService() {
        shadowOf(app).nextStartedService
        CareWidgets.sync(app, mapOf("scope" to "server|parent", "supportsCareEvents" to false, "children" to listOf(mapOf("id" to "1", "name" to "Child"))))
        WidgetSync.start(app)
        assertNull(shadowOf(app).nextStartedService)
        assertNotNull(app.getSystemService(JobScheduler::class.java).getPendingJob(WidgetSync.JOB_ID))
    }
    @Test fun logoutRejectsLateWriteCompletionAndClearsBusy() {
        CareWidgets.setBusy(app, target, true)
        CareWidgets.clear(app)
        CareWidgets.complete(app, target, JSONObject().put("saved", true), false, false)
        assertEquals(0L, app.getSharedPreferences("care_widgets", 0).getLong("busy", -1))
    }
}
