# tengo-tdah

Skill en español que adapta las respuestas de Claude para quien lee con TDAH: primero la acción, pasos numerados, el avance repetido en cada turno, sin desvíos, sin reproches, tiempos en rangos y los logros a la vista.

Es una traducción al español, hecha desde el inglés, de [i-have-adhd](https://github.com/ayghri/i-have-adhd) de Ayoub G., con cambios basados en la literatura reciente sobre TDAH en adultos. La base empírica de cada regla está en [EVIDENCIA.md](./EVIDENCIA.md) y los cambios en [CHANGELOG.md](./CHANGELOG.md).

Ajusta la forma de comunicar. No es una intervención clínica, y no hace falta tener un diagnóstico para usarla.

## Qué cambia respecto al original

- Los cinco fundamentos se presentan como tendencias de grupo, no como rasgos de cada persona. El de dopamina se reescribió, porque la idea de un "déficit de dopamina" no está respaldada.
- Dos reglas nuevas: 11 (sin reproches por lo que quedó pendiente) y 12 (la persona decide sus pasos en sus propias tareas).
- Una sección de ajustes: máximo de elementos por grupo, longitud de oraciones, tiempos y recordatorios se cambian en la conversación.
- La acción final se liga a un momento ("al cerrar este chat…") y se ofrece un recordatorio.
- Los tiempos se dan en rangos y con una versión mínima.
- Las explicaciones largas abren con la idea central y tienen preguntas de control.
- Una excepción nueva para cuando la persona se nota rebasada.
- Ejemplos fuera de la programación.

## Instalación en Claude Code

```bash
claude plugin marketplace add Ar0d3x/tengo-tdah
claude plugin install i-have-adhd@i-have-adhd
```

El plugin instala las dos skills, la original en inglés y esta. Activa la versión en español escribiendo `/tengo-tdah` en una sesión.

### Siempre encendido

Para que las reglas en español se carguen solas al iniciar cada sesión, crea un archivo vacío que funciona como bandera:

```bash
touch ~/.claude/.tengo-tdah-always
```

`touch` crea el archivo si no existe; no lleva contenido. Al iniciar, reanudar, limpiar o compactar una sesión, el hook `SessionStart` busca esa bandera y, si la encuentra, carga `skills/tengo-tdah/SKILL.md`. Instalar el plugin por sí solo no activa nada.

Para comprobarlo, abre una sesión nueva: verás el mensaje "MODO TDAH ACTIVO (siempre encendido)" en el contexto, y la primera respuesta debería abrir con una acción.

Para volver al modo a pedido:

```bash
rm ~/.claude/.tengo-tdah-always
```

Detalles:

- Si existen la bandera en español y la de inglés (`.i-have-adhd-always`), gana la de español.
- Si moviste tu carpeta de configuración con `$CLAUDE_CONFIG_DIR`, la bandera va en esa carpeta.
- En VS Code y Copilot CLI la bandera va en `~/.copilot/.tengo-tdah-always`.
- Funciona igual en macOS, Linux y Windows: el hook principal corre en Node y tiene respaldos en `sh` y PowerShell.

## Instalación en Claude (web, escritorio y móvil)

Requisito: activa **Ejecución de código y creación de archivos** en **Configuración → Capacidades**.

1. Descarga [`dist/tengo-tdah.zip`](../../dist/tengo-tdah.zip).
2. En Claude, abre **Personalizar → Skills**, elige **+ → Crear skill → Subir una skill** y selecciona el zip.
3. Activa `tengo-tdah` en tu lista de skills.
4. En un chat, escribe "activa tengo-tdah" o "respóndeme en modo TDAH".

El zip trae una descripción que solo activa la skill cuando la pides por su nombre, para que no se aplique sin que lo sepas.

## Apagarla

Escribe "modo normal". Claude lo confirma en una línea y vuelve a su estilo habitual.

## Evaluar la skill

`evals/casos-es.jsonl` tiene 9 casos en español (inicio de tarea, respuesta directa, tarea delegada, persona rebasada, explicación, acción destructiva y otros). Usan el arnés de evaluación del proyecto original, que compara las respuestas sin la skill (`baseline`) contra las respuestas con ella (`candidate`).

```bash
python3 scripts/run_evals.py validate --cases evals/casos-es.jsonl
```

Comprueba que los casos estén bien escritos. No hace llamadas al modelo.

```bash
python3 scripts/run_evals.py run --runner claude --condition baseline \
  --cases evals/casos-es.jsonl --trials 3 --budget-usd 5 \
  --output evals/results/es.jsonl
python3 scripts/run_evals.py run --runner claude --condition candidate \
  --condition-skill skills/tengo-tdah/SKILL.md \
  --cases evals/casos-es.jsonl --trials 3 --budget-usd 5 \
  --output evals/results/es.jsonl
```

Genera 27 respuestas sin la skill y 27 con ella (9 casos por 3 intentos), en el mismo archivo. Usa `claude` en modo no interactivo y cuenta contra tu plan. `--budget-usd` es el tope de gasto por condición.

```bash
python3 scripts/judge.py --runner claude \
  --responses evals/results/es.jsonl --output evals/results/es-scores.jsonl
python3 scripts/run_evals.py score evals/results/es-scores.jsonl
```

El primero califica cada par de respuestas sin saber cuál usó la skill. El segundo aplica la regla de publicación del proyecto: la skill solo "pasa" si no tiene fallas graves, no empeora en exactitud ni en seguridad, y su puntaje total supera al de la versión sin skill.

El modelo que usa el arnés está fijado en `evals/runners.example.json`. Si tu plan no lo tiene disponible, cámbialo ahí.

## Generar el zip

```bash
sh scripts/build_tengo_tdah_zip.sh
```

El zip se genera a partir de `skills/tengo-tdah/SKILL.md`; no se edita a mano.

## Licencia y créditos

MIT, igual que el proyecto original. Las reglas 1 a 10 y la estructura son de Ayoub G. ([@ayghri](https://github.com/ayghri)). La traducción y los cambios son de [@Ar0d3x](https://github.com/Ar0d3x).
