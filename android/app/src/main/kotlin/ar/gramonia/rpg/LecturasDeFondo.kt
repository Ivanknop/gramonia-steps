package ar.gramonia.rpg

import android.content.Context
import android.os.SystemClock
import org.json.JSONArray
import org.json.JSONObject

/**
 * Lecturas del contador de pasos guardadas con el juego cerrado. Las guarda
 * LeerPasosWorker; el juego las lee y las borra al abrirse (canal
 * "gramonia/pasos" de MainActivity). Así, si el celular se reinicia, se
 * pierde poco, y cada paso cae en su día.
 */
object LecturasDeFondo {
    private const val ARCHIVO = "gramonia_pasos"
    private const val CLAVE = "lecturas"

    /** Unos 10 días, a una lectura cada 15 minutos. */
    private const val MAXIMO = 1000

    /** Cuándo se prendió el celular (milisegundos, como la hora). */
    fun arranque(): Long = System.currentTimeMillis() - SystemClock.elapsedRealtime()

    @Synchronized
    fun guardar(context: Context, pasos: Long) {
        val lecturas = leerArray(context)
        val arranque = arranque()
        // Si no cambió nada desde la última, no hace falta guardarla.
        if (lecturas.length() > 0) {
            val ultima = lecturas.getJSONObject(lecturas.length() - 1)
            val mismoArranque = Math.abs(ultima.getLong("arranque") - arranque) < 60_000
            if (ultima.getLong("pasos") == pasos && mismoArranque) return
        }
        lecturas.put(
            JSONObject()
                .put("pasos", pasos)
                .put("hora", System.currentTimeMillis())
                .put("arranque", arranque),
        )
        val desde = maxOf(0, lecturas.length() - MAXIMO)
        val recortadas = JSONArray()
        for (i in desde until lecturas.length()) recortadas.put(lecturas.get(i))
        escribir(context, recortadas)
    }

    @Synchronized
    fun leer(context: Context): List<Map<String, Long>> {
        val lecturas = leerArray(context)
        return (0 until lecturas.length()).map { i ->
            val l = lecturas.getJSONObject(i)
            mapOf(
                "pasos" to l.getLong("pasos"),
                "hora" to l.getLong("hora"),
                "arranque" to l.getLong("arranque"),
            )
        }
    }

    /** Borra las lecturas hasta [hora] (incluida): ya las sumó el juego. */
    @Synchronized
    fun borrarHasta(context: Context, hora: Long) {
        val lecturas = leerArray(context)
        val quedan = JSONArray()
        for (i in 0 until lecturas.length()) {
            val l = lecturas.getJSONObject(i)
            if (l.getLong("hora") > hora) quedan.put(l)
        }
        escribir(context, quedan)
    }

    private fun leerArray(context: Context): JSONArray {
        val texto = preferencias(context).getString(CLAVE, null) ?: return JSONArray()
        return try {
            JSONArray(texto)
        } catch (e: Exception) {
            JSONArray()
        }
    }

    private fun escribir(context: Context, lecturas: JSONArray) {
        preferencias(context).edit().putString(CLAVE, lecturas.toString()).commit()
    }

    private fun preferencias(context: Context) =
        context.getSharedPreferences(ARCHIVO, Context.MODE_PRIVATE)
}
