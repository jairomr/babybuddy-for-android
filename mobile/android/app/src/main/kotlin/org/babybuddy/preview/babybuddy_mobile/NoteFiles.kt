package org.babybuddy.preview.babybuddy_mobile

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.InputStream
import java.util.UUID
import java.util.concurrent.Executors

/** Selected documents are copied privately, so drafts survive provider revocation. */
class NoteFiles(private val activity: Activity) {
    private var pending: MethodChannel.Result? = null
    private val executor = Executors.newSingleThreadExecutor()
    fun close() { executor.shutdown() }
    companion object {
        const val REQUEST = 702
        const val MAX_BYTES = 10_000_000L
        fun copyBounded(input: InputStream, target: File): Long {
            var total = 0L
            try {
                input.use { source -> target.outputStream().use { output ->
                    val buffer = ByteArray(65536)
                    while (true) {
                        val read = source.read(buffer)
                        if (read < 0) break
                        total += read
                        require(total <= MAX_BYTES) { "file_limit" }
                        output.write(buffer, 0, read)
                    }
                } }
                require(total > 0) { "file_empty" }
                return total
            } catch (e: Exception) { target.delete(); throw e }
        }
        fun child(root: File, path: String): File {
            val file = File(path).canonicalFile
            require(file.path.startsWith(root.canonicalPath + File.separator)) { "invalid_path" }
            return file
        }
    }
    private val drafts get() = File(activity.filesDir, "note-drafts").apply { mkdirs() }
    private val downloads get() = File(activity.cacheDir, "note-downloads").apply { mkdirs() }
    private fun safeName(value: String) = value.substringAfterLast('/').substringAfterLast('\\')
        .replace(Regex("[\\p{Cntrl}]"), "_").take(180).let { if (it.isBlank() || it == "." || it == "..") "attachment" else it }
    fun handle(call: io.flutter.plugin.common.MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "pick" -> {
                    if (pending != null) { result.error("busy", "Picker already open", null); return }
                    pending = result
                    activity.startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT)
                        .addCategory(Intent.CATEGORY_OPENABLE).setType("*/*")
                        .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true), REQUEST)
                }
                "remove" -> {
                    child(drafts, call.arguments as String).delete()
                    result.success(null)
                }
                "downloadPath" -> {
                    downloads.listFiles()?.filter { it.lastModified() < System.currentTimeMillis() - 86400000L }?.forEach { it.deleteRecursively() }
                    val folder = File(downloads, UUID.randomUUID().toString()).apply { mkdirs() }
                    result.success(File(folder, safeName(call.arguments as String)).path)
                }
                "open" -> {
                    val file = child(downloads, call.arguments as String)
                    require(file.isFile)
                    val uri = FileProvider.getUriForFile(activity, activity.packageName + ".note-files", file)
                    val mime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(file.extension.lowercase()) ?: "application/octet-stream"
                    activity.startActivity(Intent(Intent.ACTION_VIEW).setDataAndType(uri, mime)
                        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            if (call.method == "pick") pending = null
            result.error("file_unavailable", "Cannot access file", null)
        }
    }
    fun onResult(request: Int, code: Int, data: Intent?) {
        if (request != REQUEST) return
        val result = pending ?: return
        pending = null
        if (code != Activity.RESULT_OK) { result.success(emptyList<Any>()); return }
        val uris = mutableListOf<Uri>()
        data?.clipData?.let { clip -> for (index in 0 until clip.itemCount) uris.add(clip.getItemAt(index).uri) }
        if (uris.isEmpty()) data?.data?.let { uris.add(it) }
        if (uris.size > 20) { result.error("file_limit", "At most 20 files", null); return }
        executor.execute {
            val copied = mutableListOf<File>()
            try {
                var totalSize = 0L
                val rows = uris.distinct().map { uri ->
                    require(uri.scheme == "content")
                    var name = "attachment"
                    activity.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE), null, null, null)?.use { cursor ->
                        if (cursor.moveToFirst()) {
                            val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                            if (nameIndex >= 0) name = safeName(cursor.getString(nameIndex) ?: name)
                            val sizeIndex = cursor.getColumnIndex(OpenableColumns.SIZE)
                            if (sizeIndex >= 0 && !cursor.isNull(sizeIndex)) require(cursor.getLong(sizeIndex) <= MAX_BYTES)
                        }
                    }
                    val folder = File(drafts, UUID.randomUUID().toString()).apply { mkdirs() }
                    val file = File(folder, name)
                    copied.add(file)
                    val size = copyBounded(activity.contentResolver.openInputStream(uri) ?: error("missing_file"), file)
                    totalSize += size
                    require(totalSize <= 90_000_000L) { "total_limit" }
                    mapOf("path" to file.path, "name" to name, "size" to size)
                }
                activity.runOnUiThread { result.success(rows) }
            } catch (e: Exception) {
                copied.forEach { it.delete() }
                activity.runOnUiThread { result.error("file_limit", "Files must be nonempty and at most 10 MB", null) }
            }
        }
    }
}
