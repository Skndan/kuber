package com.skndan.kuber

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

object NotificationSampleStore {
    private const val FILE = "notification_probe.jsonl"

    private fun file(context: Context) = File(context.noBackupFilesDir, FILE)
    private fun prefs(context: Context) =
        context.getSharedPreferences("notification_probe", Context.MODE_PRIVATE)

    fun isAppEnabled(context: Context, pkg: String) = prefs(context).getBoolean(pkg, true)

    fun setAppEnabled(context: Context, pkg: String, enabled: Boolean) {
        prefs(context).edit().putBoolean(pkg, enabled).apply()
    }

    @Synchronized
    fun append(context: Context, sample: JSONObject) {
        file(context).appendText(sample.toString() + "\n")
    }

    @Synchronized
    fun readAll(context: Context): String {
        val all = JSONArray()
        val source = file(context)
        if (source.exists()) {
            source.forEachLine { line ->
                runCatching { JSONObject(line) }.onSuccess { all.put(it) }
            }
        }
        return all.toString()
    }

    @Synchronized
    fun clear(context: Context) {
        file(context).delete()
        File(context.cacheDir, FILE).delete()
        File(context.cacheDir, "share_plus").deleteRecursively()
    }

    @Synchronized
    fun exportPath(context: Context): String {
        val copy = File(context.cacheDir, FILE)
        val source = file(context)
        copy.writeText(if (source.exists()) source.readText() else "")
        return copy.absolutePath
    }
}
