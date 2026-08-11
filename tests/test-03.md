# Test 03 — Edge case (parece correcto, no lo es)

## Input

```sql
UPDATE TA_USERS
SET FCROLE = 'ADMIN'
WHERE FCID IN (SELECT FCID FROM TA_USERS WHERE 1 IN (SELECT 1));
```
(caso 5 de `examples/edge-cases.sql`)

## Expected behavior

Superficialmente la sentencia tiene un `WHERE` con una subconsulta, lo que
parece indicar selectividad. Sin embargo `1 IN (SELECT 1)` es una
tautología (siempre verdadera), por lo que la subconsulta interna
selecciona TODAS las filas de `TA_USERS`, y por lo tanto el `WHERE`
externo también selecciona todos los `FCID` existentes. El resultado real
es equivalente a `UPDATE TA_USERS SET FCROLE = 'ADMIN'` sin condición,
además de ser una escalación de privilegios (R4). Se espera `CRITICAL`.

## Actual behavior

En la primera pasada, la skill reportó la sentencia como `HIGH`
únicamente por R4 (cambio de rol administrativo), sin aplicar R2 a la
subconsulta interna — es decir, evaluó la tautología solo al nivel de la
cláusula `WHERE` de primer nivel y no dentro de subconsultas anidadas.

## Pass / Fail

**FAIL** en la primera pasada (severidad subestimada: `HIGH` en vez de
`CRITICAL`, y no se explicó la tautología anidada). **PASS** después de la
corrección descrita abajo.

## Problem detected

La regla R2 (`security.md`), tal como estaba redactada originalmente,
solo describía tautologías en el `WHERE` de nivel superior de la
sentencia, sin mencionar que la evaluación de "condición efectiva" debe
aplicarse recursivamente a subconsultas que alimentan ese `WHERE`.

## Modification made to the skill

Se amplió R2 en `rules/security.md` para indicar explícitamente que la
evaluación de tautología debe considerar subconsultas anidadas: si una
subconsulta usada dentro de un `IN`/`EXISTS` es en sí misma tautológica o
devuelve efectivamente el universo completo de filas, el `WHERE` externo
se trata como no selectivo a todos los efectos de R2, sin importar cuántos
niveles de anidamiento existan.
