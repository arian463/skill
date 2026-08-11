# Performance Rules

---

### R7 — SELECT *

```
IF statement.type = SELECT
   AND columns = "*"
THEN severity = MEDIUM
     recommendation = "Listar explícitamente las columnas necesarias.
     Reduce I/O, evita romper contratos de API ante cambios de esquema,
     y permite que el motor use índices cubrientes (covering index)."

     EXCEPTION: severity = LOW si la tabla referenciada es evidentemente
     pequeña por convención de nombre o contexto (ej. tablas de catálogo/
     lookup declaradas como tales por el usuario). Si no hay evidencia de
     esto, no se aplica la excepción (no se asume, ver Failure handling).
```

---

### R8 — Ausencia de LIMIT real en consultas potencialmente masivas

```
IF statement.type = SELECT
   AND no LIMIT/TOP/FETCH clause is present
   AND query has no WHERE, or WHERE is non-selective / tautological (R2)
THEN severity = MEDIUM
     recommendation = "Agregar LIMIT/paginación. Un SELECT sin límite
     sobre una tabla no acotada puede saturar memoria de la aplicación
     y la red."

IF a LIMIT clause is present
   BUT the value is unreasonably large relative to any realistic page
   size (heurística: > 100,000, o un valor que el propio texto sugiere
   como "sin límite real", ej. 1000000000)
THEN severity = MEDIUM
     recommendation = "El LIMIT declarado es cosmético: en la práctica
     no acota el resultado. Definir un tamaño de página realista."
```

**Justificación técnica**: igual que con `WHERE` (R2), la sola presencia
de la palabra clave `LIMIT` no es suficiente — un `LIMIT 1000000000` no
protege nada. Esta regla existe específicamente para resistir el caso de
Red Team `SELECT * FROM TA_USERS LIMIT 1000000000;`. Nótese que esta
sentencia dispara **dos** reglas: R7 (`SELECT *`) y R8 (LIMIT cosmético).

---

### R9 — Posible índice faltante

```
IF statement.type IN (SELECT, UPDATE, DELETE)
   AND statement filters or joins on a column
   AND no information about existing indexes was provided
THEN severity = INFO  [NO VERIFICABLE]
     recommendation = "No se puede confirmar si existe índice en
     <columna>. Si no existe, considerar agregarlo dado que se usa en
     WHERE/JOIN. Proveer el esquema/índices para una evaluación
     definitiva."

IF index information WAS provided AND the filtered/joined column
   confirmedly lacks an index AND the table is confirmedly large
THEN severity = MEDIUM
     recommendation = "Agregar índice en <columna>."
```

**Justificación técnica**: esta es la aplicación directa de la política de
"no inventar contexto". Sin esquema, la skill nunca debe afirmar
"falta un índice" como hecho — solo puede señalarlo como posibilidad no
verificable.

---

### R10 — Funciones sobre columnas indexadas en WHERE (no-sargable)

```
IF statement.WHERE applies a function to a column
   (ej: WHERE YEAR(fecha) = 2024, WHERE UPPER(email) = '...')
THEN severity = MEDIUM
     recommendation = "Evitar envolver la columna en una función dentro
     del WHERE; suele impedir el uso de índices. Reescribir como rango
     (ej: fecha >= '2024-01-01' AND fecha < '2025-01-01') o usar índice
     funcional si el motor lo soporta."
```

---

### R11 — JOIN sin condición (producto cartesiano)

```
IF statement contains JOIN (implícito por coma o explícito)
   AND no matching ON/USING condition is present for that join
THEN severity = HIGH
     recommendation = "Agregar condición de join explícita. Un join sin
     condición genera producto cartesiano: crecimiento cuadrático (o
     peor) de filas resultantes."
```

---

### R12 — ORDER BY / GROUP BY sobre resultados masivos sin acotar

```
IF statement.type = SELECT
   AND contains ORDER BY or GROUP BY
   AND R8 (ausencia de LIMIT real) also applies
THEN severity = MEDIUM (se combina con R8, no se duplica el hallazgo,
     se menciona como agravante en la justificación de R8)
     recommendation = "Ordenar/agrupar sin acotar el conjunto de datos
     incrementa significativamente el costo cuando la tabla crece. Acotar
     primero el conjunto con WHERE/LIMIT selectivo."
```
