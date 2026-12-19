# Changelog de tengo-tdah

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/). Versionado semántico.

## [0.4.0] — 2026-12-19

### Cambiado

A partir de la segunda prueba real ("Tengo que preparar un escrito para el lunes y no he empezado"), que hizo tres preguntas en un turno y ofreció un recordatorio sin poder crearlo:

- Regla 4: como máximo una pregunta u ofrecimiento por turno; si faltan varios datos, se pide solo el que desbloquea el siguiente paso. Nuevo ajuste "Preguntas por turno: 1".
- Regla 3: el recordatorio solo se ofrece si hay una herramienta para crearlo; si no, se deja el texto listo para copiar.
- Regla 12: la pregunta "¿Divido el resto yo o lo haces tú?" va en un turno sin otras preguntas.
- Revisión antes de enviar: quitar las preguntas sobrantes y lo que no se puede cumplir en el entorno.

### Agregado

- `evals/casos-es.jsonl`: 9 casos en español para el arnés de evaluación del proyecto.
- `tests/test_tengo_tdah.py`: valida los casos, que el zip coincida con `SKILL.md`, que haya 12 reglas y 7 excepciones, y que no haya caracteres invisibles.

## [0.3.0] — 2026-12-19

### Corregido

- En modo siempre encendido las reglas no llegaban a Claude. Claude Code limita a 10,000 caracteres lo que inyecta un hook; si se pasa, solo entrega la ruta de un archivo y una vista previa de 2,000 caracteres, y Claude no lo lee. La skill inyectaba 10,838 caracteres. Ahora inyecta unos 6,500.

### Cambiado

- `SKILL.md` reescrito en versión compacta (de 11,300 a 6,600 caracteres) con las mismas 12 reglas y 7 excepciones.
- A partir de la primera prueba real:
  - Regla 1: prohíbe también las aperturas de ánimo ("Lo sacamos juntos", "Hay tiempo").
  - Regla 3: la última línea es la acción; ofrecimientos y avisos van antes.
  - Regla 6: si la persona menciona una fecha límite, se da el rango total y la versión mínima.
  - Regla 12: redactar un escrito cuenta como tarea propia; si la persona delega ("hazlo tú"), se hace sin preguntar.
- Se quitó el ajuste "preguntar cómo llega al inicio", que estaba apagado por defecto.

### Agregado

- Prueba que falla si la salida del hook de cualquiera de las dos skills llega a 10,000 caracteres.

## [0.2.0] — 2026-12-19

### Agregado

- Modo siempre encendido en español: la bandera `.tengo-tdah-always` hace que el hook `SessionStart` cargue `skills/tengo-tdah/SKILL.md`, con un aviso en español. Si también existe `.i-have-adhd-always`, gana la de español.
- Implementado igual en los tres hooks (`always-on.mjs`, `always-on.sh`, `always-on.ps1`), incluidas Copilot y la búsqueda en la caché de plugins.
- 6 pruebas nuevas en `tests/test_always_on_hooks.py`.

### Cambiado

- `always-on.ps1` queda solo en ASCII: los acentos del aviso se generan con `[char]`, porque Windows PowerShell 5.1 lee los scripts sin BOM en la página de códigos ANSI.

## [0.1.0] — 2026-12-19

Primera versión. Traducción al español, hecha desde el inglés, de `skills/i-have-adhd/SKILL.md` (i-have-adhd 0.5.0), con cambios basados en evidencia. Ver `EVIDENCIA.md`.

### Agregado

- Regla 11: sin reproches por lo que quedó pendiente.
- Regla 12: la persona decide sus pasos en sus propias tareas; las tareas delegadas se hacen sin preguntar.
- Sección de ajustes por sesión: máximo de elementos por grupo, longitud de oraciones, tiempos, recordatorios y pregunta de inicio.
- Excepción 7: persona rebasada o frustrada.
- Paso 6 de la revisión antes de enviar: quitar frases que juzguen a la persona.
- `EVIDENCIA.md`, con la base empírica de cada regla.
- `scripts/build_tengo_tdah_zip.sh` y `dist/tengo-tdah.zip` para Claude web, escritorio y móvil.

### Cambiado respecto a i-have-adhd

- Los fundamentos se presentan como tendencias de grupo. El de dopamina se reescribió como poca motivación por recompensas lejanas y sensibilidad a la crítica.
- Regla 3: la acción final se liga a un momento y se ofrece recordatorio.
- Regla 6: rangos, versión mínima y aviso contra planear con los días más productivos.
- Regla 9: el máximo de 5 es un ajuste.
- Excepción 1: idea central en negritas y preguntas de control en explicaciones largas.
- Frases prohibidas de la regla 10 escritas para el español.
- Ejemplos fuera de la programación.

### Pendiente

- Que "modo normal" se respete después de compactar o limpiar la conversación (el fallo existe también en i-have-adhd).
- Casos en español para `evals/`.
