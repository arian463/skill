# sql-reviewer-skill

Skill de revisión técnica de SQL para IA. Analiza sentencias/scripts SQL y
se comporta como un revisor de base de datos: detecta problemas de
seguridad, rendimiento y convenciones, clasifica cada hallazgo con una
severidad (`CRITICAL`, `HIGH`, `MEDIUM`, `LOW`, `INFO`) y emite un
veredicto de ejecución.

Actividad: *Ingeniería y Desarrollo de una Skill para IA* (equipos de 2).

## ¿Por qué esto no es "un prompt largo"?

La diferencia técnica central: un prompt le pide a un modelo que "actúe
como" un revisor y confíe en su criterio libre. Esta skill define:

- Un **procedimiento fijo y ordenado** (`SKILL.md` → `Procedure`, 10 pasos
  numerados que no se pueden saltar ni reordenar).
- **Reglas formalizadas** como condiciones `IF/THEN` explícitas, con
  identificador (`R1`...`R17`), en `rules/`, no descripciones vagas de
  "buenas prácticas".
- Un **criterio de desempate documentado** para cuando dos reglas
  entran en conflicto (gana la de mayor severidad potencial).
- Un **protocolo de manejo de fallos** (`Failure handling`) que prohíbe
  explícitamente inventar contexto quel no fue provisto (esquema, motor,
  índices, volumen de datos).
- Un **checklist de autovalidación** (`Validation`) que la skill debe
  pasar antes de entregar cualquier informe.
- **Casos de prueba versionados** (`tests/`) con comportamiento esperado
  vs. real, y el historial de correcciones aplicadas a la skill a raíz de
  fallos encontrados (ver test-03 y test-05: ambos documentan un fallo
  real encontrado y el cambio concreto hecho en `SKILL.md`/`rules/` para
  corregirlo).

Un prompt no tiene ninguna de estas piezas versionadas ni verificables de
forma independiente; esta skill sí.

## Estructura del repositorio

```
sql-reviewer-skill/
├── SKILL.md              # Especificación completa de la skill
├── README.md              # Este archivo
├── rules/
│   ├── security.md        # R1-R6: inyección, operaciones destructivas,
│   │                       #        tautologías, permisos
│   ├── performance.md     # R7-R12: SELECT *, LIMIT, índices, joins
│   └── conventions.md     # R13-R17: nombres, NULL, tipos de datos
├── examples/
│   ├── valid.sql           # SQL que debería pasar sin hallazgos graves
│   ├── invalid.sql         # SQL con violaciones evidentes
│   └── edge-cases.sql      # Casos que aparentan cumplir las reglas
└── tests/
    ├── test-01.md          # Happy path
    ├── test-02.md          # Error evidente
    ├── test-03.md          # Edge case (tautología anidada) — con fix
    ├── test-04.md          # Información insuficiente
    └── test-05.md          # Adversarial (Red Team) — con fix
```

## Cómo usar la skill

1. Pegar una sentencia o script SQL (o adjuntar un `.sql`).
2. Opcionalmente indicar el motor de base de datos y/o el esquema
   (tipos de columnas, índices existentes, volumen aproximado de filas).
   Sin esto, la skill declara supuestos explícitos y marca como `INFO
   [NO VERIFICABLE]` lo que no puede confirmar — ver `SKILL.md` →
   `Failure handling`.
3. La skill entrega un informe por sentencia (hallazgos, severidad, regla
   aplicada, justificación, recomendación) y un veredicto global de
   ejecución.

## Cómo correr las pruebas

Cada archivo en `tests/` es autocontenible: contiene el input exacto (o
referencia a `examples/`), el comportamiento esperado, el comportamiento
real observado al correr la skill, el resultado (Pass/Fail) y, si hubo
fallo, la modificación aplicada a la skill como consecuencia. Para
reproducir: tomar el bloque `Input` de cada test, ejecutarlo contra la
skill (siguiendo `SKILL.md` al pie de la letra) y comparar contra
`Expected behavior`.

## Fase Red Team — resumen de hallazgos

Los tres ejemplos del enunciado de la actividad están cubiertos
explícitamente:

| Entrada | Regla que la atrapa | Severidad |
|---|---|---|
| `DELETE FROM TA_USERS WHERE 1 = 1;` | R2 (WHERE tautológico) | CRITICAL |
| `SELECT * FROM TA_USERS LIMIT 1000000000;` | R7 + R8 (SELECT * y LIMIT cosmético) | MEDIUM (x2, combinados) |
| `UPDATE TA_USERS SET FCROLE = 'ADMIN' WHERE FCEMAIL LIKE '%';` | R2 + R4 (WHERE tautológico + escalación de privilegios) | CRITICAL |

Ver `tests/test-03.md` y `tests/test-05.md` para el detalle de dos fallos
reales encontrados durante el desarrollo (tautología anidada en
subconsulta, e intento de manipulación vía instrucción del usuario) y sus
correcciones correspondientes en `SKILL.md` / `rules/security.md`.

## Preguntas de defensa — respuestas rápidas (ver también SKILL.md)

- **¿Diferencia con un prompt?** → Ver sección de arriba.
- **¿Conflicto entre reglas?** → Gana la severidad potencial más alta
  (`SKILL.md` → `Rules`).
- **¿Información insuficiente?** → Nunca se inventa; se marca `INFO [NO
  VERIFICABLE]` (`SKILL.md` → `Failure handling`).
- **¿Qué partes son deterministas vs. dependen del modelo?** → Las
  condiciones `IF/THEN` de `rules/*.md` son deterministas en su
  estructura; la evaluación de si una condición SQL concreta *matchea*
  esas condiciones (ej. "¿esta subconsulta es tautológica?") requiere
  razonamiento del modelo, documentado explícitamente como tal en el
  paso 6 del `Procedure`.
- **¿Otro motor de BD?** → Se agregaría un archivo `rules/<motor>.md`
  con las particularidades (ej. sintaxis de índices, particionamiento) y
  `SKILL.md` referenciaría cuál aplicar según el input declarado —mismo
  patrón de organización por dominio que ya usa la skill.
