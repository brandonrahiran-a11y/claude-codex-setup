---
name: entrevista
description: Aclara qué quiere de verdad el usuario antes de construir algo nuevo, con preguntas de una en una y una propuesta en cada una. Úsala cuando pida una función, pantalla o herramienta nueva sin decir para quién es, qué problema resuelve o cómo sabrá que funciona; o cuando diga "entrevístame", "ayúdame a pensarlo" o "no sé bien lo que quiero". No la uses para arreglos, cambios pequeños o peticiones ya concretas, ni cuando el usuario diga que lo haga directamente.
---

# Entrevista

Adaptada de `interview-me` (agent-skills de Addy Osmani, MIT; ver `ORIGEN.md`).
Cambios respecto al original:
- sin porcentajes de confianza;
- con una propuesta recomendada en cada pregunta, para que responder sea elegir y no redactar;
- con una segunda parte de **decisiones técnicas**, que el original no tiene. El usuario
  quiere tomarlas él para aprender y participar en el proyecto.

## La idea

Lo que alguien pide y lo que necesita no siempre coinciden: pide "un panel" porque es lo que suele
pedirse, cuando lo que le falta es "una lista". El momento más barato para descubrirlo es **antes
de escribir código**.

## Antes de preguntar nada

Mira lo que ya sabes: la memoria, las normas del proyecto y el código. **No preguntes datos que
puedes averiguar tú** (qué versión se usa, dónde está una función). Sí pregunta lo que es decisión
del usuario, que es de dos tipos:

1. **El qué:** para qué lo quiere, para quién es, qué es "funciona" y qué queda fuera.
2. **El cómo:** las decisiones técnicas que tienen más de una opción razonable (ver abajo).

## Cómo se pregunta

**Una pregunta por mensaje**, siempre con tu propuesta:

```
Pregunta: ¿Quién va a usar esto: tú solo, o también los técnicos en campo?
Mi propuesta: los técnicos, porque mencionaste que llenan el formato en sitio.
Si es así, tiene que funcionar bien en el móvil.
```

- Lenguaje claro. Los términos técnicos se usan y, la primera vez, se explican en media frase.
- Si hay opciones claras, ofrece 2 o 3 y marca cuál recomiendas.
- Espera la respuesta antes de la siguiente pregunta: la segunda suele depender de la primera.
- **El qué: unas 5 preguntas como mucho.** Si con eso no está claro, dilo: "falta algo de fondo,
  ¿lo vemos de otra forma?".

## Señales de "lo que debería querer" en vez de "lo que quiero"

Si responde con frases como "que sea escalable", "como lo hacen todos", "lo profesional" o
"supongo que hay que…", pregunta:

> "Si no tuvieras que justificárselo a nadie, ¿qué querrías de verdad?"

## Segunda parte: las decisiones técnicas

Cuando el qué esté claro, antes del resumen, repasa **cómo** se va a construir y saca las
decisiones que tienen más de una opción razonable. Por ejemplo:
- dónde vive la lógica (dominio, vista, base de datos);
- cómo se guarda el dato (tabla nueva, columna o fila aparte);
- qué biblioteca o qué patrón del proyecto se usa;
- cómo se prueba;
- qué se sacrifica (sencillez o flexibilidad, rapidez o exactitud).

Plantea cada una con el formato de **decisión técnica** (una por mensaje):

```
Decisión técnica: <qué hay que decidir>
  A) <opción> — a favor: … / en contra: …
  B) <opción> — a favor: … / en contra: …
  Recomiendo A porque …
  Para entenderlo: <el concepto que hay detrás, en 1–2 líneas>
```

- La línea **"Para entenderlo"** es la que hace que la decisión enseñe algo. No la omitas.
- No es una decisión técnica lo que tiene una sola respuesta correcta en este proyecto (una
  norma de `AGENTS.md`, el patrón que ya usa todo el código) ni lo puramente mecánico (nombres
  obvios, formato). Eso lo haces tú y lo mencionas en el resumen.
- Si el usuario dice "decide tú" en algo técnico, decide, dile qué elegiste y por qué en una
  línea, y sigue.

## El resumen para confirmar

Cuando puedas predecir sus respuestas a las siguientes preguntas, para y escribe:

```
Esto es lo que entiendo que quieres:

- Qué:              <una línea>
- Para quién:       <una línea>
- Para qué:         <el problema que resuelve>
- Sabremos que va:  <cómo se comprueba>
- Límite:           <lo que no puede cambiar: norma, datos, plazos>
- Fuera:            <lo que NO vamos a hacer ahora>
- Cómo:             <las decisiones técnicas tomadas, una por línea, con quién la tomó>

¿Es así, o corrijo algo?
```

La línea **"Fuera"** es obligatoria: la mitad de los malentendidos están en lo que no se iba a hacer.

## Qué cuenta como "sí"

- "Sí", "así es", "adelante" (después de ver el resumen): **sí**.
- "Lo que tú veas" o "como creas mejor": **no es un sí**. Ofrece dos opciones concretas y que elija una.
- "Suena bien": pregunta una sola vez si corregiría algo. Si dice que no, vale como sí.

## Al confirmar

Entrega el resumen confirmado y **detente**: no empieces a programar en ese mismo turno.
Ofrece, en una línea, el siguiente paso: hacer un plan, empezar a construir, o guardar el resumen
en la memoria del proyecto si es un trabajo de varios días.
