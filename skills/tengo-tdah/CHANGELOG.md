# Changelog de tengo-tdah

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/). Versionado semántico.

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

- Modo "siempre encendido" en español.
- Que "modo normal" se respete después de compactar o limpiar la conversación (el fallo existe también en i-have-adhd).
- Casos en español para `evals/`.
