package com.skndan.kuber
import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import androidx.core.content.edit

/**
 * Created by Balaji Malathi on 4/22/2025.
 */
class SMSStorageManager(context: Context) {

    private val prefs: SharedPreferences = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

    fun saveSms(sender: String, message: String, timestamp: Long) {
        val smsObject = JSONObject().apply {
            put("sender", sender)
            put("message", message)
            put("timestamp", timestamp)
        }

        val existingList = prefs.getString("flutter.sms_list", "[]")
        val smsArray = JSONArray(existingList)

        smsArray.put(smsObject)

        prefs.edit() { putString("flutter.sms_list", smsArray.toString()) }
    }
}
