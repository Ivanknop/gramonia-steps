# Gramonia RPG: auditoría del proyecto

Revisión del 23 nov 2026, después de sumar los dibujos y la etapa del jardín. Mira el código, los datos, los tests, Android y el repositorio, y propone qué hacer con cada hallazgo.

## Resumen

El proyecto está sano. La lógica del juego está separada de la pantalla y tiene tests. Los números están en un solo archivo y las partidas viejas se convierten solas. `flutter analyze` no da avisos y pasan los 156 tests.

Hay **dos riesgos que conviene resolver antes de repartir el APK**:
1. Se firma con la clave de debug.
2. El tope de 50.000 pasos por lectura puede tirar pasos reales.

Además, todo lo nuevo de hoy (dibujos, carteles, bolsa y jardín) **todavía no se probó en el celular**.

| Prioridad | Cantidad |
| --- | --- |
| 🔴 Alta | 2 |
| 🟠 Media | 5 |
| 🟢 Baja | 7 |

## 🔴 Prioridad alta

### A1. El APK de release se firma con la clave de debug
- **Dónde:** `android/app/build.gradle.kts`, en `signingConfig = signingConfigs.getByName("debug")`. Es el TODO que deja `flutter create`.
- **Riesgo:** Android solo acepta una actualización si está firmada con la misma clave que la app instalada. Si se reparte un APK firmado con la clave de debug, todas las versiones siguientes tienen que salir con esa misma clave. Si se pierde, para actualizar hay que desinstalar, y eso borra la partida.
- **Hoy:** la clave de debug está guardada en el volumen `.android` y copiada en `.devcontainer/android-keys/` (fuera de git). Alcanza para probar, no para repartir.
- **Qué hacer:** antes de compartir el APK con otra persona:
  - crear una keystore de release y leerla desde `android/key.properties`, que ya está en `.gitignore`;
  - guardar una copia de respaldo fuera de la compu;
  - firmar con ella desde la primera versión que se reparta.

### A2. ✅ Resuelto (23 nov 2026): el tope ahora es de 30.000 pasos por día transcurrido

Antes: el tope de 50.000 pasos por lectura podía tirar pasos reales.
- **Dónde:** `maxStepsPerReading` en `lib/data/chapter1.dart`, que usa `lib/logic/step_tracker.dart`.
- **Riesgo:** el sensor acumula los pasos desde que se prendió el celular. Supongamos que Regi camina 10 días sin abrir la app (unos 5.000 pasos por día) y sin reiniciar el celular. Al abrirla llega una lectura de unos 50.000 pasos de golpe: se toma como absurda y **no se suma nada**. Para un chico que deja la app sin abrir una semana larga, no es raro.
- **Qué hacer:** que el tope dependa del tiempo. Se guarda la hora de la última lectura y se aceptan, por ejemplo, hasta 30.000 pasos por día transcurrido. Es un cambio chico en la lógica pura, con tests.

## 🟠 Prioridad media

### M1. Lo de hoy no se probó en el celular
Los dibujos, el cartel que vuela a la bolsa, la bolsa, la ventana de fin de etapa y el jardín están probados con tests y capturas de pantalla, pero no en el Redmi. Tampoco se probó:
- la conversión de la partida guardada (v3 → v4);
- qué pasa al reiniciar el celular.

**Qué hacer:** instalar el APK y recorrer el capítulo con "+1.000 pasos" (ver "Probar en el celular" en el informe).

### M2. Faltan 8 dibujos
`dart run tool/check_art.dart` lista los que faltan:
- **Objeto:** flor amarilla.
- **Recompensas:** ramo de flores, pluma del Rocanrón, salida a la costa, tormenta calmada y barco zarpa.
- **Personajes:** hormigas y papá Caperucita.

La app no se rompe: muestra un ícono genérico. Pero la primera etapa, que es lo primero que ve Regi, hoy no tiene el dibujo de su objeto.

**Otro detalle:** `pieza_piedra` y `pieza_estrella` usan el mismo dibujo, porque los archivos originales eran idénticos.

### M3. `docs/` sigue en git
`.gitignore` tiene `docs/`, pero `docs/diseno.md` y `docs/informe.md` ya estaban guardados en el repo. Git los sigue mirando, y los cambios de hoy van a aparecer como modificados.

**Qué hacer:** si querés sacarlos del repo, `git rm -r --cached docs` y commit. Si preferís que el diseño quede en GitHub, sacá `docs/` del `.gitignore`.

### M4. El paquete `pedometer` va a quedar viejo
El paquete avisa que una versión futura de Flutter no lo va a aceptar. Hoy anda.

**Qué hacer:** si deja de compilar, reemplazarlo por un lector propio en Kotlin (unas 50 líneas) que lea `TYPE_STEP_COUNTER`.

### M5. Si se desinstala la app, se pierde la partida
La partida vive solo en el celular. El backup automático de Android (`allowBackup`, prendido por defecto) puede guardar la partida en Google Drive, si el celular lo tiene activado, pero no está probado.

**Qué hacer:** por ahora, avisar que no hay que desinstalar. Más adelante se puede sumar un "exportar partida" a un archivo.

## 🟢 Prioridad baja

| # | Hallazgo | Qué hacer |
| --- | --- | --- |
| B1 | En una partida convertida de v3, la bolsa no muestra las flores amarillas (el jardín se da por hecho), aunque sí el ramo. Tampoco muestra lo que se había canjeado antes de que existiera la bolsa. | Aceptable. Si molesta, la conversión puede sumar 15 flores amarillas a lo conseguido. |
| B2 | La versión del APK sigue en `1.0.0+1`. Android no deja instalar encima una versión con número menor. | Subir el `+N` de `pubspec.yaml` en cada APK que se reparta. |
| B3 | `home_screen.dart` tiene unas 770 líneas. | Pasar las tarjetas (`_StageCard`, `_GoalsCard`, `_JourneyCard`) a archivos propios cuando se toque de nuevo. |
| B4 | `StepState` choca de nombre con un widget de Material (en los tests se usa `hide StepState`). `StepController` ya maneja toda la partida, no solo los pasos. | Renombrar a `StepCount` y `GameController` en un cambio aparte, sin tocar la lógica. |
| B5 | Los dibujos no tienen descripción para el lector de pantalla. | Pasarle el nombre del objeto a `GameImage` como `semanticLabel`. |
| B6 | El número de la lista del viaje (`'1. Nombre'`) se arma en el widget, fuera de `strings.dart`. | Moverlo a `Strings`. |
| B7 | Si llegaran eventos antes de que la pantalla escuche, sus carteles no se verían (los objetos igual quedan en la bolsa). Hoy no pasa, porque el controlador espera a cargar la partida. | Nada por ahora. Tenerlo en cuenta si se cambia el arranque. |

## Lo que está bien

- **Separación:** las reglas del juego (`lib/logic/`) son Dart puro, sin Flutter, y se prueban solas. La pantalla solo muestra lo que decide la lógica.
- **Datos en un solo lugar:** números, textos, dibujos y personajes del capítulo están en `lib/data/chapter1.dart`.
- **Azar controlable:** el `Random` se inyecta, así que los tests repiten siempre lo mismo. La garantía de mala suerte se guarda, así que se respeta aunque se cierre la app.
- **Partidas viejas:** se convierten solas las versiones 1, 2 y 3, y hay un test para cada caso. Si el guardado está roto, se rehace con el total de pasos y no se pierde lo caminado.
- **Balance:** simulación de 1.000 partidas con el motor real, más un test que avisa si el promedio sale del rango de 90.000 a 120.000 pasos.
- **Sin fallas por dibujos:** si falta un archivo, se ve un ícono genérico, y `check_art` lista qué falta.
- **Secretos:**
  - no hay keystore ni `key.properties` en el repo (revisado con `git ls-files`);
  - `.gitignore` excluye `*.jks`, `*.keystore`, `key.properties`, `arte/` y la copia de la clave de debug.
- **Permisos mínimos:** solo actividad física. Sin GPS, sin internet y sin servicios en segundo plano.

## Números

| Qué | Valor |
| --- | --- |
| Tests | 156, todos pasan |
| `flutter analyze` | Sin avisos |
| Código de la app (`lib/`) | unas 3.300 líneas |
| Tests (`test/`) | unas 1.900 líneas |
| Dibujos en la app | 34 archivos, unos 920 KB |
| Capítulo 1, promedio simulado | 105.076 pasos (unos 23 días) |
