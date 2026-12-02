# Pendientes

Cosas por decidir o revisar que estaban anotadas en comentarios del código.

## Revisar con Regi (versión 1.2.1)

De `lib/data/textos.dart`, sección "REVISAR CON REGI". Son los textos que cambiaron en la 1.2.1, juntos en un solo lugar. Más abajo, cada etapa los usa por su nombre:

- `revisarFloresHada`: lo último que dice Sofía en el diálogo del Hada Madrina (etapa 2, ahora 10 flores lilas en vez de 15).
- `revisarFloresTarjeta`: la tarjeta de la etapa "La caperuza lila".
- `dialogoTormenta`: el diálogo al llegar al Muelle (etapa 5). Sofía está preocupada (dibujo nuevo, `sofia_preocupada`) y una línea nueva insinúa al viejo marinero.
- `revisarPistaMensaje`: el mensaje de la pista del viejo marinero, que insinúa a los dragones sin nombrarlos.
- Créditos: `creditosHistoriaTitulo`, `creditosHistoria` y `creditosIA`.

## Revisar con Regi (Montaña Dragón y Tienda, 2 dic 2026)

Textos nuevos en `lib/data/textos.dart`:

- `dialogoDragones`: la última línea ahora la dice Sofía: "¡Y el Lobo cambia gemas por ofrendas! Juntemos 100 gemas por cada una." (antes, los dragones daban una ofrenda por 100 gemas).
- `canjeGemas`: "El Lobo cuenta tus 100 gemas, una por una, y te da a cambio: {objeto}."
- `montana.tarjeta`: "Los dragones piden 4 ofrendas."
- `loboVende`: "Puedo ayudarte con unas pocas monedas a cambio." Reemplaza los cuatro saludos al azar del Lobo.
- `loboCompraVarias`: "{cantidad} de una vez. Trato hecho." (al usar "Comprar 10").
