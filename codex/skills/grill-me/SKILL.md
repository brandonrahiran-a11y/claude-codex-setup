---
name: grill-me
description: Aclara decisiones importantes y prepara un encargo verificable antes de implementar una tarea ambigua con Codex o Claude Code. Úsala cuando el usuario pida definir alcance, reducir ambigüedades o "grill me"; no para cambios pequeños ya especificados ni para una revisión de código solicitada directamente.
---

# Grill Me

Convierte una petición ambigua en decisiones claras y un encargo breve que Codex o Claude Code puedan ejecutar. Mantén el ritmo de trabajo: resuelve por tu cuenta los hechos que puedas comprobar y las elecciones rutinarias.

1. Lee el pedido y el contexto relevante del proyecto. Distingue hechos verificados, decisiones ya tomadas y supuestos pendientes. No copies datos personales o médicos al resumen.
2. Pregunta solo por decisiones cuya respuesta cambie de forma material el comportamiento, el alcance, los datos, la seguridad o los criterios de aceptación. Agrupa las preguntas independientes en una sola ronda breve; para cada una, da una recomendación y su consecuencia principal. No repitas preguntas ya respondidas.
3. Si la respuesta no está disponible y el trabajo puede avanzar con un supuesto reversible, decláralo y continúa. Si la decisión es difícil de revertir o afecta datos o permisos, detén solo la parte dependiente. En una invocación no interactiva mediante `codex exec`, devuelve las preguntas y recomendaciones al agente coordinador sin esperar una respuesta en esa ejecución.
4. Cuando las decisiones necesarias estén resueltas, entrega un encargo compacto con: objetivo, alcance y archivos permitidos si los hay, decisiones, criterios de aceptación (incluidos casos negativos relevantes), comprobaciones y supuestos aún abiertos. Señala qué necesita Claude Code para continuar. No pidas una confirmación final redundante.

Esta skill prepara el trabajo. Implementa únicamente si el usuario también pidió implementar; respeta los límites de archivos y permisos del encargo y las instrucciones `AGENTS.md` aplicables. No crees documentos de planificación salvo que el usuario los solicite.
