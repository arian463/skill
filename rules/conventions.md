# Conventions & Data Quality Rules

---

### R13 — Nombres poco descriptivos

```
IF an identifier (columna, alias, tabla) matches a low-information
   pattern: longitud <= 2 caracteres sin contexto (a, b, x1), nombres
   genéricos (col1, campo, data, temp, tmp, valor), o abreviaturas no
   estándar sin diccionario de datos disponible
THEN severity = LOW
     recommendation = "Renombrar con un nombre descriptivo del dominio
     (ej. 'x' -> 'fecha_registro')."
```

---

### R14 — Mal uso de NULL

```
IF statement.WHERE compares a column to NULL using = or <>
   (ej: WHERE columna = NULL, WHERE columna <> NULL)
THEN severity = MEDIUM
     recommendation = "Usar IS NULL / IS NOT NULL. La comparación con =
     NULL nunca es TRUE en SQL estándar (evalúa a UNKNOWN), por lo que
     la condición devuelve cero filas de forma silenciosa — un bug
     difícil de detectar."

IF a column that models an optional/absent value uses a sentinel
   (ej: -1, '', 'N/A') instead of NULL, and this is evident from the
   statement (ej. INSERT explícito de estos valores en columnas que por
   nombre sugieren opcionalidad)
THEN severity = LOW
     recommendation = "Preferir NULL para representar ausencia de valor
     en vez de sentinelas, salvo que exista una razón de negocio
     documentada para lo contrario."
```

---

### R15 — Tipos de datos inadecuados

```
IF a column is declared/used with a type that evidently mismatches its
   apparent purpose:
     - fechas almacenadas como VARCHAR/TEXT/STRING
     - valores monetarios como FLOAT/DOUBLE (riesgo de error de
       redondeo; debería ser DECIMAL/NUMERIC)
     - flags booleanos como VARCHAR ('S'/'N', 'true'/'false' en texto)
       en vez de BOOLEAN/BIT
     - IDs numéricos declarados como texto sin razón aparente
THEN severity = MEDIUM
     recommendation = "Usar el tipo de dato semánticamente correcto:
     DATE/DATETIME para fechas, DECIMAL/NUMERIC para dinero, BOOLEAN
     para flags."
```

**Justificación técnica**: `FLOAT`/`DOUBLE` para dinero es un error
recurrente y grave porque introduce errores de redondeo acumulativos en
aritmética financiera — se marca `MEDIUM` y no `LOW` porque el costo de
corregirlo después de tener datos en producción es alto (migración con
riesgo de pérdida de precisión).

---

### R16 — Convención de nomenclatura inconsistente

```
IF the same script mixes naming conventions
   (ej: snake_case y camelCase en columnas del mismo script, o
   prefijos inconsistentes como FC/TA en unas tablas y ninguno en otras)
THEN severity = LOW
     recommendation = "Unificar la convención de nombres dentro del
     mismo script/módulo."
```

---

### R17 — Falta de alias claros en joins múltiples

```
IF statement contains 2+ JOINs
   AND tables are not aliased, or aliases are non-descriptive (a, b, c)
THEN severity = LOW
     recommendation = "Usar alias descriptivos (ej. 'u' para users
     está bien si es evidente por contexto, pero evitar alias
     ambiguos en joins de 3+ tablas)."
```
