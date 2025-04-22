package com.skndan.kuber

/**
 * Created by Balaji Malathi on 4/21/2025.
 */

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.util.Log
import io.flutter.plugin.common.EventChannel

class SmsReceiver : BroadcastReceiver() {

    companion object {
        var eventSink: EventChannel.EventSink? = null
    }

    private var lastMessageHash: String? = null
    private val debouncePeriod = 1000L // 1 second
    private var lastTimestamp = 0L

    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action == Telephony.Sms.Intents.SMS_RECEIVED_ACTION) {
            val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
            for (msg in messages) {
                val sender = msg.originatingAddress ?: ""
                val body = msg.messageBody ?: ""
                val timestamp = System.currentTimeMillis()

                val smsMap = mapOf("sender" to sender, "message" to body, "timestamp" to timestamp)

                Log.d("SmsReceiver", "Received SMS: $body from $sender")

                val storage = context?.let { SMSStorageManager(it) }
                storage?.saveSms(sender, body, timestamp)

                eventSink?.success(smsMap)
            }
        }
    }
}

//class SmsReceiver(private val eventSink: EventChannel.EventSink?) : BroadcastReceiver() {
//    override fun onReceive(context: Context?, intent: Intent?) {
//        if (intent?.action == Telephony.Sms.Intents.SMS_RECEIVED_ACTION) {
//            val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
//            for (msg in messages) {
//                val sender = msg.originatingAddress ?: ""
//                val body = msg.messageBody ?: ""
//
//                val smsMap = mapOf("sender" to sender, "message" to body)
//
//                Log.d("SmsReceiver", "Received SMS: $body from $sender")
//                eventSink?.success(smsMap)
//            }
//        }
//    }
//}
