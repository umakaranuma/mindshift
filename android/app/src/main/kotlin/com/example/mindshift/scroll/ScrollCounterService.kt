package com.example.mindshift.scroll

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.view.accessibility.AccessibilityEvent
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Opt-in accessibility service that only counts TYPE_VIEW_SCROLLED events for the
 * short-video apps listed in scroll_counter_config.xml. It never reads window
 * content (canRetrieveWindowContent=false) and nothing leaves the device.
 */
class ScrollCounterService : AccessibilityService() {

    private var lastCountAt = 0L
    private var lastPkg = ""

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_VIEW_SCROLLED) return
        val pkg = event.packageName?.toString() ?: return
        val now = System.currentTimeMillis()
        // One swipe fires many scroll events; treat anything inside 700ms as the same swipe.
        if (pkg == lastPkg && now - lastCountAt < 700) return
        lastPkg = pkg
        lastCountAt = now
        increment(this, pkg)
    }

    override fun onInterrupt() {}

    companion object {
        private const val PREFS = "mindshift_scrolls"

        fun today(): String =
            SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

        @Synchronized
        fun increment(ctx: Context, pkg: String) {
            val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val key = today()
            val json = JSONObject(prefs.getString(key, "{}") ?: "{}")
            json.put(pkg, json.optInt(pkg, 0) + 1)
            prefs.edit().putString(key, json.toString()).apply()
        }

        /** Returns {pkg: count} for the given yyyy-MM-dd day as a JSON string. */
        fun read(ctx: Context, day: String): String {
            val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            return prefs.getString(day, "{}") ?: "{}"
        }
    }
}
