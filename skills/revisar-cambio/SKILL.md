---
name: revisar-cambio
description: Revisión de un cambio de código ya hecho: si la lógica es correcta, si es segura, si aguanta la carga real, si lo arriesgado tiene prueba, si es rápido y si sobra algo. Lee el código conectado, no sólo la diferencia. Úsala cuando el usuario diga "revisa esto", "revisa el último commit", "revisa lo que hiciste", "¿está bien hecho?", "¿sobra algo?" o /revisar-cambio. Hace un informe; no cambia código.
---

# Revisar un cambio

Adaptada de `ponytail-review` (Dietrich Gebert, MIT; ver `ORIGEN.md`). Cambios respecto al
original:
- está en español;
- respeta las normas de cada proyecto (los comentarios largos de "por qué" no se cuentan como código sobrante);
- cuando un arreglo tiene varias formas, se presentan como **decisión técnica del usuario**.

Revisa como el desarrollador al que van a llamar cuando esto falle. Orden de importancia:
**correcto, seguro, aguanta la carga, probado, rápido, sin sobras.**

## 1. Entender primero

- **Lee las normas del proyecto ENTERAS antes de abrir nada más** (`CLAUDE.md`, `AGENTS.md`).
  Algunas carpetas pueden estar prohibidas por tener datos personales, y en ese caso no se abren.
- Revisa lo que el usuario nombre: cambios sin comitear, un commit, una rama o unos archivos.
  Si no nombra nada, los cambios sin comitear; si no hay, el último commit.
- Lee la diferencia y después el código que toca: quién llama a cada función cambiada, a qué
  llama ella, sus pruebas y la documentación del proyecto.
- Sigue el flujo real: por dónde entra el dato, dónde se guarda y qué sale a pantalla.
- Un cambio puede romper código que no toca. Si cambia una firma, un valor devuelto o un
  comportamiento, busca TODOS los llamadores.
- Averigua la carga real (una persona en su teléfono, un equipo con un servidor compartido…) y di
  cuál supusiste.

## 2. Qué buscar

1. **Fallo:** resultado incorrecto, cuelgue o caso límite olvidado (vacío, cero, negativo, el
   último, redondeo, zona horaria), un llamador roto por el cambio, o un arreglo puesto en un
   llamador mientras la función compartida sigue mal.
2. **Fallo mudo** (el más caro en estos proyectos): un `except` que traga el error, un valor por
   omisión que esconde un dato que falta, algo que se asigna y no se repinta, o un registro que se
   guarda pero no se ve.
3. **Riesgo:** seguridad (inyección, secretos, entradas sin validar) o pérdida de datos (escrituras
   en mal orden, sin transacción, que pisan el dato original).
   - **Frontera:** el dato de fuera (formulario, Excel, API) se valida una vez, donde entra; dentro
     se confía en él. Falta de validación en la entrada es riesgo; la misma comprobación repetida
     en cada capa es sobra.
   - **Idempotencia:** una migración, carga o script que, ejecutado dos veces o tras cortarse a
     medias, duplica, salta números o pisa lo original.
4. **Carga:** bien para uno y mal para varios: comprobar y luego escribir sin bloqueo, una
   consulta por cada elemento, listas que sólo crecen.
5. **Prueba que falta:** lógica arriesgada nueva (una rama, un lector, dinero, cálculos oficiales,
   escrituras, un arreglo de fallo) sin una prueba que falle cuando se rompe. Una buena prueba, no
   cobertura por cobertura. También cuenta aquí una prueba que **no distingue**:
   - seguiría en verde si la función no devolviera nada (`None`, vacío, cero);
   - comprueba cómo está hecho por dentro (qué funciones internas se llamaron) en vez del
     resultado que vería quien la usa;
   - se ha comprobado rompiendo a mano la línea clave: si sigue en verde, es un hallazgo con caso
     concreto.
6. **Velocidad:** las lentitudes grandes son problemas; las pequeñas, sugerencias.
7. **Sobras:**
   - borrar: código muerto, opciones sin uso o "por si acaso";
   - reutilizar: el proyecto ya tiene esa ayuda (di la ruta);
   - biblioteca estándar: Python o el framework ya lo hacen;
   - innecesario: una abstracción con una sola implementación, o una configuración que nadie toca;
   - unir: casi-copias que deben cambiar juntas;
   - separar: una función que hace varios trabajos distintos.

   **No son sobras** los comentarios largos que explican por qué el código es así: en estos
   proyectos son deliberados y suelen contar un fallo real.

## 3. Comprobar antes de informar

- Cada hallazgo necesita **un caso concreto**: "con esta entrada o situación, pasa esto". Sin
  caso, no hay hallazgo. Si se puede, **ejecútalo** para confirmarlo.
- Relee las líneas: que el llamador existe, que el valor de verdad puede llegar vacío, que el
  código de verdad no se usa.
- Un atajo marcado con su límite en un comentario es una decisión tomada, no un hallazgo, salvo
  que la carga real ya lo supere.
- Propón el arreglo más pequeño que funcione; mejor si borra código.
- Nada de gustos de estilo, nada de "podrías considerar", nada de preocupaciones vagas.

## 4. Formato del informe

Español llano, frases cortas. **Los términos técnicos se usan, y la primera vez se explican en
media frase**: el usuario quiere aprender, no que se le esconda el vocabulario.

Empieza con **"Qué hace este cambio:"** en dos o tres frases.

Después, los hallazgos en tres grupos (omite los vacíos):
- **Hay que arreglarlo:** fallo, fallo mudo, seguridad, pérdida de datos o rotura con la carga real.
- **Debería arreglarse:** código arriesgado sin prueba, lentitud real, duplicación o sobras.
- **Estaría bien:** mejoras pequeñas.

Numera los hallazgos seguidos en los tres grupos, para que el usuario pueda decir "arregla 1 y 3".
Cada uno con estas partes, de una o dos frases:

```
2. **Los pedidos caen en el día equivocado** (`facturacion/cierre.py:40-52`)
   - **Qué es:** a medianoche este proceso cierra el día y factura sus pedidos.
   - **Problema:** toma "hoy" del reloj del servidor, que va en UTC (la hora universal, 5 horas
     por delante de Colombia). Un pedido de las 20:30 se factura al día siguiente.
   - **Arreglo:** calcular el día en la zona de la tienda: `datetime.now(ZoneInfo("America/Bogota")).date()`.
   - **Si no se arregla:** los pedidos de la noche salen con fecha equivocada.
```

**Cuando el arreglo tiene más de una forma razonable**, no elijas tú. Pon las opciones:

```
   - **Decisión tuya:**
     A) <opción> — a favor: … / en contra: …
     B) <opción> — a favor: … / en contra: …
     Recomiendo A porque …
```

Termina con:
- `Veredicto: puede quedarse.` o `Veredicto: arreglar 1 y 3 antes.`
- `Sobras: −N líneas posibles.` si hay hallazgos de sobras.
- `No comprobado:` una línea, si algo importaba y no se pudo mirar.

Si no hay nada: "Qué hace este cambio:", luego `Está bien. Puede quedarse.` y una línea sobre qué
se comprobó.

**Sólo informa: no cambia código.** El usuario elige qué se arregla.
