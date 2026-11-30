package org.babybuddy.preview.babybuddy_mobile

import java.io.File
import java.io.ByteArrayInputStream
import java.io.InputStream
import org.junit.Assert.*
import org.junit.Test

class NoteFilesTest {
    @Test fun copiesSelectedBytesAndRejectsEmptyOrOversizedFiles() {
        val root = kotlin.io.path.createTempDirectory("note-files").toFile()
        try {
            val target = File(root, "fixture")
            assertEquals(3L, NoteFiles.copyBounded(ByteArrayInputStream(byteArrayOf(1,2,3)), target))
            assertArrayEquals(byteArrayOf(1,2,3), target.readBytes())
            try { NoteFiles.copyBounded(ByteArrayInputStream(byteArrayOf()), target); fail() } catch (_: IllegalArgumentException) {}
            assertFalse(target.exists())
            val endless = object : InputStream() {
                override fun read() = 0
                override fun read(bytes: ByteArray, offset: Int, length: Int) = length
            }
            try { NoteFiles.copyBounded(endless, target); fail() } catch (_: IllegalArgumentException) {}
            assertFalse(target.exists())
        } finally { root.deleteRecursively() }
    }
    @Test fun fileAccessIsConfinedToThePrivateDirectory() {
        val root = kotlin.io.path.createTempDirectory("note-paths").toFile()
        try {
            assertEquals(File(root, "a").canonicalFile, NoteFiles.child(root, File(root,"a").path))
            try { NoteFiles.child(root, File(root,"../outside").path); fail() } catch (_: IllegalArgumentException) {}
            try { NoteFiles.child(root, root.path); fail() } catch (_: IllegalArgumentException) {}
        } finally { root.deleteRecursively() }
    }
}

@org.junit.runner.RunWith(org.robolectric.RobolectricTestRunner::class)
@org.robolectric.annotation.Config(sdk = [33], application = android.app.Application::class)
class NoteFilesPickerTest {
    @Test fun pickerUsesDocumentAccessAndCancellationReturnsNoFiles() {
        val controller = org.robolectric.Robolectric.buildActivity(android.app.Activity::class.java).setup()
        val activity = controller.get()
        val files = NoteFiles(activity)
        var response: Any? = null
        val result = object : io.flutter.plugin.common.MethodChannel.Result {
            override fun success(value: Any?) { response = value }
            override fun error(code: String, message: String?, details: Any?) { fail(code) }
            override fun notImplemented() { fail() }
        }
        try {
            files.handle(io.flutter.plugin.common.MethodCall("pick", null), result)
            val request = org.robolectric.Shadows.shadowOf(activity).nextStartedActivityForResult
            assertEquals(android.content.Intent.ACTION_OPEN_DOCUMENT, request.intent.action)
            assertTrue(request.intent.hasCategory(android.content.Intent.CATEGORY_OPENABLE))
            assertTrue(request.intent.getBooleanExtra(android.content.Intent.EXTRA_ALLOW_MULTIPLE, false))
            assertEquals(NoteFiles.REQUEST, request.requestCode)
            files.onResult(NoteFiles.REQUEST, android.app.Activity.RESULT_CANCELED, null)
            assertEquals(emptyList<Any>(), response)
        } finally { files.close(); controller.pause().stop().destroy() }
    }
}
