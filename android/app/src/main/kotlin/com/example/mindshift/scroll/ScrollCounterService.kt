package com.example.mindshift.scroll

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.os.Build
import android.os.SystemClock
import android.view.accessibility.AccessibilityEvent
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.abs

/**
 * Opt-in accessibility service that counts how many posts / reels / shorts the
 * user scrolls past in the apps they chose to limit.
 *
 * What counts as one scroll
 * -------------------------
 *  1. Lists and pagers that report item positions (RecyclerView, ViewPager,
 *     Reels / Shorts pagers): every time the first visible item moves FORWARD
 *     by N positions, N scrolls are counted. Scrolling back up is not counted,
 *     the same event repeating is not counted, and one swipe is never counted
 *     twice no matter how many events the system fires for it.
 *  2. Views that only report pixel offsets (WebViews, Compose, custom feeds):
 *     forward pixels are accumulated and one scroll is counted for every 80%
 *     of a screen height travelled.
 *  3. Horizontal movement (photo carousels, story rails) is ignored.
 *
 * Privacy: canRetrieveWindowContent=false, so no text or view content is ever
 * readable. Only the packages the user flagged in MindShift are delivered to
 * this service (see [applyTracked]). Nothing leaves the device.
 */
class ScrollCounterService : AccessibilityService() {

    private class State {
        var lastFrom = -1
        var lastY = -1
        var px = 0f
        var lastAt = 0L
    }

    private val states = HashMap<String, State>()
    @Volatile private var tracked: Set<String> = emptySet()

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        applyTracked()
    }

    override fun onUnbind(intent: android.content.Intent?): Boolean {
        if (instance === this) instance = null
        return super.onUnbind(intent)
    }

    /** Re-reads the list of limited apps and narrows the events delivered to just those. */
    fun applyTracked() {
        tracked = loadTracked(this)
        val info = serviceInfo ?: return
        info.packageNames =
            if (tracked.isEmpty()) arrayOf("none.invalid.package") else tracked.toTypedArray()
        serviceInfo = info
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_VIEW_SCROLLED) return
        val pkg = event.packageName?.toString() ?: return
        if (pkg !in tracked) return

        // horizontal swipes are carousels / stories, not a feed moving on
        if (Build.VERSION.SDK_INT >= 28 &&
            event.scrollDeltaX != 0 && abs(event.scrollDeltaX) > abs(event.scrollDeltaY)
        ) return

        val now = SystemClock.elapsedRealtime()
        val key = pkg + "|" + (event.className ?: "")
        val st = states.getOrPut(key) { State() }
        if (now - st.lastAt > STALE_MS) { // user was away: start fresh, don't count the jump back
            st.lastFrom = -1; st.lastY = -1; st.px = 0f
        }
        st.lastAt = now

        var n = 0
        val from = event.fromIndex
        if (from >= 0 && event.itemCount > 0) {
            if (st.lastFrom >= 0) {
                val d = from - st.lastFrom
                if (d in 1..MAX_JUMP) n = d
            }
            st.lastFrom = from
        } else {
            val y = event.scrollY
            if (y >= 0) {
                if (st.lastY >= 0 && y > st.lastY) st.px += (y - st.lastY)
                st.lastY = y
            } else if (Build.VERSION.SDK_INT >= 28 && event.scrollDeltaY > 0) {
                st.px += event.scrollDeltaY
            }
            val screen = resources.displayMetrics.heightPixels * 0.8f
            if (screen > 0 && st.px >= screen) {
                n = (st.px / screen).toInt()
                st.px -= n * screen
            }
        }
        if (n > 0) increment(this, pkg, n)
    }

    override fun onInterrupt() {}

    companion object {
        private const val PREFS = "mindshift_scrolls"
        private const val CFG = "mindshift_scroll_cfg"
        private const val STALE_MS = 30_000L
        private const val MAX_JUMP = 30

        private val DEFAULT_TRACKED = setOf(
            "com.zhiliaoapp.musically", "com.ss.android.ugc.trill", "com.instagram.android",
            "com.google.android.youtube", "com.facebook.katana", "com.snapchat.android",
            "com.instagram.barcelona", "com.twitter.android",
        )

        @Volatile var instance: ScrollCounterService? = null

        fun today(): String =
            SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

        fun saveTracked(ctx: Context, pkgs: Collection<String>) {
            ctx.getSharedPreferences(CFG, Context.MODE_PRIVATE)
                .edit().putStringSet("tracked", pkgs.toSet()).apply()
            instance?.applyTracked()
        }

        fun loadTracked(ctx: Context): Set<String> =
            ctx.getSharedPreferences(CFG, Context.MODE_PRIVATE)
                .getStringSet("tracked", null)?.toSet() ?: DEFAULT_TRACKED

        @Synchronized
        fun increment(ctx: Context, pkg: String, by: Int = 1) {
            val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val key = today()
            val json = JSONObject(prefs.getString(key, "{}") ?: "{}")
            json.put(pkg, json.optInt(pkg, 0) + by)
            prefs.edit().putString(key, json.toString()).apply()
        }

        /** Returns {pkg: count} for the given yyyy-MM-dd day as a JSON string. */
        fun read(ctx: Context, day: String): String {
            val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            return prefs.getString(day, "{}") ?: "{}"
        }
    }
}
