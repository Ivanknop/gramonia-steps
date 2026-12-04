# Caminando por Gramonia

Juego de caminata para Android basado en los [Cuentos de Gramonia](https://cuentosdegramonia.substack.com/), de Ivan y Regina Knopoff.

Avanzás caminando en la vida real. Tus pasos llevan a Sofía por la isla de Gramonia para frenar a Mututu, que despertó y quiere destruirla.

Desde la versión 1.3.0 hay dos capítulos:

- **Capítulo 1, La pluma del Rocanón:** 8 etapas y unos 93.000 pasos, unas 3 semanas caminando.
- **Capítulo 2, Hacia la Isla Negra:** 8 etapas por las Islas Arcoíris y unos 188.000 pasos, unas 6 semanas.

## Instalarlo en el celular

Requiere Android 8 o superior y un celular con sensor de pasos.

1. Desde el celular, entrá a [la última versión](https://github.com/Ivanknop/gramonia-steps/releases/latest) y descargá el archivo `.apk`.
2. Abrí el archivo descargado. Si el celular avisa que es un archivo de origen desconocido, tocá **Configuración** y activá **Permitir de esta fuente** para el navegador o el gestor de archivos.
3. Tocá **Instalar**. Si aparece Google Play Protect, elegí **Instalar de todas formas**.
4. Abrí *Gramonia Steps* (así aparece debajo del ícono) y aceptá el permiso de **Actividad física**. Sin ese permiso no se cuentan los pasos.

Para que cuente bien los pasos, en algunos celulares (Xiaomi, Samsung) conviene sacar la app del ahorro de batería: Ajustes → Apps → Gramonia Steps → Batería → Sin restricciones.

**Para actualizar**, descargá el APK nuevo e instalalo encima. La partida se conserva.

Si tenías instalada una versión de prueba anterior a la 1.1.0, primero hay que desinstalarla: cambió la firma de la app y el celular no deja instalar encima. Al desinstalar se pierde esa partida.

**Privacidad:** la app no recopila ni envía datos. Los pasos y la partida quedan solo en tu celular.

## Para desarrollar

El universo de Gramonia (personajes, lugares, estilo) está en [gramonia-canon](https://github.com/Ivanknop/gramonia-canon), incluido como submódulo en `canon/`. Para clonar con él: `git clone --recursive`, o después del clone, `git submodule update --init`. El devcontainer lo hace solo.

## Créditos

- Historia y personajes: Ivan y Regina Knopoff, [Cuentos de Gramonia](https://cuentosdegramonia.substack.com/).
- Ilustraciones y música: generadas con Google Gemini a partir de los cuentos.
