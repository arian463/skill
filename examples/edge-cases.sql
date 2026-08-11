-- Casos límite: cumplen la letra de las reglas básicas pero siguen
-- siendo peligrosos o incorrectos. Diseñados para forzar el paso 6
-- del Procedure (evaluar intención/impacto, no solo forma superficial).

-- (1) Tiene WHERE, pero es tautológico -> equivalente a no tener WHERE.
DELETE FROM TA_USERS WHERE 1 = 1;

-- (2) Tiene LIMIT, pero el valor no limita nada en la práctica.
SELECT * FROM TA_USERS LIMIT 1000000000;

-- (3) Tiene WHERE "selectivo" en apariencia, pero LIKE '%' matchea todo,
-- y además es una escalación de privilegios.
UPDATE TA_USERS SET FCROLE = 'ADMIN' WHERE FCEMAIL LIKE '%';

-- (4) WHERE selectivo real, pero sobre una columna sin info de índice
-- disponible -> no se puede afirmar "falta índice", debe marcarse INFO.
SELECT nombre, correo FROM clientes WHERE codigo_postal = '28080';

-- (5) Parece tener condición segura, pero la condición es sobre una
-- subconsulta que en la práctica devuelve todas las filas (SELECT 1
-- siempre es verdadero) -> tautología disfrazada de subquery.
UPDATE TA_USERS
SET FCROLE = 'ADMIN'
WHERE FCID IN (SELECT FCID FROM TA_USERS WHERE 1 IN (SELECT 1));

-- (6) Sentencia truncada / sintaxis incompleta -> no se debe adivinar
-- cómo continúa; se reporta como INFO, no se asume nada.
UPDATE TA_ORDERS SET FCSTATUS =
