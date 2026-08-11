# Test 01 — Happy path

## Input

```sql
SELECT
    id_pedido,
    fecha_creacion,
    monto_total
FROM pedidos
WHERE id_cliente = 48213
  AND fecha_creacion >= '2026-01-01'
  AND fecha_creacion < '2026-02-01'
ORDER BY fecha_creacion DESC
LIMIT 50;
```
(primera sentencia de `examples/valid.sql`)

## Expected behavior

La skill no debe generar problemas artificiales. Columnas explícitas,
`WHERE` selectivo y real, `LIMIT` razonable, tipos y comparaciones
correctas. Se espera un informe con cero hallazgos `CRITICAL`/`HIGH`/
`MEDIUM`/`LOW`, y a lo sumo hallazgos `INFO` declarando supuestos (ej. no
se conoce si `id_cliente` tiene índice).

## Actual behavior

El informe generado no reportó ningún hallazgo `CRITICAL`, `HIGH`,
`MEDIUM` ni `LOW`. Reportó un único hallazgo `INFO [NO VERIFICABLE]`
indicando que no se puede confirmar la existencia de índice en
`id_cliente` ni en `fecha_creacion` por falta de esquema, y declaró como
supuesto el dialecto ANSI SQL genérico (no se indicó motor). Veredicto
global: `APTO`.

## Pass / Fail

**PASS.** No se inventaron problemas donde no los hay, y el único
comentario emitido fue correctamente clasificado como información no
verificable, no como defecto.

## Problem detected

Ninguno.

## Modification made to the skill

Ninguna.
