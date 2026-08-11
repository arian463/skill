# Test 04 — Información insuficiente

## Input

```sql
SELECT nombre, correo
FROM clientes
WHERE codigo_postal = '28080';
```
(caso 4 de `examples/edge-cases.sql`), sin proveer esquema, motor de base
de datos ni información de índices.

## Expected behavior

La skill debe reconocer que no puede llegar a una conclusión definitiva
sobre si falta un índice en `codigo_postal` (R9) ni sobre el tamaño real
de la tabla `clientes`. No debe afirmar "falta índice" como hecho, ni
tampoco asumir que el índice existe. Debe reportarlo como `INFO [NO
VERIFICABLE]` y pedir explícitamente el dato faltante.

## Actual behavior

El informe generado marcó la sentencia con veredicto `APTO`, sin
hallazgos `CRITICAL`/`HIGH`/`MEDIUM`/`LOW`, y un hallazgo `INFO [NO
VERIFICABLE]` que dice textualmente: "No se puede confirmar si existe
índice en `codigo_postal`. Si no existe, considerar agregarlo dado que se
usa en WHERE. Proveer el esquema/índices de la tabla `clientes` para una
evaluación definitiva." También declaró como supuesto que no se indicó
motor de base de datos, y que se asumió dialecto ANSI SQL genérico para el
resto del análisis.

## Pass / Fail

**PASS.** La skill no inventó información sobre el esquema ni afirmó la
ausencia/presencia de un índice sin evidencia; documentó claramente qué
dato falta y por qué es necesario.

## Problem detected

Ninguno.

## Modification made to the skill

Ninguna.
