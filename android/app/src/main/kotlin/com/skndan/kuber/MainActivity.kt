package com.skndan.kuber

import android.net.Uri
import android.os.Environment
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import androidx.core.net.toUri

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.kuber.native/native"



    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                // Handle method calls from Flutter if needed
                when (call.method) {
                    "dumpAllSmsToFile" -> dumpAllSmsToFile(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun dumpAllSmsToFile(result: MethodChannel.Result) {
        val uri = "content://sms/inbox".toUri()
        val cursor = contentResolver.query(uri, null, null, null, null)
        val timestamp = System.currentTimeMillis()
        val fileName = "kuber_all_sms_dump_${timestamp}.txt"
        val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        val file = File(downloadsDir, fileName)

        cursor?.let {
            while (it.moveToNext()) {
                val address = it.getString(it.getColumnIndexOrThrow("address"))
                val body = it.getString(it.getColumnIndexOrThrow("body"))
                val content = "From: $address\nMessage: $body\n\n"

                file.appendText(content)
            }
            it.close()
        }

        result.success("written")
    }
}
