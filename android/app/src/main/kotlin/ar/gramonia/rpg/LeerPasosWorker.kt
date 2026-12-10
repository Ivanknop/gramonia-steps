package ar.gramonia.rpg

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Lee el contador de pasos con el juego cerrado y lo guarda en
 * LecturasDeFondo. Android lo corre cada 15 minutos o cuando puede (con el
 * ahorro de batería, menos seguido).
 */
class LeerPasosWorker(context: Context, params: WorkerParameters) :
    Worker(context, params) {

    override fun doWork(): Result {
        val context = applicationContext
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            context.checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return Result.success() // Sin permiso, no hay nada que leer.
        }
        val sensores = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        val contador = sensores.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
            ?: return Result.success()

        val llego = CountDownLatch(1)
        var pasos = -1L
        val escucha = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                pasos = event.values[0].toLong()
                llego.countDown()
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }
        val hilo = HandlerThread("leer_pasos").apply { start() }
        try {
            sensores.registerListener(
                escucha,
                contador,
                SensorManager.SENSOR_DELAY_NORMAL,
                Handler(hilo.looper),
            )
            llego.await(10, TimeUnit.SECONDS)
        } finally {
            sensores.unregisterListener(escucha)
            hilo.quitSafely()
        }
        if (pasos >= 0) LecturasDeFondo.guardar(context, pasos)
        return Result.success()
    }

    companion object {
        private const val NOMBRE = "leer_pasos"

        /** Pide la lectura periódica (si ya estaba pedida, no hace nada). */
        fun programar(context: Context) {
            val pedido = PeriodicWorkRequestBuilder<LeerPasosWorker>(15, TimeUnit.MINUTES)
                .build()
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                NOMBRE,
                ExistingPeriodicWorkPolicy.KEEP,
                pedido,
            )
        }
    }
}
