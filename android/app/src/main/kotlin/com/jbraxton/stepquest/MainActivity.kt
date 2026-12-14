package com.jbraxton.stepquest

import android.Manifest
import android.content.pm.PackageManager
import android.hardware.*
import android.os.Build
import android.os.SystemClock
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity(), SensorEventListener, EventChannel.StreamHandler {
    private val sensors by lazy { getSystemService(SENSOR_SERVICE) as SensorManager }
    private var sink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        EventChannel(engine.dartExecutor.binaryMessenger, "quest/steps").setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        if (Build.VERSION.SDK_INT >= 29 &&
            checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.ACTIVITY_RECOGNITION), 77)
        } else startCounter()
    }

    private fun startCounter() {
        if (sink == null) return
        val counter = sensors.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        if (counter == null || !sensors.registerListener(this, counter, SensorManager.SENSOR_DELAY_NORMAL)) {
            sink?.error("missing", "No step counter on this device.", null)
        }
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, grants: IntArray) {
        super.onRequestPermissionsResult(code, permissions, grants)
        if (code == 77) {
            if (grants.firstOrNull() == PackageManager.PERMISSION_GRANTED) startCounter()
            else sink?.error("denied", "Motion access denied. Enable physical activity in Settings.", null)
        }
    }

    override fun onSensorChanged(event: SensorEvent) {
        val time = System.currentTimeMillis() - (SystemClock.elapsedRealtimeNanos() - event.timestamp) / 1000000L
        sink?.success(mapOf("raw" to event.values[0].toLong(), "at" to time,
            "boot" to Settings.Global.getInt(contentResolver, Settings.Global.BOOT_COUNT, 0)))
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
    override fun onCancel(arguments: Any?) {
        sensors.unregisterListener(this)
        sink = null
    }
    override fun onDestroy() {
        onCancel(null)
        super.onDestroy()
    }
}
