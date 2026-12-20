package com.fynux.mindshift.overlay

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.Gravity
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import com.fynux.mindshift.MainActivity
import com.fynux.mindshift.R
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.abs

/**
 * Persistent floating "brain pill" that can be tapped open into a small panel.
 * Drawn with SYSTEM_ALERT_WINDOW so it floats above every other app.
 */
class BrainOverlayService : Service() {

    private lateinit var windowManager: WindowManager
    private var overlayView: View? = null
    private var params: WindowManager.LayoutParams? = null
    private var isExpanded = false
    private val main = Handler(Looper.getMainLooper())

    companion object {
        const val CHANNEL_ID = "mindshift_overlay_channel"
        const val ACTION_STOPPED = "com.fynux.mindshift.OVERLAY_STOPPED"

        @Volatile
        var instance: BrainOverlayService? = null

        @Volatile
        var lastPayload: String? = null

        /** Called from MainActivity; applied on the main thread, no service restart needed. */
        fun push(json: String) {
            lastPayload = json
            val svc = instance ?: return
            svc.main.post { svc.applyPayload(json) }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
        startForegroundNotification()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        attachOverlay()
        lastPayload?.let { applyPayload(it) }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    private fun startForegroundNotification() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "MindShift overlay", NotificationManager.IMPORTANCE_LOW)
            )
        }
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val notification: Notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("MindShift is active")
            .setContentText("Floating brain pill is on")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(open)
            .setOngoing(true)
            .build()
        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
            ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE else 0
        ServiceCompat.startForeground(this, 1001, notification, type)
    }

    private fun attachOverlay() {
        if (overlayView != null) return
        val view = LayoutInflater.from(this).inflate(R.layout.overlay_brain_widget, null)
        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        else @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE

        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            x = 0
            y = 110
        }
        windowManager.addView(view, lp)
        overlayView = view
        params = lp
        setupInteractions(view)
    }

    private fun setupInteractions(view: View) {
        val pill = view.findViewById<View>(R.id.pillContainer)
        val panel = view.findViewById<View>(R.id.expandedPanel)
        val header = view.findViewById<View>(R.id.panelHeader)

        fun setExpanded(expand: Boolean) {
            isExpanded = expand
            pill.visibility = if (expand) View.GONE else View.VISIBLE
            panel.visibility = if (expand) View.VISIBLE else View.GONE
        }

        attachDrag(view, pill) { setExpanded(true) }
        attachDrag(view, header) { /* header tap does nothing, drag only */ }

        view.findViewById<View>(R.id.btnCollapse).setOnClickListener { setExpanded(false) }
        view.findViewById<View>(R.id.btnClose).setOnClickListener {
            sendBroadcast(Intent(ACTION_STOPPED).setPackage(packageName))
            stopSelf()
        }
        view.findViewById<View>(R.id.btnDismiss).setOnClickListener { setExpanded(false) }
        view.findViewById<View>(R.id.btnOpenApp).setOnClickListener {
            startActivity(
                Intent(this, MainActivity::class.java).addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                )
            )
            setExpanded(false)
        }
    }

    private fun attachDrag(root: View, handle: View, onTap: () -> Unit) {
        var initialX = 0
        var initialY = 0
        var touchX = 0f
        var touchY = 0f
        var moved = false
        handle.setOnTouchListener { _, event ->
            val p = params ?: return@setOnTouchListener false
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    initialX = p.x; initialY = p.y
                    touchX = event.rawX; touchY = event.rawY
                    moved = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = (event.rawX - touchX).toInt()
                    val dy = (event.rawY - touchY).toInt()
                    if (abs(dx) > 12 || abs(dy) > 12) moved = true
                    if (moved) {
                        p.x = initialX + dx
                        p.y = (initialY + dy).coerceAtLeast(0)
                        windowManager.updateViewLayout(root, p)
                    }
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (!moved) onTap()
                    true
                }
                else -> false
            }
        }
    }

    private fun applyPayload(jsonStr: String) {
        val view = overlayView ?: return
        val json = try { JSONObject(jsonStr) } catch (_: Exception) { return }

        val healthPct = json.optInt("brainHealthPct", 100)
        val stateLabel = json.optString("brainState", "Calm & Focused")
        val scrollCount = json.optInt("scrollCount", 0)
        val totalTime = json.optString("totalScreenTime", "0m")
        val minsLeft = json.optString("limitLine", "")
        val shields = json.optInt("shields", 0)
        val resolution = json.optString("resolutionLine", "")
        val appsArray = json.optJSONArray("apps") ?: JSONArray()

        val color = when {
            healthPct >= 65 -> 0xFF2EE59D.toInt()
            healthPct >= 35 -> 0xFFFFB84D.toInt()
            else -> 0xFFFF6B6B.toInt()
        }

        view.findViewById<TextView>(R.id.pillHealthText).apply {
            text = "$healthPct%"; setTextColor(color)
        }
        view.findViewById<TextView>(R.id.pillScrollText).text = "$scrollCount scrolls"
        view.findViewById<TextView>(R.id.pillTimeText).text = totalTime

        view.findViewById<TextView>(R.id.panelShield).text =
            if (shields > 0) "\uD83D\uDEE1 $shields shield${if (shields > 1) "s" else ""} active" else "No shields yet"
        view.findViewById<TextView>(R.id.panelBrainStatus).apply {
            text = "Brain Health: $healthPct% \u00B7 $stateLabel"; setTextColor(color)
        }
        view.findViewById<TextView>(R.id.panelSummary).text =
            "Total screen $totalTime \u00B7 $scrollCount scrolls" +
                (if (minsLeft.isNotEmpty()) " \u00B7 $minsLeft" else "")
        view.findViewById<TextView>(R.id.panelResolution).apply {
            text = resolution
            visibility = if (resolution.isEmpty()) View.GONE else View.VISIBLE
        }

        val list = view.findViewById<LinearLayout>(R.id.appUsageContainer)
        list.removeAllViews()
        val pm = packageManager
        val density = resources.displayMetrics.density
        fun dp(v: Int) = (v * density).toInt()

        for (i in 0 until minOf(appsArray.length(), 5)) {
            val item = appsArray.getJSONObject(i)
            val pkg = item.optString("packageName")
            val minutes = item.optInt("minutes", 0)
            val scrolls = item.optInt("scrolls", 0)

            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                setPadding(0, dp(5), 0, dp(5))
            }
            val icon = ImageView(this).apply {
                layoutParams = LinearLayout.LayoutParams(dp(28), dp(28))
                try { setImageDrawable(pm.getApplicationIcon(pkg)) }
                catch (_: PackageManager.NameNotFoundException) { setImageResource(R.mipmap.ic_launcher) }
            }
            val label = try {
                pm.getApplicationLabel(pm.getApplicationInfo(pkg, 0)).toString()
            } catch (_: PackageManager.NameNotFoundException) { item.optString("label", pkg).ifEmpty { pkg } }

            val name = TextView(this).apply {
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                    .apply { marginStart = dp(10) }
                text = label
                maxLines = 1
                setTextColor(0xFFE6ECF5.toInt()); textSize = 13f
            }
            val usage = TextView(this).apply {
                text = formatMinutes(minutes) + if (scrolls > 0) "  \u00B7  $scrolls swipes" else ""
                setTextColor(0xFF9AA5B8.toInt()); textSize = 12f
            }
            row.addView(icon); row.addView(name); row.addView(usage)
            list.addView(row)
        }
    }

    private fun formatMinutes(m: Int): String =
        if (m >= 60) "${m / 60}h ${m % 60}m" else if (m <= 0) "<1m" else "${m}m"

    override fun onDestroy() {
        instance = null
        overlayView?.let { try { windowManager.removeView(it) } catch (_: Exception) {} }
        overlayView = null
        super.onDestroy()
    }
}
