package ar.gramonia.rpg

import android.content.Context
import android.media.AudioManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Que Android lea los pasos cada tanto, aunque el juego esté cerrado.
        LeerPasosWorker.programar(applicationContext)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // El juego pregunta si el celular está en modo silencio para no
        // tocar música. En modo vibración, la música suena.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gramonia/sonido")
            .setMethodCallHandler { call, result ->
                if (call.method == "enSilencio") {
                    val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
                    result.success(audio.ringerMode == AudioManager.RINGER_MODE_SILENT)
                } else {
                    result.notImplemented()
                }
            }
        // Pasos: cuándo se prendió el celular y las lecturas de fondo.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gramonia/pasos")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "arranque" -> result.success(LecturasDeFondo.arranque())
                    "lecturas" -> result.success(LecturasDeFondo.leer(applicationContext))
                    "borrarLecturas" -> {
                        val hasta = (call.arguments as Number).toLong()
                        LecturasDeFondo.borrarHasta(applicationContext, hasta)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
