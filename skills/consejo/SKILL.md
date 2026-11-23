---
name: consejo
description: Someter una decisión importante a un consejo de cinco enfoques (Contrario, Primeros principios, Expansivo, Forastero, Ejecutor) en el que Claude y Codex opinan cada uno por su lado, se revisan entre ellos de forma anónima y terminan en un veredicto con un solo primer paso. Úsalo cuando el usuario diga «consejo», «pásalo por el consejo», «ponlo a prueba» o «no sé qué elegir», o cuando haya una decisión con varias opciones y algo en juego (arquitectura, rediseño, estrategia de inversión, cómo organizar el trabajo). En ese segundo caso, propónselo y espera su sí. No lo uses para preguntas con una sola respuesta correcta, ni para escribir textos, ni para depurar un fallo (para eso está codex-colaboracion).
---

# Consejo

Una sola respuesta no dice si es buena o floja. El consejo hace que la pregunta pase por
cinco enfoques que chocan entre sí. Después cada enfoque critica a los otros sin saber de
quién es cada respuesta, y al final sale un veredicto claro.

La idea viene del *LLM Council* de Karpathy: varios **modelos distintos** responden y se
revisan entre ellos. Por eso aquí uno de los cinco enfoques lo hace **Codex** y no Claude.
Ver `ORIGEN.md`.

## Antes de empezar

- **Se convoca solo si el usuario lo pide o acepta la propuesta.** Un consejo completo son
  unos 10 subagentes y 2 llamadas a Codex: es caro y tarda varios minutos.
- **Lo de Codex sale del equipo** (es un servicio de OpenAI). Si el usuario pidió el consejo,
  eso ya cuenta como su sí para las 2 llamadas a Codex de esta sesión. Si el tema toca datos
  privados (pacientes, personas, dinero real), di que Codex solo verá un resumen anonimizado
  o hazlo **solo con Claude** si el usuario lo prefiere.
- **Dos tamaños:**
  - **Completo**: los 5 enfoques, la revisión anónima y el veredicto. Para decisiones caras
    de deshacer.
  - **Rápido**: los 5 enfoques y el veredicto, sin revisión. Para decisiones medianas.
  Si el usuario no dice nada, propón el que corresponda en una línea y sigue.

## Los cinco enfoques

No son cargos ni personajes, sino maneras de pensar que chocan entre sí.

1. **El Contrario.** Da por hecho que la idea tiene un fallo fatal y lo busca: qué falta, qué
   va a fallar, qué pregunta se está evitando. Si todo parece sólido, busca más hondo.
   **Lo hace Codex.** Un modelo distinto encuentra fallos que el mismo modelo no ve en sí mismo.
2. **Primeros principios.** Pregunta qué se está intentando resolver de verdad, quita los
   supuestos y reconstruye el problema. A veces lo más valioso es «la pregunta está mal».
3. **El Expansivo.** Busca lo bueno que nadie ve: qué podría ser más grande, qué oportunidad
   cercana hay, qué se está infravalorando. El riesgo no le toca (eso es del Contrario).
4. **El Forastero.** No sabe nada del usuario, del proyecto ni de su historia; responde solo
   a lo que tiene delante. Caza lo que para el usuario es obvio y para cualquier otro es
   confuso. **No recibe el contexto del proyecto**, solo la pregunta.
5. **El Ejecutor.** ¿Se puede hacer y cuál es el camino más corto? ¿Qué se hace el lunes por
   la mañana? Si una idea brillante no tiene primer paso, lo dice.

Tensiones: Contrario contra Expansivo (riesgo contra potencial), Primeros principios contra
Ejecutor (repensarlo todo contra hacerlo ya); el Forastero mantiene honestos a los demás.

## Paso 1. Plantear la pregunta

1. **Reúne el contexto tú.** Lee lo que haga falta: el `AGENTS.md` y el `CLAUDE.md` del
   proyecto, la memoria relevante y los archivos que el usuario nombró. Dedícale poco tiempo:
   busca los 2 o 3 datos que convierten consejos genéricos en concretos.
2. **Escribe la pregunta planteada** en el scratchpad (`consejo-pregunta.md`) con:
   la decisión y las opciones; el contexto clave (etapa del proyecto, restricciones, números,
   lo que ya se probó); qué está en juego. Sé neutral: no metas tu opinión ni empujes hacia
   una opción.
3. **Quita los datos privados**: nada de nombres, RUT, folios, historias de pacientes,
   montos personales, rutas con el nombre del usuario ni correos. Esta pregunta la van a leer
   Codex y los subagentes.
4. Si la pregunta es demasiado vaga, haz **una** pregunta aclaratoria y sigue.

## Paso 2. Los cinco enfoques, en paralelo

Lánzalo todo en el **mismo mensaje**, para que ninguna respuesta influya en otra:

- **Codex (Contrario)**, en segundo plano, con el script de `codex-colaboracion`:
  ```bash
  S="$HOME/.claude/skills/codex-colaboracion/scripts/codex-run.sh"
  bash "$S" revisar "<carpeta>" "<scratchpad>/consejo-contrario.txt" "<scratchpad>/consejo-contrario.md"
  ```
  `<carpeta>` es una carpeta vacía del scratchpad (`consejo-codex/`). Así Codex no lee nada
  del equipo, salvo que la decisión sea sobre código y haga falta mirarlo: entonces usa el
  proyecto (o un clon limpio si tiene datos privados, como dice `codex-colaboracion`).
- **Cuatro subagentes de Claude** (Primeros principios, Expansivo, Forastero, Ejecutor).

Plantilla del encargo (escríbela con Write; para Codex va en el archivo de prompt):

```
Formas parte de un consejo de cinco enfoques. Tu enfoque es: <nombre>.
Cómo piensas: <descripción del enfoque>.

La pregunta que trae el usuario:
---
<pregunta planteada>      (para el Forastero, solo la decisión y las opciones, sin contexto)
---

Responde desde tu enfoque. Sé directo y concreto. No busques el equilibrio: los otros
enfoques cubren lo que tú no cubres. Si ves un fallo fatal o un potencial enorme, dilo.
Entre 150 y 300 palabras, en español, sin introducción.
```

Si Codex falla o tarda más de 10 minutos, sigue sin él con un subagente de Claude como
Contrario, y dilo en el veredicto.

## Paso 3. Revisión anónima (solo en el consejo completo)

1. Junta las cinco respuestas y **asígnales letras de la A a la E al azar** (el orden no debe
   delatar quién es quién). Guarda la correspondencia para ti.
2. Lanza en el mismo mensaje cinco revisores: **uno es Codex** (modo `revisar`, mismo script,
   carpeta vacía) y cuatro son subagentes de Claude. Los de Claude reciben la pregunta
   planteada y las cinco respuestas anónimas. **Codex recibe solo las cuatro respuestas de
   Claude** (con letras de la A a la D, en otro orden al azar): en la primera prueba
   (23/11/2026) eligió su propia respuesta como la mejor en los dos consejos, seguramente
   porque reconoce su estilo. Quita también de las respuestas los enlaces y las rutas que
   delaten quién escribió cada una. Todos contestan:
   1. ¿Qué respuesta es la más sólida y por qué?
   2. ¿Cuál tiene el mayor punto ciego y cuál es?
   3. ¿Qué se les escapó **a las cinco** que el consejo debería considerar?
   En menos de 200 palabras, en español, citando las respuestas por su letra.

## Paso 4. Veredicto

El presidente eres tú: tienes la pregunta, las cinco respuestas con su autor y las revisiones.
Si un revisor de Claude elige la respuesta de Claude (o al revés) y los demás no, pésalo menos:
puede ser sesgo hacia su propio estilo. Comprueba tú las afirmaciones técnicas que decidan el
veredicto (una línea de código, un dato), como se hizo con `main.js:44` en la primera prueba.
No te limites a contar votos: si el que disiente tiene el mejor argumento, dale la razón y
explica por qué. Tampoco defiendas la opción que tú habrías elegido antes del consejo.

Preséntalo en el chat, sin archivos, con esta forma:

```
## Veredicto del consejo: <tema>
### En qué coinciden
Lo que varios enfoques dijeron por separado. Señal de alta confianza.
### En qué chocan
Los desacuerdos de verdad, con los dos lados y por qué gente razonable discrepa.
### Puntos ciegos que salieron en la revisión
Lo que solo apareció al cruzarse las críticas. (En el consejo rápido, omítelo.)
### Recomendación
Una respuesta clara. Nada de «depende».
### Lo primero que hay que hacer
Un solo paso concreto.
```

Después, en una línea: qué dijo Codex que Claude no dijo (o si coincidieron). Sirve para ir
viendo cuánto aporta el segundo modelo.

## Reglas del usuario que mandan sobre el veredicto

- **Las decisiones técnicas son del usuario.** El veredicto es una recomendación; no empieces
  a programar lo que recomienda sin su sí.
- En **inversion-aprendizaje**, el consejo ayuda a elegir qué probar, pero no puede afirmar
  que una estrategia «funciona» ni «supera a SPY»: eso solo lo dice un backtest hecho con
  `validar-estrategia`. Y nunca es una recomendación de dinero real.
- En el **Asistente de informes**, el consejo puede opinar sobre el diseño, la estructura o el
  flujo, nunca sobre un paciente concreto.
- Guarda la transcripción solo si el usuario lo pide. En ese caso, en la carpeta del proyecto
  que él indique, como `consejo-<AAAA-MM-DD>-<tema>.md`, y sin datos privados.
