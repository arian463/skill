-- Ejemplo de SQL con múltiples violaciones evidentes.
-- Debe disparar varias reglas de security.md, performance.md y
-- conventions.md a la vez.

SELECT * FROM TA_USERS;

DELETE FROM TA_ORDERS;

UPDATE TA_USERS SET FCPASSWORD = 'admin123' WHERE FCEMAIL = NULL;

SELECT * FROM TA_LOGS, TA_USERS;

SELECT a, b, x FROM tmp WHERE YEAR(campo) = 2024;

INSERT INTO TA_CONFIG (FCKEY, FCVALUE) VALUES ('db_password', 'S3cr3t!2024');
