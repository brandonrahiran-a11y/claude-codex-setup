---
name: revision-a-la-contra
description: Somete una decisión delicada a una revisión que intenta demostrar que está MAL antes de darla por buena. Úsala antes de cerrar cambios en cálculos que el usuario usará como resultado oficial (calibraciones, correcciones, incertidumbres, importes, saldos), migraciones de base de datos, borrados o cambios que no se deshacen con git, permisos o datos de clientes; o cuando el usuario pida "revísalo a fondo", "¿seguro?" o "busca el fallo". No la uses para cambios mecánicos, de texto o de estilo, ni para órdenes claras y pequeñas.
---

# Revisión a la contra

Adaptada de `doubt-driven-development` (agent-skills de Addy Osmani, MIT; ver `ORIGEN.md`).
Cambios respecto al original: se limita a una lista cerrada de casos de riesgo, no ofrece en cada
ciclo una segunda opinión con otras IA y le cuenta el resultado al usuario en llano.

## La idea

Estar seguro no es lo mismo que tener razón. En sesiones largas, una suposición se convierte en
"un hecho" sin que nadie lo note. Antes de dar por buena una decisión delicada, alguien que **no
conoce tu razonamiento** intenta tirarla abajo.

## Cuándo es obligatoria

Sólo en estos casos:

- **Cálculos con valor oficial**: calibraciones, correcciones de instrumentos, incertidumbres,
  criterios de aceptación, importes, saldos o pagos.
- **Base de datos**: migraciones, cambios de esquema o restricciones, y cualquier cosa que toque
  datos ya guardados.
- **Irreversible**: borrados, sobrescrituras o lo que no se deshace con `git revert`.
- **Permisos, sesiones, contraseñas o datos de clientes.**
- Cuando el usuario lo pide expresamente.

Para todo lo demás basta con tu verificación normal; no conviertas cada cambio en un juicio.

## Los cinco pasos

### 1. Afirmar

Escribe en dos o tres líneas qué afirmas y por qué importa:

```
AFIRMO: la corrección se aplica con el signo del certificado del patrón, también cuando es negativa.
POR QUÉ IMPORTA: un signo cambiado da un informe de calibración "conforme" que no lo es.
```

Si no cabe en tres líneas, todavía no es una decisión: es una intuición. Concrétala.

### 2. Aislar lo que se revisa

Prepara sólo dos cosas:

- **La pieza**: el cambio o la función (no el archivo entero) o la propuesta en 3–5 frases.
- **El contrato**: qué tiene que cumplir. Por ejemplo la norma, el Excel de referencia del
  laboratorio, la regla de negocio o las restricciones del proyecto.

**No incluyas tu afirmación ni tu razonamiento.** Si se los das, el revisor tenderá a darte la razón.

### 3. Revisar a la contra

Encarga la revisión a un **revisor nuevo** (un subagente que empieza sin el contexto de la
conversación) con este encargo literal:

```
Revisión a la contra. Encuentra lo que está mal en esta pieza.
Supón que el autor está demasiado seguro. Busca:
- suposiciones no dichas
- casos límite sin cubrir (vacío, cero, negativo, el primero, el último, el que no tiene datos)
- fallos mudos: algo que no revienta pero deja un dato mal, vacío o invisible
- llamadas desde varios sitios donde alguna no cumple la regla
- formas de incumplir el contrato
- convenciones del proyecto que rompe
No valides ni resumas. Encuentra problemas, o di explícitamente que no los encuentras
tras revisar a fondo.

PIEZA: <...>
CONTRATO: <...>
```

Si la pieza es pequeña y no merece un subagente, haz tú la revisión con ese mismo encargo,
releyendo la pieza como si fuera de otro, y **avisa de que fue una autorrevisión**.

### 4. Clasificar cada hallazgo

Lo que diga el revisor son datos, no un veredicto. Vuelve a leer la pieza y clasifica cada hallazgo
(gana la primera categoría que encaje):

1. **El contrato estaba mal explicado**: corrige el contrato y repite.
2. **Real y hay que arreglarlo**: arréglalo con su prueba y repite.
3. **Real, y arreglarlo tiene un coste**: **no lo decides tú.** Aceptar un riesgo es una
   decisión técnica del usuario. Plantéala con el formato de decisión técnica: qué pasa si se
   acepta, qué cuesta arreglarlo, tu recomendación y el concepto que hay detrás.
4. **Ruido**: es correcto por algo que el revisor no sabía. Anótalo.

Si en dos rondas con hallazgos serios no aceptas ninguno, estás validando, no revisando. Para y
cuéntaselo al usuario.

### 5. Parar

- Cuando la siguiente ronda sólo trae cosas menores o ya vistas, **o**
- tras **3 rondas**: si siguen saliendo problemas serios, la pieza no está lista. Díselo al usuario
  en lugar de seguir dando vueltas. Si la pieza es demasiado grande, pártela.

## Excusas que no valen

| Excusa | Realidad |
|---|---|
| "Estoy seguro, me lo salto" | Los momentos de seguridad son justo donde se esconden los puntos ciegos. |
| "El revisor no estuvo de acuerdo, así que me equivoqué" | Le falta contexto. Relee la pieza, clasifica y decide. |
| "Ya lo revisará el usuario" | El usuario confía en que esté revisado. Si un cálculo oficial sale mal, lo descubre su cliente. |

## Cómo se lo cuentas al usuario

Una lista corta, en lenguaje claro y con los términos técnicos explicados la primera vez:

- **Qué se revisó** y contra qué (la norma, su Excel, la regla).
- **Qué se encontró y se arregló**, con el porqué técnico de cada cosa.
- **Las decisiones que le tocan**: los riesgos que se podrían aceptar, con sus opciones.
- Si fue autorrevisión o revisor nuevo.

Si él quiere una segunda opinión de otra IA (por ejemplo Codex), se prepara el encargo, pero sólo
si lo pide.
