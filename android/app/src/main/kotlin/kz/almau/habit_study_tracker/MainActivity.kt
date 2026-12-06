package kz.almau.habit_study_tracker

import android.Manifest
import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.BatteryManager
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

/**
 * Неделя 11: собственные Platform Channel-ы.
 *
 * MethodChannel "kz.almau.habit_study_tracker/device" — разовые запросы:
 *  - getBatteryLevel       — заряд батареи, % (BatteryManager);
 *  - getDeviceInfo         — производитель, модель, версия Android;
 *  - hasUsageAccess        — выдан ли доступ к статистике использования;
 *  - getScreenTimeMinutes  — время экрана за сегодня (UsageStatsManager);
 *  - openUsageAccessSettings — открыть экран, где этот доступ выдаётся;
 *  - hasStepSensor         — есть ли в телефоне датчик шагов;
 *  - requestActivityPermission — разрешение «Физическая активность»
 *                            (нужно шагомеру на Android 10+); ответ приходит
 *                            после выбора пользователя в системном диалоге.
 *
 * EventChannel "kz.almau.habit_study_tracker/steps" — поток показаний
 * шагомера (TYPE_STEP_COUNTER: шаги с момента включения телефона).
 *
 * Dart-сторона: lib/data/services/platform_device_repository.dart.
 */
class MainActivity : FlutterActivity() {

    /** Ответ Dart-стороне, который ждёт результата системного диалога. */
    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, DEVICE_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getBatteryLevel" -> {
                    val level = batteryLevel()
                    if (level >= 0) {
                        result.success(level)
                    } else {
                        result.error("UNAVAILABLE", "Заряд батареи недоступен", null)
                    }
                }
                "getDeviceInfo" -> result.success(
                    mapOf(
                        "manufacturer" to Build.MANUFACTURER,
                        "model" to Build.MODEL,
                        "androidVersion" to Build.VERSION.RELEASE,
                        "sdkInt" to Build.VERSION.SDK_INT,
                    ),
                )
                "hasUsageAccess" -> result.success(hasUsageAccess())
                "getScreenTimeMinutes" -> {
                    if (hasUsageAccess()) {
                        result.success(screenTimeTodayMinutes())
                    } else {
                        result.error("NO_PERMISSION", "Нет доступа к статистике использования", null)
                    }
                }
                "openUsageAccessSettings" -> {
                    startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                    result.success(null)
                }
                "hasStepSensor" -> result.success(stepSensor() != null)
                "requestActivityPermission" -> requestActivityPermission(result)
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, STEPS_CHANNEL).setStreamHandler(StepsStreamHandler())
    }

    private fun requestActivityPermission(result: MethodChannel.Result) {
        // До Android 10 разрешение не нужно.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            result.success(true)
            return
        }
        val permission = Manifest.permission.ACTIVITY_RECOGNITION
        if (checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED) {
            result.success(true)
            return
        }
        pendingPermissionResult?.success(false)
        pendingPermissionResult = result
        requestPermissions(arrayOf(permission), ACTIVITY_PERMISSION_REQUEST)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == ACTIVITY_PERMISSION_REQUEST) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }
    }

    private fun batteryLevel(): Int {
        val manager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return manager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }

    private fun sensorManager() = getSystemService(Context.SENSOR_SERVICE) as SensorManager

    private fun stepSensor(): Sensor? = sensorManager().getDefaultSensor(Sensor.TYPE_STEP_COUNTER)

    /** Доступ «Статистика использования» выдаётся вручную в настройках. */
    private fun hasUsageAccess(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    /** Сумма времени всех приложений на переднем плане с полуночи, в минутах. */
    private fun screenTimeTodayMinutes(): Int {
        val manager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val start = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        val stats = manager.queryAndAggregateUsageStats(start, System.currentTimeMillis())
        val totalMs = stats.values.sumOf { it.totalTimeInForeground }
        return (totalMs / 60_000).toInt()
    }

    /** Подписка на шагомер живёт, пока Dart слушает поток. */
    private inner class StepsStreamHandler : EventChannel.StreamHandler, SensorEventListener {
        private var events: EventChannel.EventSink? = null

        override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
            val sensor = stepSensor()
            if (sensor == null) {
                sink.error("NO_SENSOR", "В телефоне нет датчика шагов", null)
                return
            }
            events = sink
            sensorManager().registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)
        }

        override fun onCancel(arguments: Any?) {
            sensorManager().unregisterListener(this)
            events = null
        }

        override fun onSensorChanged(event: SensorEvent) {
            events?.success(event.values[0].toInt())
        }

        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
    }

    companion object {
        private const val DEVICE_CHANNEL = "kz.almau.habit_study_tracker/device"
        private const val STEPS_CHANNEL = "kz.almau.habit_study_tracker/steps"
        private const val ACTIVITY_PERMISSION_REQUEST = 4207
    }
}
