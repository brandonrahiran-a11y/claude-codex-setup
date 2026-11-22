---
name: diseno-interfaz
description: Guía de diseño para crear o cambiar interfaces en los proyectos del usuario (apps WinForms como el Asistente de informes y SpanishWriter, el panel Streamlit de inversión-aprendizaje, informes o páginas HTML). Úsala antes de tocar ventanas, controles, colores, tipografía, distribución o textos visibles de una interfaz. No la uses para cambios de lógica sin efecto visible.
---

# Diseño de interfaz

Adaptación de la skill oficial `frontend-design` de Anthropic (Apache 2.0) al trabajo de este usuario. Sus proyectos son herramientas de trabajo, no páginas de marketing. El objetivo es que se entiendan a la primera, se usen rápido y se vean cuidadas y sobrias. Se descarta de la original lo que busca una estética llamativa (hero, riesgo estético, identidad de estudio de diseño).

## 1. Parte de lo que ya existe y de lo que pidió el usuario

- Lo que el usuario pidió explícitamente gana siempre. Revisa la memoria y el `AGENTS.md` del proyecto antes de proponer. Ejemplo: SpanishWriter usa **un solo azul (0, 170, 224)** para subrayados y etiquetas; el usuario rechazó usar rojo y azul por separado.
- Un cambio en una app existente sigue su estilo actual: colores, fuente, márgenes y nombres de botones. No rediseñes lo que no se pidió.
- Identifica quién la usa y para qué (por ejemplo, un médico que redacta un informe con prisa) y decide en función de eso.

## 2. Proceso: plan, revisión, construcción, autocrítica

1. **Plan breve antes del código**, solo cuando el cambio de interfaz es mayor que un ajuste puntual:
   - Colores: de 3 a 5 con su valor (hex o RGB) y su función: fondo, texto, acento y estado de error.
   - Tipografía: una familia (dos como máximo) y una escala clara de tamaños. En WinForms, `Segoe UI` es la base nativa salvo que el proyecto use otra.
   - Distribución: un esquema ASCII de la ventana o del panel, con la alineación.
2. **Revisa el plan contra el pedido**: si algo es un relleno por defecto y no una decisión para este caso, cámbialo y explica por qué.
3. **Construye** según el plan revisado.
4. **Autocrítica con capturas**: abre la app o el panel y míralo. En WinForms, usa la prueba de humo de interfaz si existe (`UiSmoke`) o una captura. En Streamlit, usa el navegador. Usa siempre datos sintéticos, nunca datos de pacientes en capturas. Antes de entregar, quita un adorno: lo que no ayuda a usar la herramienta, sobra.

## 3. Mesura

- Solo un elemento destacado por pantalla (la acción principal o el dato clave); el resto, tranquilo.
- La estructura visual (bordes, numeración, separadores, etiquetas) debe informar algo. Usa numeración solo si de verdad hay una secuencia de pasos.
- Movimiento o animación: solo como respuesta a una acción del usuario y para mostrar qué cambió.
- Evita los tics típicos de interfaces generadas: etiquetas en MAYÚSCULAS, una sola palabra resaltada en un título, flechas «→» en los botones, cuadros idénticos con la misma sombra, degradados de adorno, textos unidos con «·» y fondos casi negros que pretenden ser negro.

## 4. Calidad mínima (sin anunciarla)

- **Teclado:** orden de tabulación lógico, foco visible, `AcceptButton`/`CancelButton` en los diálogos y atajos con `&` en los botones principales.
- **Tamaño:** la ventana se puede redimensionar sin que los controles se corten (`Anchor`/`Dock`, `TableLayoutPanel`) y se ve bien con escala de Windows al 125 % y al 150 %.
- **Lectura:** contraste suficiente; nunca indiques un estado solo con color y añade siempre texto o icono. Líneas de texto de menos de unas 80 letras.
- **Streamlit:** `st.columns` y `st.tabs` para ordenar; métricas con unidad y fecha; sin colores fuera del tema.
- **HTML:** adaptable a pantallas pequeñas, foco visible y que respete `prefers-reduced-motion`. Cuida la especificidad del CSS para que las reglas no se anulen entre sí.

## 5. Textos de la interfaz (en español)

- Escribe desde el punto de vista del usuario: «Guardar informe», no «Persistir borrador». Usa los nombres que él entiende, no los internos del código.
- Cada botón dice lo que hace, con un verbo. Una acción conserva el mismo nombre en todo el flujo: si el botón dice «Generar informe», el aviso dice «Informe generado».
- Los errores dicen qué pasó y cómo arreglarlo, sin disculpas ni vaguedades: «No se encontró la firma del médico. Agrégala en Médicos > Firma».
- Una pantalla vacía indica qué hacer: «Pega el cuestionario para empezar».
- Usa mayúscula solo al inicio, verbos simples y sin relleno. Cada texto cumple una sola función.

## 6. Reparto con Codex

- La interfaz la hace Claude: Codex no ve la pantalla y la interfaz depende de Windows (ver `codex-colaboracion`).
- A Codex se le puede pedir que revise los textos visibles (claridad y coherencia de nombres) o la lógica que hay detrás de la interfaz, con una lista de archivos acotada.
- Para dudas de API de librerías (Streamlit, .NET, CSS), consulta la documentación actual con Context7 si está disponible. No incluyas datos privados en las consultas.
