<p align="center">
  <img src="./logo.png" alt="tengo-tdah" width="140" />
</p>
<p align="center">
  <strong align="center">Respuestas pensadas para leer con TDAH. No hace falta tener diagnóstico.</strong>
</p>
<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Ar0d3x/tengo-tdah?style=flat" alt="Licencia"></a>
</p>

# tengo-tdah

Una skill para Claude que cambia la forma de sus respuestas: primero la acción, pasos numerados, sin rodeos, sin reproches y sin "¡Espero haberte ayudado!".

Es una versión en español de [i-have-adhd](https://github.com/ayghri/i-have-adhd), de Ayoub G., traducida directamente del inglés y ajustada con la literatura reciente sobre TDAH en adultos. Lo que respalda cada regla está en [EVIDENCIA.md](./skills/tengo-tdah/EVIDENCIA.md).

Ajusta la forma de comunicar. No es una intervención clínica.

## Qué cambia

<table>
<tr>
<td width="50%">

### Antes

> ¡Qué buena pregunta! Entregar un informe con poco tiempo puede ser estresante, pero con organización se logra. Primero conviene entender bien qué te piden, después hacer un esquema, investigar las fuentes, redactar un borrador, revisarlo y darle formato. También podrías aprovechar para ordenar tus notas de otros proyectos. Recuerda que lo importante es empezar. ¡Mucho éxito! Si necesitas algo más, aquí estoy.

</td>
<td width="50%">

### Después

> Abre el correo con las instrucciones del informe y copia aquí lo que te piden.
>
> 1. Pega las instrucciones (2 minutos)
> 2. Te armo un esquema de 4 secciones
> 3. Escribes solo la sección 1
>
> Versión mínima para el viernes: 2 a 3 horas en total.
>
> Siguiente: pega las instrucciones.

</td>
</tr>
</table>

## Las 12 reglas

El texto completo está en [SKILL.md](./skills/tengo-tdah/SKILL.md), con 7 excepciones y una revisión antes de enviar.

1. Abre con la acción.
2. Numera el trabajo de varios pasos.
3. Termina con una sola acción concreta, ligada a un momento.
4. Evita los desvíos.
5. Repite en qué punto van.
6. Tiempos en rangos, con una versión mínima.
7. Deja a la vista lo que ya funciona.
8. Los errores, en tono neutro.
9. Limita lo que se ve a la vez (5 elementos al inicio).
10. Sin introducciones, sin resúmenes, sin despedidas.
11. Sin reproches por lo que quedó pendiente.
12. Deja que la persona decida sus pasos en sus propias tareas.

Las reglas 1 a 10 vienen del proyecto original. La 11, la 12, los ajustes y la excepción para cuando la persona se nota rebasada son de este fork.

## Instalación

### En Claude (web, escritorio y móvil)

Requisito: activa **Ejecución de código y creación de archivos** en **Configuración → Capacidades**.

1. Descarga [`dist/tengo-tdah.zip`](./dist/tengo-tdah.zip).
2. Abre **Personalizar → Skills → + → Crear skill → Subir una skill** y elige el zip.
3. Activa `tengo-tdah` en tu lista de skills.
4. En un chat, escribe "activa tengo-tdah".

### En Claude Code

```bash
claude plugin marketplace add Ar0d3x/tengo-tdah
claude plugin install i-have-adhd@i-have-adhd
```

El primer comando registra este repositorio como fuente de plugins. El segundo instala el plugin, que trae las dos skills: la original en inglés y `tengo-tdah`. Después escribe `/tengo-tdah` en una sesión.

Si ya tenías instalado el proyecto original, quítalo antes, porque los dos usan el mismo nombre:

```bash
claude plugin uninstall i-have-adhd
claude plugin marketplace remove i-have-adhd
```

### Siempre encendido

Para que las reglas se carguen solas en cada sesión de Claude Code, crea un archivo vacío como bandera:

```bash
touch ~/.claude/.tengo-tdah-always
```

Al iniciar, reanudar, limpiar o compactar una sesión, el hook busca esa bandera y carga las reglas en español. Al abrir una sesión nueva verás "MODO TDAH ACTIVO (siempre encendido)".

Para volver a activarla solo cuando la pidas:

```bash
rm ~/.claude/.tengo-tdah-always
```

Los detalles (Copilot, `$CLAUDE_CONFIG_DIR`, Windows) están en el [README de la skill](./skills/tengo-tdah/README.md#siempre-encendido).

## Ajústala a ti

Puedes cambiar los valores en cualquier momento de la conversación:

- "solo 3 puntos por lista"
- "sin tiempos"
- "oraciones más cortas"
- "no me ofrezcas recordatorios"

Para apagarla, escribe "modo normal".

## Proyecto original

Este repositorio es un fork de [ayghri/i-have-adhd](https://github.com/ayghri/i-have-adhd). Ahí está [su README en inglés](https://github.com/ayghri/i-have-adhd#readme), sus [traducciones](./.github/readme/) y la [guía de instalación](INSTALL.md) para otros asistentes (Codex, Cursor, Gemini, Copilot y más). Todo eso sigue igual en este fork.

## Créditos

- Reglas 1 a 10 y estructura: Ayoub G. ([@ayghri](https://github.com/ayghri)), basadas de forma libre en *The Adult ADHD Tool Kit* de J. Russell Ramsay y Anthony L. Rostain.
- Traducción, reglas nuevas y revisión de evidencia: [@Ar0d3x](https://github.com/Ar0d3x).

## Contribuir

Las mejoras son bienvenidas. Antes de abrir un pull request, lee [CONTRIBUTING.md](CONTRIBUTING.md) (en inglés), que pide declarar la autoría y la verificación.

## Licencia

[MIT](LICENSE).
