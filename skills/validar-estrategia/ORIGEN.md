# Origen

Inspirada en `backtesting-frameworks`, de wshobson/agents.

- Fuente: https://github.com/wshobson/agents/tree/main/plugins/quantitative-trading/skills/backtesting-frameworks
- Licencia: MIT
- Leída el 22/11/2026 (42.800 estrellas, 18.100 instalaciones). Solo se leyó; no se instaló.

## Qué se conserva

- La lista de sesgos: mirar el futuro, sobreajuste, selección y costos.
- Probar fuera de muestra y con walk-forward.
- La idea de anotar la prueba antes de correrla («pre-registro»).
- Medir la incertidumbre con remuestreo (allí, Monte Carlo).

## Qué cambia

- Está en español y es específica del proyecto inversion-aprendizaje: usa sus funciones
  (`simular`, `dividir_periodos`, `metricas`) y remite a su `AGENTS.md` en vez de repetirlo.
- El pre-registro es concreto: un archivo por experimento en `experimentos/`, con criterio de
  éxito fijo y número de intento.
- La incertidumbre es un intervalo de la diferencia de Sharpe contra SPY con bootstrap por
  bloques.
- Se quita lo que no aplica a ETF amplios: empresas desaparecidas (supervivencia), capacidad e
  impacto de mercado.
- Añade sus reglas: solo simulación, `config.py` no se toca sin él y ningún resultado se presenta
  como recomendación de dinero real.
