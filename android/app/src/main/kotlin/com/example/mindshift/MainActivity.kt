package com.example.mindshift

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.content.ContextCompat
import com.example.mindshift.overlay.BrainOverlayService
import com.example.mindshift.scroll.ScrollCounterService
import com.example.mindshift.usage.UsageBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {

    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private lateinit var usage: UsageBridge
    private var overlayChannel: MethodChannel? = null

    private val stoppedReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            overlayChannel?.invokeMethod("overlayStopped", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        usage = UsageBridge(applicationContext)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // ---------------------------------------------------------------- usage
        MethodChannel(messenger, "mindshift/usage").setMethodCallHandler { call, result ->
            when (call.method) {
                "hasUsageAccess" -> result.success(usage.hasUsageAccess())
                "openUsageSettings" -> {
                    startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                    result.success(null)
                }
                "queryRange" -> {
                    val from = (call.argument<Number>("fromMs"))!!.toLong()
                    val days = call.argument<Int>("days")!!
                    val cutoff = call.argument<Int>("lateCutoffMin") ?: (22 * 60 + 30)
                    worker.execute {
                        try {
                            val data = usage.queryRange(from, days, cutoff)
                            main.post { result.success(data) }
                        } catch (e: Exception) {
                            main.post { result.error("USAGE", e.message, null) }
                        }
                    }
                }
                "listApps" -> worker.execute {
                    val data = usage.listApps()
                    main.post { result.success(data) }
                }
                "appInfo" -> {
                    val pkgs = call.argument<List<String>>("packages") ?: emptyList()
                    val size = call.argument<Int>("size") ?: 96
                    worker.execute {
                        val data = usage.appInfo(pkgs, size)
                        main.post { result.success(data) }
                    }
                }
                "isAccessibilityEnabled" -> result.success(usage.isAccessibilityEnabled())
                "openAccessibilitySettings" -> {
                    startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                    result.success(null)
                }
                "setTrackedPackages" -> {
                    val pkgs = call.argument<List<String>>("packages") ?: emptyList()
                    ScrollCounterService.saveTracked(applicationContext, pkgs)
                    result.success(null)
                }
                "scrollCounts" -> {
                    val day = call.argument<String>("day") ?: ScrollCounterService.today()
                    result.success(ScrollCounterService.read(applicationContext, day))
                }
                else -> result.notImplemented()
            }
        }

        // -------------------------------------------------------------- overlay
        val overlay = MethodChannel(messenger, "mindshift/overlay")
        overlayChannel = overlay
        overlay.setMethodCallHandler { call, result ->
            when (call.method) {
                "canDrawOverlays" -> result.success(
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)
                )
                "requestOverlayPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                        )
                    }
                    result.success(null)
                }
                "startOverlay" -> {
                    ContextCompat.startForegroundService(this, Intent(this, BrainOverlayService::class.java))
                    result.success(null)
                }
                "updateOverlay" -> {
                    BrainOverlayService.push(call.argument<String>("payload") ?: "{}")
                    result.success(null)
                }
                "stopOverlay" -> {
                    stopService(Intent(this, BrainOverlayService::class.java))
                    result.success(null)
                }
                "isRunning" -> result.success(BrainOverlayService.instance != null)
                else -> result.notImplemented()
            }
        }

        val filter = IntentFilter(BrainOverlayService.ACTION_STOPPED)
        ContextCompat.registerReceiver(this, stoppedReceiver, filter, ContextCompat.RECEIVER_NOT_EXPORTED)
    }

    override fun onDestroy() {
        try { unregisterReceiver(stoppedReceiver) } catch (_: Exception) {}
        worker.shutdown()
        super.onDestroy()
    }
}
