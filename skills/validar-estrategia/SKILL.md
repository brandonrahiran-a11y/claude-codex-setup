---
name: validar-estrategia
description: Protocolo para probar una estrategia o un modelo de inversión en el proyecto inversion-aprendizaje (backtest con ETF, solo simulación) sin engañarse. Úsala antes de correr o de encargar a Codex un backtest nuevo, al cambiar el modelo predictivo (variables, horizonte, umbral, calibración) o sus parámetros, y antes de decir que una estrategia «funciona» o «supera a SPY». No la uses para cambios del panel sin efecto en los resultados.
---

# Validar una estrategia

Adaptada de `backtesting-frameworks` (wshobson/agents, MIT; ver `ORIGEN.md`).

## Por qué así

El usuario no tiene experiencia en mercados y decidirá algún día si arriesga dinero real a
partir de estos resultados. Un backtest se puede «torturar» hasta que confiesa: con suficientes
intentos, alguno sale bien por azar. Por eso cada prueba se anuncia antes de correrla, se cuentan
todos los intentos (también los malos) y la diferencia contra SPY se da con su margen de error,
no como un número suelto.

## Reglas que ya cumple el proyecto (compruébalas, no las reinventes)

Están en el `AGENTS.md` del proyecto: solo simulación, sin mirar el futuro (decisión en `t`,
rendimiento en `t+1`), costos `config.COSTO_BPS` siempre, comparación con `config.BENCHMARK`,
validación walk-forward con purga y periodo de ajuste separado del de prueba
(`backtest.dividir_periodos`). Si un cambio rompe alguna, se para y se avisa al usuario.
`inversion/config.py` es política de riesgo: no se toca sin que él lo pida.

## Pasos

### 1. Anotar la prueba antes de correrla

Crea `experimentos/AAAA-MM-DD-<nombre>.md` en el proyecto con:

- **Hipótesis**, en una frase en español claro («añadir la volatilidad de 60 días mejora el
  Sharpe de prueba del modelo»).
- **Qué cambia** y qué queda fijo (tickers, fechas, costos, `fraccion_prueba`).
- **Criterio de éxito decidido ahora**, por ejemplo: «Sharpe de prueba mayor que el de SPY y el
  intervalo del 90 % de la diferencia no incluye el 0».
- **Número de intento**: cuántas variantes se han probado ya sobre este mismo periodo de prueba
  (mira los archivos anteriores de `experimentos/`).

No se cambia el criterio después de ver el resultado. Si hace falta otro criterio, es otro
experimento con su propio archivo.

### 2. Correr

Con datos reales (`datos.cargar_precios`), el mismo periodo de prueba de los experimentos
anteriores, salvo que el archivo diga lo contrario. Los ajustes de parámetros se hacen solo con
el periodo de ajuste; el de prueba se mira una vez por variante.

### 3. Medir la incertidumbre

Además de `resumen`, calcula sobre el periodo de prueba un intervalo de la diferencia de Sharpe
contra SPY con bootstrap por bloques (los días no son independientes):

```python
import numpy as np
import pandas as pd
from inversion import metricas

def intervalo_dif_sharpe(r_estr, r_bench, bloque=21, n=2000, semilla=0, nivel=0.90):
    r_estr, r_bench = r_estr.align(r_bench, join="inner")
    a, b = r_estr.to_numpy(), r_bench.to_numpy()
    rng, m = np.random.default_rng(semilla), len(a)
    difs = []
    for _ in range(n):
        inicios = rng.integers(0, m - bloque, size=m // bloque + 1)
        idx = np.concatenate([np.arange(i, i + bloque) for i in inicios])[:m]
        sa = metricas.sharpe(pd.Series(a[idx]))
        sb = metricas.sharpe(pd.Series(b[idx]))
        difs.append(sa - sb)
    q = (1 - nivel) / 2
    return float(np.quantile(difs, q)), float(np.quantile(difs, 1 - q))
```

Si el intervalo incluye el 0, la conclusión es «no se distingue de SPY», aunque el número salga
mejor. Si se vuelve una herramienta habitual, propón al usuario encargar a Codex una función en
`inversion/metricas.py` con su prueba, en lugar de copiar el fragmento.

### 4. Anotar el resultado

En el mismo archivo: tabla de ajuste y prueba (estrategia y SPY), el intervalo, la rotación anual,
si cumplió el criterio (sí/no, sin matices) y una frase de qué se aprendió. Los intentos fallidos
se quedan: son los que dan sentido al número de intento.

### 5. Contárselo al usuario

En español claro, sin jerga sin explicar: qué se probó, si superó el criterio, el margen de error
y cuántos intentos van. Avisa de sobreajuste si el Sharpe de prueba es menor que la mitad del de
ajuste, o si ya van muchos intentos sobre el mismo periodo (a partir de ~10, cualquier «éxito»
aislado es sospechoso). Nunca presentes un resultado como recomendación de invertir dinero real:
esa decisión es suya y llega solo tras los 3 meses de medición simulada.
