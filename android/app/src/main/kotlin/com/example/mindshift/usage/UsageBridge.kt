package com.example.mindshift.usage

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import android.os.Process
import android.provider.Settings
import java.io.ByteArrayOutputStream
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/** Reads on-device screen-time data from UsageStatsManager. Nothing here touches the network. */
class UsageBridge(private val ctx: Context) {

    private val pm: PackageManager = ctx.packageManager
    private val launchable = HashMap<String, Boolean>()
    private val homePackages: Set<String> by lazy {
        val i = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        pm.queryIntentActivities(i, 0).map { it.activityInfo.packageName }.toSet()
    }

    fun hasUsageAccess(): Boolean {
        val ops = ctx.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ops.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), ctx.packageName
            )
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), ctx.packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    /** True when the user has switched the MindShift scroll counter on in Accessibility settings. */
    fun isAccessibilityEnabled(): Boolean {
        val me = ComponentName(ctx, com.example.mindshift.scroll.ScrollCounterService::class.java)
        val enabled = Settings.Secure.getString(
            ctx.contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        // Android stores either the short ("pkg/.Cls") or full form, so compare parsed components.
        return enabled.split(':').any { ComponentName.unflattenFromString(it) == me }
    }

    private fun isUserApp(pkg: String): Boolean {
        if (pkg == ctx.packageName || homePackages.contains(pkg)) return false
        return launchable.getOrPut(pkg) { pm.getLaunchIntentForPackage(pkg) != null }
    }

    /**
     * Per-day foreground time, launches, unlocks and hourly spread for [days] days
     * starting at local midnight [fromMs]. Android keeps raw events for only about a
     * week, so older days simply come back empty.
     */
    fun queryRange(fromMs: Long, days: Int, lateCutoffMin: Int): List<Map<String, Any>> {
        val usm = ctx.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val fmt = SimpleDateFormat("yyyy-MM-dd", Locale.US)
        val now = System.currentTimeMillis()
        val out = ArrayList<Map<String, Any>>()
        val cal = Calendar.getInstance().apply { timeInMillis = fromMs }

        for (d in 0 until days) {
            val dayStart = cal.timeInMillis
            val label = fmt.format(cal.time)
            cal.add(Calendar.DAY_OF_YEAR, 1)
            val dayEnd = cal.timeInMillis
            if (dayStart > now) break
            val windowEnd = minOf(dayEnd, now)
            val isToday = now < dayEnd

            val fg = HashMap<String, Long>()
            val late = HashMap<String, Long>()
            val launches = HashMap<String, Int>()
            val resumedAt = HashMap<String, Long>()
            val hourly = LongArray(24)
            var unlocks = 0
            var sawEvent = false

            fun addSegment(pkg: String, s: Long, e: Long) {
                val start = maxOf(s, dayStart)
                val end = minOf(e, windowEnd)
                if (end <= start) return
                fg[pkg] = (fg[pkg] ?: 0L) + (end - start)
                // spread over hour buckets
                var cur = start
                while (cur < end) {
                    val h = ((cur - dayStart) / 3_600_000L).toInt().coerceIn(0, 23)
                    val bucketEnd = dayStart + (h + 1) * 3_600_000L
                    val seg = minOf(end, bucketEnd) - cur
                    hourly[h] += seg
                    cur += seg
                }
                // late-night overlap: [00:00, 04:00) and [cutoff, 24:00)
                val l1 = overlap(start, end, dayStart, dayStart + 4 * 3_600_000L)
                val l2 = overlap(start, end, dayStart + lateCutoffMin * 60_000L, dayEnd)
                if (l1 + l2 > 0) late[pkg] = (late[pkg] ?: 0L) + l1 + l2
            }

            val events = usm.queryEvents(dayStart, windowEnd)
            val ev = UsageEvents.Event()
            val unlockType =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) 18 /* KEYGUARD_HIDDEN */ else 15
            while (events != null && events.hasNextEvent()) {
                events.getNextEvent(ev)
                sawEvent = true
                val pkg = ev.packageName ?: continue
                when (ev.eventType) {
                    UsageEvents.Event.ACTIVITY_RESUMED -> {
                        if (!isUserApp(pkg)) continue
                        resumedAt[pkg]?.let { addSegment(pkg, it, minOf(ev.timeStamp, it + 3 * 3_600_000L)) }
                        resumedAt[pkg] = ev.timeStamp
                        launches[pkg] = (launches[pkg] ?: 0) + 1
                    }
                    UsageEvents.Event.ACTIVITY_PAUSED -> {
                        if (!isUserApp(pkg)) continue
                        val s = resumedAt.remove(pkg)
                        if (s != null) {
                            addSegment(pkg, s, ev.timeStamp)
                        } else if (ev.timeStamp - dayStart < 4 * 3_600_000L) {
                            // app was already open when the day began
                            addSegment(pkg, dayStart, ev.timeStamp)
                        }
                    }
                    unlockType -> unlocks++
                }
            }
            for ((pkg, s) in resumedAt) {
                val cap = if (isToday) windowEnd else minOf(windowEnd, s + 5 * 60_000L)
                addSegment(pkg, s, cap)
            }

            val apps = fg.keys.map { pkg ->
                mapOf(
                    "pkg" to pkg,
                    "ms" to (fg[pkg] ?: 0L),
                    "launches" to (launches[pkg] ?: 0),
                    "lateMs" to (late[pkg] ?: 0L),
                )
            }
            out.add(
                mapOf(
                    "date" to label,
                    "unlocks" to unlocks,
                    "hasData" to (sawEvent || apps.isNotEmpty()),
                    "hourly" to hourly.toList(),
                    "apps" to apps,
                )
            )
        }
        return out
    }

    private fun overlap(a1: Long, a2: Long, b1: Long, b2: Long): Long =
        maxOf(0L, minOf(a2, b2) - maxOf(a1, b1))

    /** Launchable, non-system-launcher apps for the "flagged apps" manager. */
    fun listApps(): List<Map<String, String>> {
        val i = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return pm.queryIntentActivities(i, 0)
            .map { it.activityInfo.packageName }
            .distinct()
            .filter { it != ctx.packageName && !homePackages.contains(it) }
            .map { mapOf("pkg" to it, "label" to labelOf(it)) }
            .sortedBy { it["label"]!!.lowercase() }
    }

    private fun labelOf(pkg: String): String = try {
        pm.getApplicationLabel(pm.getApplicationInfo(pkg, 0)).toString()
    } catch (_: Exception) {
        pkg
    }

    fun appInfo(pkgs: List<String>, sizePx: Int): Map<String, Map<String, Any?>> {
        val out = HashMap<String, Map<String, Any?>>()
        for (pkg in pkgs) {
            try {
                val info: ApplicationInfo = pm.getApplicationInfo(pkg, 0)
                out[pkg] = mapOf(
                    "label" to pm.getApplicationLabel(info).toString(),
                    "icon" to toPng(pm.getApplicationIcon(info), sizePx),
                )
            } catch (_: Exception) {
                // not installed (e.g. history from an uninstalled app) -> Dart falls back to brand icon
            }
        }
        return out
    }

    private fun toPng(d: Drawable, size: Int): ByteArray {
        val bmp = if (d is BitmapDrawable && d.bitmap != null && d.bitmap.width >= size) {
            Bitmap.createScaledBitmap(d.bitmap, size, size, true)
        } else {
            val b = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            val c = Canvas(b)
            d.setBounds(0, 0, size, size)
            d.draw(c)
            b
        }
        val stream = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 100, stream)
        return stream.toByteArray()
    }
}
