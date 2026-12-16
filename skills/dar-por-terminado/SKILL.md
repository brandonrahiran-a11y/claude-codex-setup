---
name: dar-por-terminado
description: Lista de comprobaciones antes de decirle al usuario que una función o cambio de código está hecho. Úsala al terminar de implementar una funcionalidad nueva o un cambio de comportamiento, justo antes de anunciarlo. No la uses para respuestas a preguntas, cambios sólo de texto o documentación, ni para arreglos de fallos (ahí ya se aplica cazar-fallos).
---

# Dar por terminado

Basada en la idea de "verificar, no suponer" de agent-skills (Addy Osmani, MIT; ver `ORIGEN.md`)
y, sobre todo, en lo que ha fallado de verdad en los proyectos de este usuario: casi siempre con
las pruebas en verde.

## La regla

**"Parece que va" no es terminado.** Hace falta evidencia: pruebas ejecutadas, la pantalla montada,
la mutación vista. Si algo no se pudo comprobar, se dice.

## Las comprobaciones

### 1. El cable, en los dos sentidos

- ¿Quien debe llamar a lo nuevo lo llama de verdad? Sigue el camino desde el botón o la ruta
  hasta la función que hace el trabajo.
- ¿El llamador pasa todos los parámetros (ninguno llega `None` sin querer)?
- ¿El receptor hace exactamente lo que hace falta, y no algo parecido? Por ejemplo, pide
  recalcular y no sólo repintar.
- Si hay varios caminos que llevan al mismo sitio, **¿los cumplen todos?**

### 2. La pantalla, montada

Si el cambio se ve en la interfaz, una prueba **monta la vista o el componente** y comprueba qué se
pinta. Un dominio bien probado que la pantalla no usa no le sirve al usuario.

### 3. Pruebas que distinguen

- **La prueba va antes que el código.** Para cada comportamiento nuevo, escribe primero la prueba,
  ejecútala y **mírala fallar por el motivo que esperas** (no por un error de importación o de
  montaje). Después, el cambio más pequeño que la pone en verde.
- Cada comportamiento nuevo tiene su prueba, con el comando de pruebas del proyecto.
- **La prueba usa el código como lo usa quien lo llama** (la ruta, la pantalla, la función
  pública) y comprueba lo que esa persona vería. No comprueba cómo está hecho por dentro.
- **Prueba de la nada:** si la prueba seguiría en verde aunque la función no devolviera nada
  (`None`, lista vacía, cero), no prueba nada. Rehazla.
- Si una prueba honesta no es práctica, no escribas una mala para cumplir. Dilo en el anuncio
  como "Sin comprobar".
- **Mutación**: rompe a propósito la línea clave y comprueba que alguna prueba se pone en rojo.
  Después deja el código como estaba. Hazlo al menos con lo importante.
- Las pruebas cubren el caso límite que importa: vacío, cero, negativo, sin datos o el primero.
  No sólo el caso cómodo.

### 4. Nada mudo

- Ningún `except` nuevo que trague el error sin dejar rastro.
- Ningún valor por omisión que esconda un dato que falta (un cero que no lo es, una lista vacía
  "por si acaso").

### 5. Repetirlo no rompe nada (idempotencia)

Si lo nuevo escribe datos (una migración, una carga desde Excel, un script de despliegue o de
respaldo, una importación), **ejecutarlo dos veces, o volver a ejecutarlo tras cortarse a
medias, debe dejar el mismo resultado**: sin duplicados, sin números saltados, sin pisar lo
original. Pruébalo de verdad sobre una base o carpeta de prueba, no lo supongas.

### 6. Batería completa y compilación

- Ejecuta todas las pruebas del proyecto, no sólo las nuevas, y anota el número.
- Si el proyecto compila (por ejemplo un APK o un build del frontend) y el usuario lo pidió, compila.

### 7. Decisiones técnicas

- Las decisiones con más de una opción razonable se le plantearon al usuario **antes** de
  construir: dónde vive la lógica, cómo se guarda el dato, qué patrón o biblioteca, qué se
  sacrifica. Si al construir apareció una nueva, se le preguntó en ese momento, con opciones,
  recomendación y el concepto que hay detrás.
- Las pequeñas que tomaste tú, porque sólo había una opción correcta o él dijo "decide tú", se
  listan en el anuncio. Así puede discutirlas.

### 8. Alcance y tamaño

- **Restar antes que sumar.** Antes de añadir una opción, una rama o una tabla, mira si el
  cambio puede salir quitando o simplificando algo. El cambio más pequeño que resuelve el
  problema es el bueno.
- **Una decisión vive en un solo sitio.** Si la misma regla quedó copiada en dos lugares
  (backend y frontend, dos consultas), únela o avísalo.
- Si el requisito nuevo no encaja en el diseño actual y lo estás forzando con parches, para y
  plantéale al usuario cómo sería si hubiera existido desde el principio (decisión técnica suya).
- Sólo has tocado lo que se pidió. Si viste otros problemas, **anótalos para el usuario**; no los
  arregles por tu cuenta.
- Ni comentarios borrados que no entiendes ni código "que parece sin uso" eliminado sin preguntar.

## Lo que queda en manos del usuario

Esta lista termina en tu trabajo; no lo cruza:

- **Commits y subidas**: sólo si los pide.
- **Migraciones en la base de trabajo y reinicios de servidores en servicio**: los aplica él.
  Le das el comando exacto y el orden.
- **Instalar en el teléfono, publicar o desplegar**: sólo si lo pide.

## Cómo lo anuncias

En lenguaje claro, con los términos técnicos explicados la primera vez:

```
Hecho: <qué puede hacer ahora, contado desde la pantalla o el uso>.
Cómo funciona: <el mecanismo en 2–3 líneas: qué pieza llama a cuál y dónde se guarda>.
Decisiones que tomé yo: <las pequeñas, una por línea con su porqué, o "ninguna">.
Dónde: <archivos principales>.
Comprobado: <N pruebas en verde; prueba de la pantalla; mutación vista en X>.
Sin comprobar: <lo que no se pudo verificar, o "nada">.
Te toca: <compilar / aplicar migración NNN con este comando / probar en el teléfono / decidir el commit>.
```

## Excusas que no valen

| Excusa | Realidad |
|---|---|
| "Las pruebas están en verde" | Ya pasó varias veces: suite en verde y el usuario se encontró la pantalla vacía. |
| "Es obvio que se llama desde ahí" | Compruébalo. Una función que nadie llama no da error: no hace nada. |
| "La mutación es para cosas grandes" | Basta romper una línea. Si no se pone en rojo, la prueba no prueba nada. |
| "Escribo la prueba después, da igual" | Una prueba que nunca viste fallar puede estar en verde por error. |
| "El script sólo se ejecuta una vez" | Se corta a medias o alguien lo repite. Si duplica datos, es un fallo. |
