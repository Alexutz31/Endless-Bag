package com.endlessbag.endless_bag

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var exportBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "endless_bag/backup_files"
        ).setMethodCallHandler { call, result ->
            if (call.method != "save" && call.method != "saveCsv" && call.method != "open") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            if (pending != null) {
                result.error("busy", null, null)
                return@setMethodCallHandler
            }

            val saving = call.method != "open"
            val csv = call.method == "saveCsv"
            val bytes = call.argument<ByteArray>("bytes")
            if (saving && (bytes == null || bytes.size > MAX_BYTES)) {
                result.error("invalid_backup", null, null)
                return@setMethodCallHandler
            }

            val intent = Intent(
                if (saving) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT
            ).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                // Some document providers report JSON files as a generic type.
                type = when {
                    csv -> "text/csv"
                    saving -> "application/json"
                    else -> "*/*"
                }
                if (saving) {
                    val filename = if (csv) "endless-bag-transactions.csv" else "endless-bag-backup.json"
                    putExtra(Intent.EXTRA_TITLE, filename)
                }
            }
            pending = result
            exportBytes = bytes
            try {
                startActivityForResult(intent, BACKUP_REQUEST)
            } catch (_: Exception) {
                finishBackup { it.error("picker_unavailable", null, null) }
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != BACKUP_REQUEST || pending == null) return

        if (resultCode != Activity.RESULT_OK) {
            finishBackup { it.success(null) }
            return
        }
        val uri = data?.data
        if (uri == null) {
            finishBackup { it.error("file_unavailable", null, null) }
            return
        }

        val bytes = exportBytes
        thread(name = "endless-backup-file") {
            try {
                val value: Any = if (bytes != null) {
                    val output = contentResolver.openOutputStream(uri, "wt")
                        ?: throw IOException("Missing output stream")
                    output.use { it.write(bytes) }
                    true
                } else {
                    val input = contentResolver.openInputStream(uri)
                        ?: throw IOException("Missing input stream")
                    input.use { stream ->
                        val buffer = ByteArray(8192)
                        val contents = ByteArrayOutputStream()
                        while (true) {
                            val count = stream.read(buffer)
                            if (count < 0) break
                            if (contents.size() + count > MAX_BYTES) throw BackupTooLarge()
                            contents.write(buffer, 0, count)
                        }
                        contents.toByteArray()
                    }
                }
                runOnUiThread { finishBackup { it.success(value) } }
            } catch (_: BackupTooLarge) {
                runOnUiThread { finishBackup { it.error("invalid_backup", null, null) } }
            } catch (_: Exception) {
                runOnUiThread { finishBackup { it.error("file_unavailable", null, null) } }
            }
        }
    }

    private fun finishBackup(reply: (MethodChannel.Result) -> Unit) {
        val result = pending ?: return
        pending = null
        exportBytes = null
        reply(result)
    }

    private class BackupTooLarge : IOException()

    companion object {
        private const val BACKUP_REQUEST = 5201
        private const val MAX_BYTES = 25 * 1024 * 1024
    }
}
