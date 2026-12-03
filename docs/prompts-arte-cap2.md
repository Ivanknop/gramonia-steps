# Prompts para Gemini: dibujos que faltan (1.3.0)

Un prompt por dibujo, listo para copiar. Cada uno ya trae el estilo. ✅ = ya está en el juego. Cómo usarlos:

- **Adjuntá un dibujo de referencia** con cada prompt, para que salga con el mismo estilo:
  - personajes: `arte/personajes/caperucita.jpeg` (o `lobo.jpeg` para el Lobo-Caballito);
  - objetos y recompensas: `arte/objetos/ancla.jpeg`;
  - fondos: `arte/fondos/etapa7-barco.jpeg`.
- **Fondo blanco liso** en personajes y objetos: `tool/convert_art.py` lo saca solo. Si Gemini pinta el fondo de cuadritos grises (falsa transparencia): `python3 -I canon/tool/clean_checker.py entrada.jpeg arte/objetos/<id>.png`, y revisarlo a ojo.
- Guardar con el nombre de la primera columna y correr `python3 tool/convert_art.py <id>`. Los fondos van directo a `assets/backgrounds/<id>.webp` (768 × 1376).
- Si un prompt sale con texto o letras dentro del dibujo, pedir de nuevo "sin texto".

## Estilos (ya están incluidos en cada prompt)

- **Personajes:** ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos, cuerpo entero, fondo blanco liso, sin texto.
- **Objetos:** ícono de cuento infantil, cartoon, contorno oscuro grueso, textura de lápiz de color, brillo dorado suave alrededor y algunos destellos, centrado, fondo blanco liso, sin texto. Se ve chico en el celular: formas simples y claras.
- **Fondos:** ilustración vertical de cuento infantil para celular (9:16), estilo cartoon pintado, contorno marrón suave, colores cálidos y luminosos, sin personajes, sin texto.

**Sofía** (para los dibujos donde aparece): una nena de unos 8 años, pelo rubio con una trenza, ojos marrones, caperuza lila con capucha, chaleco de explorador marrón claro con bolsillos, remera de colores arcoíris, pantalón cargo verde, botas marrones y mochila.

**El barco** (como en `arte/fondos/etapa7-barco.jpeg`): barco de madera chico, con dos mástiles, velas color crema y una bandera violeta con una mariposa.

---

## Monedas (2)

| Archivo | Prompt |
| --- | --- |
| ✅ `arte/objetos/piedrita.jpeg` | Ícono de un puñadito de tres piedritas de colores brillantes y lisas (violeta, turquesa y rosa), como piedras mágicas de río pulidas. Estilo cuento infantil, cartoon, contorno oscuro grueso, textura de lápiz de color, brillo dorado suave y algunos destellos, centrado, fondo blanco liso, sin texto. Formas muy simples: se va a ver a 24 píxeles. |
| ✅ `arte/objetos/caracola.jpeg` | Ícono de una caracola marina en espiral, rosada y crema, brillante. Estilo cuento infantil, cartoon, contorno oscuro grueso, textura de lápiz de color, brillo dorado suave y algunos destellos, centrado, fondo blanco liso, sin texto. Formas muy simples: se va a ver a 24 píxeles. |

## Capítulo 1 (1)

| Archivo | Prompt |
| --- | --- |
| ✅ `arte/objetos/barco_zarpa.jpeg` | Escena chica tipo ícono: un barco de madera chico con dos mástiles, velas crema infladas y una bandera violeta con una mariposa, saliendo de un muelle de madera hacia el mar al atardecer. Estilo cuento infantil, cartoon, contorno oscuro grueso, textura de lápiz de color, brillo dorado suave, centrado, fondo blanco liso, sin texto. |

## Personajes (9)

| Archivo | Prompt |
| --- | --- |
| `arte/personajes/sofia_barco.jpeg` | Una nena de unos 8 años, pelo rubio con una trenza, caperuza lila con capucha, chaleco de explorador marrón claro, remera de colores arcoíris, parada en la cubierta de un barco de madera chico con dos mástiles, velas crema y bandera violeta con una mariposa, navegando sobre olas suaves. Se ve el barco entero de costado y a ella sonriendo, mirando hacia adelante. Ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos, fondo blanco liso, sin texto. La caperuza tiene que ser bien lila (después se cambia de color). |
| ✅ `arte/personajes/delfin.jpeg` | Un delfín gris celeste, simpático y juguetón, saltando fuera del agua con una gran sonrisa y ojos brillantes, con algunas gotas alrededor. Ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos, cuerpo entero, fondo blanco liso, sin texto. |
| `arte/personajes/capelobos.jpeg` | Tres criaturas tiernas y un poco asustadizas que nadie sabe si son Caperucitas disfrazadas de lobos o lobos disfrazados de Caperucitas: chiquitos, con orejas de lobo y colita peluda, y caperuzas rojas con capucha. Se esconden uno detrás del otro, espiando con curiosidad. Ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos, cuerpo entero, fondo blanco liso, sin texto. |
| `arte/personajes/enanos_naranjas.jpeg` | Tres enanos chiquitos de piel y barba naranjas, con gorros puntiagudos naranjas y cascos de minero con farolito, que viven bajo tierra. Simpáticos y trabajadores, uno sostiene una pala chica. Ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos, cuerpo entero, fondo blanco liso, sin texto. |
| `arte/personajes/esqueletos_amarillos.jpeg` | Dos esqueletitos amarillos, simpáticos y nada de miedo, con caras sonrientes y redondas, jugando a la pelota. Parecen de juguete. Ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos y alegres, cuerpo entero, fondo blanco liso, sin texto. |
| `arte/personajes/duendecillos.jpeg` | Tres duendecillos chiquitos de color celeste, con orejas puntiagudas, gorritos y ropa de hojas, bailando y cantando con notas musicales flotando alrededor. Traviesos y alegres. Ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos, cuerpo entero, fondo blanco liso, sin texto. |
| `arte/personajes/sirenahadas.jpeg` | Dos sirenahadas, mitad sirena y mitad hada: cola de pez violeta brillante, alas transparentes de hada y pelo largo violeta. Tienen los brazos cruzados y cara de enojadas, pero siguen siendo tiernas (no dan miedo). Ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos, cuerpo entero, fondo blanco liso, sin texto. |
| `arte/personajes/princesa_sirenahada.jpeg` | Una princesa sirenahada, mitad sirena y mitad hada: cola de pez violeta y lila, alas transparentes de hada, pelo largo plateado, una coronita de perlas y caracolas. Sonríe con calma y dulzura, con las manos abiertas. Ilustración de cuento infantil, estilo cartoon tierno, contorno marrón oscuro, textura suave de lápiz de color, colores cálidos, cuerpo entero, fondo blanco liso, sin texto. |
| `arte/personajes/lobo_caballito.jpeg` | El Lobo-Caballito de Mar, guardián del mar: cabeza y melena de lobo gris celeste con anteojitos redondos, y cuerpo y cola enroscada de caballito de mar, con escamas turquesa. Lleva un pañuelo azul marino al cuello y una bolsita de cuero cruzada. Serio pero amable, de pocas palabras. Mismo estilo que el lobo de la imagen adjunta. Ilustración de cuento infantil, contorno marrón oscuro, textura suave de lápiz de color, cuerpo entero, fondo blanco liso, sin texto. |

## Objetos y recompensas del capítulo 2 (27)

Todos con el mismo final: *"Estilo cuento infantil, cartoon, contorno oscuro grueso, textura de lápiz de color, brillo dorado suave y algunos destellos, centrado, fondo blanco liso, sin texto."* Las recompensas pueden ser una escena chica.

### 1. Hacia la Isla Roja

| Archivo | Prompt |
| --- | --- |
| ✅ `arte/objetos/pez.jpeg` | Ícono de un pez plateado y celeste, chico y simpático, saltando. *(+ final)* Formas simples: se ve muchas veces y chico. |
| ✅ `arte/objetos/delfin_amigo.jpeg` | Escena chica: un delfín sonriente salta al lado de un barco de madera chico con bandera violeta, sobre olas suaves. *(+ final)* |

### 2. El mapa de las Islas Arcoíris

| Archivo | Prompt |
| --- | --- |
| ✅ `arte/objetos/regalo_capelobos.jpeg` | Ícono de un regalo envuelto en hojas grandes de palmera, atado con una cinta roja y un moño. *(+ final)* |
| ✅ `arte/objetos/rincon_playa.jpeg` | Ícono con forma de postal redondeada: una playa de arena roja con olas turquesa. *(+ final)* |
| ✅ `arte/objetos/rincon_cueva.jpeg` | Ícono con forma de postal redondeada: la entrada de una cueva de roca roja, con ondas de eco saliendo. *(+ final)* |
| ✅ `arte/objetos/rincon_volcan.jpeg` | Ícono con forma de postal redondeada: un volcán rojo dormido, con una nubecita de humo y cara tranquila durmiendo. *(+ final)* |
| ✅ `arte/objetos/rincon_palmeras.jpeg` | Ícono con forma de postal redondeada: un bosquecito de palmeras sobre tierra roja. *(+ final)* |
| ✅ `arte/objetos/rincon_mirador.jpeg` | Ícono con forma de postal redondeada: un mirador de madera en lo alto de un acantilado rojo, mirando al mar. *(+ final)* |
| ✅ `arte/objetos/mapa_islas.jpeg` | Ícono de un mapa de pergamino enrollado a medias, con siete islas de los colores del arcoíris (roja, naranja, amarilla, verde, celeste, azul y violeta) y una isla negra al final. *(+ final)* |

### 3. La Isla Naranja

| Archivo | Prompt |
| --- | --- |
| ✅ `arte/objetos/hongo_luminoso.jpeg` | Ícono de un hongo con sombrero naranja que brilla en la oscuridad, con lunares que dan luz. *(+ final)* |
| `arte/objetos/tuneles_iluminados.jpeg` | Escena chica: un túnel bajo tierra iluminado con hongos naranjas que brillan, cálido y acogedor. *(+ final)* |

### 4. La Isla Amarilla

| Archivo | Prompt |
| --- | --- |
| `arte/objetos/huesito.jpeg` | Ícono de un huesito amarillo de dibujo animado, simpático, con un brillo. *(+ final)* |
| `arte/objetos/noche_descanso.jpeg` | Escena chica: una mantita y una almohada sobre la arena amarilla, bajo un cielo de noche con estrellas y una fogata chiquita. *(+ final)* |

### 5. La Isla Celeste

| Archivo | Prompt |
| --- | --- |
| ✅ `arte/objetos/nota_cancion.jpeg` | Ícono de una nota musical celeste brillante, con un moñito. *(+ final)* |
| `arte/objetos/escape_duendecillos.jpeg` | Escena chica: un barco de madera chico se aleja de noche de una isla celeste, con duendecillos dormidos en la playa y notas musicales en el aire. *(+ final)* |

### 6. La Isla Azul

| Archivo | Prompt |
| --- | --- |
| `arte/objetos/mono_azul.jpeg` | Ícono de un monito azul colgado de una liana, simpático. *(+ final)* |
| `arte/objetos/tucan_azul.jpeg` | Ícono de un tucán azul con pico grande de colores, simpático. *(+ final)* |
| `arte/objetos/rana_azul.jpeg` | Ícono de una ranita azul brillante sobre una hoja, simpática. *(+ final)* |
| `arte/objetos/jaguar_azul.jpeg` | Ícono de un jaguar azul con manchas azul oscuro, sentado y tierno (nada de miedo). *(+ final)* |
| `arte/objetos/mariposa_azul.jpeg` | Ícono de una mariposa azul grande con alas brillantes. *(+ final)* |
| `arte/objetos/tortuga_azul.jpeg` | Ícono de una tortuga con caparazón azul, sonriente. *(+ final)* |
| `arte/objetos/paseo_selva.jpeg` | Escena chica: un sendero entre plantas y flores azules de una selva, con una mariposa azul. *(+ final)* |

### 7. La Isla Violeta

| Archivo | Prompt |
| --- | --- |
| ✅ `arte/objetos/concha_violeta.jpeg` | Ícono de una concha marina violeta, abierta en abanico. *(+ final)* Formas simples: se ve muchas veces y chico. |
| `arte/objetos/perla_calma.jpeg` | Ícono de una perla grande blanca y lila, con un brillo suave y tranquilo, dentro de una concha abierta. *(+ final)* |
| `arte/objetos/bote_escondido.jpeg` | Escena chica: un bote de madera antiguo, cubierto de algas y caracolas, escondido en una cueva marina violeta. *(+ final)* |

### 8. La última travesía

| Archivo | Prompt |
| --- | --- |
| `arte/objetos/ola.jpeg` | Ícono de una ola de mar grande y curvada, con espuma blanca. *(+ final)* |
| `arte/objetos/isla_negra_vista.jpeg` | Escena chica: un bote de madera chico en el mar, y a lo lejos una isla oscura bajo nubes grises (misteriosa pero no de terror). *(+ final)* |

## Lugar: la parada de la Isla Verde (1)

| Archivo | Prompt |
| --- | --- |
| `arte/lugares/isla_verde.gif` (un GIF de un solo cuadro sirve: pasar la imagen a GIF) | Ilustración vertical de cuento infantil para celular (9:16): una isla abandonada que alguna vez fue verde, ahora un desierto de arena con pocas plantas secas, y un muelle de madera roto y medio hundido. Un barco de madera chico con bandera violeta pasa cerca. Un poco triste pero tranquila. Estilo cartoon pintado, contorno marrón suave, colores cálidos, sin texto. |

## Fondos (12)

Todos con el mismo final: *"Ilustración vertical de cuento infantil para celular (9:16), estilo cartoon pintado, contorno marrón suave, colores cálidos y luminosos, sin personajes, sin texto."* Adjuntar `arte/fondos/etapa7-barco.jpeg` como referencia.

| Archivo | Prompt |
| --- | --- |
| ✅ `assets/backgrounds/portada_cap2.webp` | Portada: un barco de madera chico con dos mástiles, velas crema y bandera violeta con una mariposa, navegando hacia el horizonte; un delfín salta a su lado. Al fondo, siete islas de los colores del arcoíris y, muy lejos, una isla oscura bajo nubes. Atardecer. Dejar cielo libre arriba para el título. *(+ final, pero acá sí pueden verse el barco y el delfín)* |
| ✅ `assets/backgrounds/mapa_cap2.webp` | Mapa ilustrado del mar, visto desde arriba, como mapa de tesoro de cuento: abajo un muelle con un pueblito; subiendo en zigzag, siete islas, una de cada color del arcoíris (roja, naranja, amarilla, verde desierta, celeste, azul con selva, violeta); arriba de todo, una isla negra bajo nubes grises. Mar azul con olitas, sin caminos dibujados. *(+ final)* |
| ✅ `assets/backgrounds/cap2_isla_negra.webp` | Mar abierto visto desde la proa de un barco de madera; a lo lejos, una isla negra y misteriosa bajo nubes oscuras de tormenta. Misterioso pero no de terror. *(+ final)* |
| ✅ `assets/backgrounds/cap2_stage_1.webp` | Mar abierto y calmo al atardecer, con aletas de delfín asomando entre olas suaves y una isla roja a lo lejos. *(+ final)* |
| `assets/backgrounds/cap2_stage_2.webp` | La Isla Roja: playa de arena roja, palmeras, una cueva en las rocas rojas, un volcán dormido y un mirador de madera arriba de un acantilado. *(+ final)* |
| `assets/backgrounds/cap2_stage_3.webp` | La Isla Naranja: colinas naranjas con entradas redondas a túneles bajo tierra, iluminadas con hongos que brillan. *(+ final)* |
| ✅ `assets/backgrounds/cap2_stage_4.webp` | La Isla Amarilla: playa de arena amarilla con una canchita de pelota hecha con palitos y caracolas. Tarde soleada. *(+ final)* |
| `assets/backgrounds/cap2_stage_5.webp` | La Isla Celeste de noche: casitas hechas con barcos viejos dados vuelta, faroles y notas musicales flotando en el aire. *(+ final)* |
| `assets/backgrounds/cap2_stage_6.webp` | La Isla Azul: una selva preciosa de plantas, flores y lianas azules, con luz que entra entre las hojas. *(+ final)* |
| `assets/backgrounds/cap2_stage_7.webp` | La Isla Violeta: una laguna de agua violeta con rocas, perlas y caracolas, y una cueva marina. *(+ final)* |
| ✅ `assets/backgrounds/cap2_stage_8.webp` | Mar en tormenta: olas grandes, nubes oscuras y lluvia, pero con un poco de luz entre las nubes (emocionante, no de terror). *(+ final)* |
| ✅ `assets/backgrounds/tienda_mar.webp` | Una tiendita flotante en el mar, sobre una balsa de madera, con un toldo a rayas, estantes con frascos, redes, caracolas y faroles. *(+ final)* |
