# Origen

Adaptada de `find-skills`, de Vercel Labs.

- Fuente: https://github.com/vercel-labs/skills/tree/main/skills/find-skills
- Licencia: MIT
- Leída el 22/11/2026; el repositorio se actualizó por última vez el 17/11/2026.

## Qué se conserva

- Buscar con `npx skills find` y en https://skills.sh/.
- Valorar la calidad por la procedencia, las estrellas y las instalaciones.
- Enseñar las candidatas con lo que hacen y de dónde vienen.

## Qué cambia

- Está en español.
- El objetivo es inspirarse para crear o mejorar skills propias, no instalar skills genéricas.
- Lee el `SKILL.md` y los scripts de cada candidata antes de recomendarla, buscando órdenes
  peligrosas.
- No instala nunca sin el sí del usuario y nunca usa `-y`; el original instalaba con `-g -y`.
- Lo que crea va al repositorio `claude-codex-setup`, con su propio `ORIGEN.md`.
- Las decisiones se plantean como decisión técnica del usuario.
- No se usa `npx skills update`: las skills propias se actualizan con `git pull`.
