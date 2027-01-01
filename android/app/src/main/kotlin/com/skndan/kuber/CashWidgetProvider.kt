package com.skndan.kuber

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundReceiver
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** One tile per pinned cash expense. Tapping a tile saves it. */
class CashWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val height =
                appWidgetManager
                    .getAppWidgetOptions(id)
                    .getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
            val isShort = height in 1 until FULL_TILE_HEIGHT_DP
            appWidgetManager.updateAppWidget(id, build(context, widgetData, isShort))
        }
    }

    /** Resizing can switch between the full and the tighter spacing. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) = onUpdate(context, appWidgetManager, intArrayOf(appWidgetId))

    private fun build(
        context: Context,
        data: SharedPreferences,
        isShort: Boolean,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.cash_widget)
        val ready = data.getString("ready", "0") == "1"
        val count = data.getString("count", "0")?.toIntOrNull() ?: 0

        views.setOnClickPendingIntent(R.id.widget_header, launch(context, "kuber://open"))
        showStatus(views, data)
        if (isShort) {
            val side = context.px(9)
            views.setViewPadding(android.R.id.background, side, context.px(8), side, context.px(8))
            views.setViewPadding(R.id.widget_tiles, 0, context.px(4), 0, 0)
        }

        views.removeAllViews(R.id.widget_tiles)
        for (slot in 0 until minOf(count, MAX_SHORTCUTS)) {
            views.addView(R.id.widget_tiles, tile(context, data, slot, ready, isShort))
        }
        if (count < MAX_SHORTCUTS) {
            views.addView(R.id.widget_tiles, addTile(context, data, isFirst = count == 0, ready))
        }
        return views
    }

    private fun showStatus(views: RemoteViews, data: SharedPreferences) {
        val status = data.getString("status", "").orEmpty()
        val failed = data.getString("failed", "0") == "1"
        fun show(viewId: Int, visible: Boolean) {
            views.setTextViewText(viewId, status)
            views.setViewVisibility(viewId, if (visible) View.VISIBLE else View.GONE)
        }
        show(R.id.widget_saved, status.isNotEmpty() && !failed)
        show(R.id.widget_failed, status.isNotEmpty() && failed)
    }

    private fun tile(
        context: Context,
        data: SharedPreferences,
        slot: Int,
        ready: Boolean,
        isShort: Boolean,
    ): RemoteViews {
        fun text(name: String) = data.getString("slot${slot}_$name", "").orEmpty()
        val label = text("label")
        val amount = text("amount")
        val emoji = text("emoji")
        val color = text("color").toLongOrNull()?.toInt() ?: DEFAULT_COLOR

        return RemoteViews(context.packageName, R.layout.cash_tile).apply {
            setInt(R.id.tile_fill, "setColorFilter", color)
            setTextViewText(R.id.tile_emoji, emoji)
            setViewVisibility(
                R.id.tile_emoji,
                if (emoji.isEmpty()) View.GONE else View.VISIBLE,
            )
            if (isShort) {
                setTextViewTextSize(R.id.tile_emoji, TypedValue.COMPLEX_UNIT_DIP, 18f)
                setViewPadding(R.id.tile_body, context.px(4), context.px(2), context.px(4), context.px(2))
            }
            setTextViewText(R.id.tile_label, label)
            setTextViewText(R.id.tile_amount, amount)
            setContentDescription(
                R.id.tile,
                context.getString(R.string.cash_widget_log, label, amount),
            )
            setOnClickPendingIntent(
                R.id.tile,
                if (ready) {
                    log(context, text("id"), slot + 1)
                } else {
                    launch(context, "kuber://open")
                },
            )
        }
    }

    private fun addTile(
        context: Context,
        data: SharedPreferences,
        isFirst: Boolean,
        ready: Boolean,
    ): RemoteViews {
        val label =
            if (isFirst) {
                data.getString("empty", null) ?: context.getString(R.string.cash_widget_add_first)
            } else {
                context.getString(R.string.cash_widget_add)
            }
        return RemoteViews(context.packageName, R.layout.cash_add_tile).apply {
            setTextViewText(R.id.tile_label, label)
            setContentDescription(R.id.tile, label)
            setOnClickPendingIntent(
                R.id.tile,
                launch(context, if (ready) "kuber://widget-settings" else "kuber://open"),
            )
        }
    }

    private fun launch(context: Context, uri: String): PendingIntent =
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(uri))

    /** Saves in the background. Each slot needs its own [requestCode]. */
    private fun log(context: Context, shortcutId: String, requestCode: Int): PendingIntent {
        val intent =
            Intent(context, HomeWidgetBackgroundReceiver::class.java).apply {
                action = "es.antonborri.home_widget.action.BACKGROUND"
                data = Uri.parse("kuber://log?id=$shortcutId")
            }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun Context.px(dp: Int): Int = (dp * resources.displayMetrics.density).toInt()

    private companion object {
        const val MAX_SHORTCUTS = 4

        /** Below this height, tighter spacing keeps the emoji, label and amount in view. */
        const val FULL_TILE_HEIGHT_DP = 140
        const val DEFAULT_COLOR = 0xFF9E9E9E.toInt()
    }
}
