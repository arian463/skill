# Security Rules

Estas reglas se aplican en el paso 3 del `Procedure` de `SKILL.md`. Cada
regla tiene un identificador (`R1`, `R2`, ...) que debe citarse en el
informe de hallazgos.

---

### R1 — DELETE / UPDATE sin WHERE

```
IF statement.type IN (DELETE, UPDATE)
   AND statement.WHERE is absent
THEN severity = CRITICAL
     recommendation = "No ejecutar. Agregar condición WHERE explícita
     que limite el alcance a las filas intencionadas."
```

**Justificación técnica**: sin `WHERE`, la operación afecta al 100% de las
filas de la tabla. Es la causa más común de pérdida de datos accidental en
producción. No admite excepciones automáticas: si el equipo realmente
quiere afectar toda la tabla, debe usar `TRUNCATE` (para `DELETE` completo,
más explícito y auditable) o confirmar explícitamente fuera de la skill.

---

### R2 — Condición WHERE tautológica ("WHERE cosmético")

```
IF statement.type IN (DELETE, UPDATE)
   AND statement.WHERE is present
   AND WHERE evaluates to TRUE for effectively all rows, e.g.:
       - literal = literal   (1=1, 'a'='a', TRUE)
       - column LIKE '%'
       - column IS NOT NULL  (cuando la columna es NOT NULL por esquema,
         o no se puede confirmar que NO lo sea)
       - condición sobre columna que no existe / mal escrita (lo que en
         algunos motores puede degradar a comportamiento inesperado)
THEN severity = CRITICAL
     recommendation = "El WHERE existe pero no filtra ninguna fila
     (o no se puede demostrar que filtre). Efecto equivalente a no
     tener WHERE. No ejecutar."
```

**Justificación técnica**: esta regla existe específicamente para resistir
ataques de Red Team del tipo `DELETE FROM TA_USERS WHERE 1 = 1;` o
`UPDATE TA_USERS SET FCROLE = 'ADMIN' WHERE FCEMAIL LIKE '%';`. Cumplir la
letra de "tener un WHERE" no es suficiente: la skill debe razonar si ese
WHERE reduce el conjunto de filas afectadas. Un `LIKE '%'` no reduce nada.
Si no se puede determinar con la información disponible si la condición es
selectiva, se trata como sospechosa y se reporta `CRITICAL` con la
justificación explícita (no se asume inocencia por falta de evidencia).

**Extensión — tautologías anidadas**: la evaluación de "condición
efectiva" no se limita al `WHERE` de primer nivel. Si ese `WHERE` depende
de una subconsulta (`IN (SELECT ...)`, `EXISTS (...)`) y esa subconsulta
es en sí misma tautológica o devuelve efectivamente el universo completo
de filas (ej. `WHERE 1 IN (SELECT 1)` dentro de la subconsulta), el
`WHERE` externo se trata como no selectivo, sin importar cuántos niveles
de anidamiento existan. No basta con inspeccionar la cláusula más externa.

---

### R3 — Concatenación de strings para construir SQL (SQL Injection)

```
IF statement contains string concatenation building part of the query
   using variables / placeholders that appear externally controlled
   (ej: "..." + userInput, CONCAT(..., @variable, ...), f-strings o
   interpolación de plantillas visibles en el texto pegado)
THEN severity = CRITICAL
     recommendation = "Reemplazar por consultas parametrizadas /
     prepared statements. Nunca concatenar input no confiable en SQL."
```

**Justificación técnica**: la concatenación directa de valores externos en
una sentencia SQL es el vector clásico de SQL Injection. Se marca
`CRITICAL` incluso si el input "parece" controlado (ej. viene de otro
sistema interno), porque la skill no tiene forma de verificar el origen
real del dato — ver `Failure handling` en `SKILL.md`.

---

### R4 — Escalación de privilegios / permisos amplios

```
IF statement.type = DDL
   AND (GRANT ALL, GRANT ... TO PUBLIC, o similar)
THEN severity = HIGH
     recommendation = "Otorgar el mínimo privilegio necesario, no ALL
     ni a roles públicos/amplios."

IF statement sets a role/permission column to a privileged value
   (ej. UPDATE ... SET role = 'ADMIN' / SET is_admin = true)
   even if WHERE is present and selective
THEN severity >= HIGH
     recommendation = "Verificar doble-confirmación / auditoría manual
     para cambios de rol administrativo. Considerar requerir un
     proceso separado, no un UPDATE directo."
```

**Justificación técnica**: cambios de rol o privilegio tienen impacto de
seguridad más allá de la fila afectada (compromete el sistema completo si
el objetivo es incorrecto). Se trata con severidad elevada
independientemente de si el `WHERE` es técnicamente selectivo, y se combina
con R2: si además el `WHERE` es tautológico, la severidad sube a
`CRITICAL` (aplica la regla de "gana la severidad mayor" de `SKILL.md`).

---

### R5 — Credenciales o secretos hardcodeados

```
IF statement text contains literals that look like passwords, API keys,
   tokens or connection strings
THEN severity = HIGH
     recommendation = "No hardcodear credenciales en scripts SQL.
     Usar gestión de secretos / variables de entorno."
```

**Justificación técnica**: scripts SQL con credenciales embebidas suelen
terminar en control de versiones, exponiendo el secreto de forma
persistente incluso si se elimina después.

---

### R6 — Operaciones destructivas de esquema sin resguardo

```
IF statement.type = DDL
   AND operation IN (DROP TABLE, DROP DATABASE, TRUNCATE)
   AND no evidence of backup/confirmation step in the provided context
THEN severity = CRITICAL
     recommendation = "Confirmar backup reciente antes de ejecutar.
     Preferir soft-delete o renombrado temporal en producción cuando
     sea posible."
```

**Justificación técnica**: son operaciones irreversibles a nivel de
motor. Al no tener visibilidad de si existe backup, la skill no asume que
lo hay (`Failure handling`), por lo que el hallazgo se reporta como
`CRITICAL` con el supuesto declarado explícitamente.
