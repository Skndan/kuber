package com.skndan.kuber

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

object NotificationProbePlugin {
    fun register(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        MethodChannel(messenger, "com.kuber.native/notification_probe")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isEnabled" -> {
                        val me = ComponentName(app, PaymentNotificationListener::class.java)
                        val enabled = Settings.Secure.getString(app.contentResolver, "enabled_notification_listeners").orEmpty()
                        result.success(enabled.split(":").any { ComponentName.unflattenFromString(it) == me })
                    }
                    "openSettings" -> {
                        context.startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(null)
                    }
                    "getApps" -> result.success(NotificationFilter.apps.map { (pkg, label) ->
                        mapOf("packageName" to pkg, "label" to label,
                            "enabled" to NotificationSampleStore.isAppEnabled(app, pkg))
                    })
                    "setAppEnabled" -> {
                        NotificationSampleStore.setAppEnabled(app,
                            call.argument<String>("packageName")!!, call.argument<Boolean>("enabled")!!)
                        result.success(null)
                    }
                    "readSamples" -> result.success(NotificationSampleStore.readAll(app))
                    "clearSamples" -> {
                        NotificationSampleStore.clear(app)
                        result.success(null)
                    }
                    "exportPath" -> result.success(NotificationSampleStore.exportPath(app))
                    else -> result.notImplemented()
                }
            }
    }
}
