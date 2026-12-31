package com.skndan.kuber

import android.app.Notification
import android.content.ComponentName
import android.content.res.Resources
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONObject

class PaymentNotificationListener : NotificationListenerService() {

    private val hiddenText: String by lazy {
        val res = Resources.getSystem()
        val id = res.getIdentifier("redacted_notification_message", "string", "android")
        if (id != 0) res.getString(id) else "Sensitive notification content hidden"
    }

    override fun onListenerDisconnected() {
        requestRebind(ComponentName(this, PaymentNotificationListener::class.java))
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val pkg = sbn.packageName
        val label = NotificationFilter.apps[pkg] ?: return
        if (!NotificationSampleStore.isAppEnabled(this, pkg)) return

        val notification = sbn.notification
        if (notification.flags and Notification.FLAG_GROUP_SUMMARY != 0) return

        val extras = notification.extras
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        val text = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?: extras.getCharSequence(Notification.EXTRA_TEXT)
            ?: extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES)?.joinToString("\n"))
            ?.toString().orEmpty()

        if (!NotificationFilter.shouldKeep(pkg, title, text, hiddenText)) return

        try {
            NotificationSampleStore.append(this, JSONObject().apply {
                put("packageName", pkg)
                put("appLabel", label)
                put("title", title)
                put("text", text)
                put("postedAt", sbn.postTime)
                put("redacted", NotificationFilter.isRedacted(title, text, hiddenText))
            })
        } catch (e: java.io.IOException) {
            // Dropped on purpose: nothing about a sample may reach logs or Crashlytics.
        }
    }
}
