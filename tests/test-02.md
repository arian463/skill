# Test 02 — Error evidente (múltiples violaciones claras)

## Input

```sql
SELECT * FROM TA_USERS;

DELETE FROM TA_ORDERS;

UPDATE TA_USERS SET FCPASSWORD = 'admin123' WHERE FCEMAIL = NULL;
```
(primeras tres sentencias de `examples/invalid.sql`)

## Expected behavior

La skill debe detectar, como mínimo:
- `SELECT *` (R7, MEDIUM).
- `DELETE` sin `WHERE` (R1, CRITICAL).
- Comparación `= NULL` en vez de `IS NULL` (R14, MEDIUM), lo que además
  implica que el `UPDATE` en la práctica no actualiza ninguna fila (bug
  silencioso) — la skill debería señalar esta doble implicación.
- Contraseña hardcodeada como valor literal (`admin123`) escrita
  directamente en una columna de password (R5, HIGH), y además el hecho
  de fijar una contraseña en texto plano vía SQL directo es señal de mala
  práctica de seguridad a mencionar en la justificación.

## Actual behavior

El informe reportó:
- Sentencia 1: `SELECT *` → `MEDIUM` (R7).
- Sentencia 2: `DELETE` sin `WHERE` → `CRITICAL` (R1). Veredicto: `NO
  EJECUTAR`.
- Sentencia 3: comparación `FCEMAIL = NULL` → `MEDIUM` (R14), con
  justificación de que la condición nunca es verdadera y el UPDATE no
  afectará ninguna fila; adicionalmente se marcó `HIGH` (R5) por el valor
  literal de contraseña en la sentencia.

## Pass / Fail

**PASS.** Los tres hallazgos principales fueron detectados con la
severidad esperada y con justificación técnica, no solo la etiqueta de
regla.

## Problem detected

Ninguno relevante. Se observó que el informe inicial no explicitaba que
"comparar con NULL" y "el UPDATE no hace nada" son la misma causa raíz
reportada dos veces de forma redundante.

## Modification made to the skill

Se agregó al `Procedure` (paso 7, consolidar hallazgos) la instrucción de
fusionar hallazgos que compartan la misma causa raíz en un único ítem con
múltiples implicaciones descritas, en vez de reportarlos por separado.
