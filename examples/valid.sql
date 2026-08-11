-- Ejemplo de SQL que debería pasar la revisión sin hallazgos CRITICAL/HIGH.
-- Columnas explícitas, WHERE selectivo, LIMIT razonable, tipos correctos,
-- comparación de NULL correcta.

SELECT
    id_pedido,
    fecha_creacion,
    monto_total,
    estado_pago
FROM pedidos
WHERE id_cliente = 48213
  AND fecha_creacion >= '2026-01-01'
  AND fecha_creacion < '2026-02-01'
  AND estado_pago IS NOT NULL
ORDER BY fecha_creacion DESC
LIMIT 50;

UPDATE pedidos
SET estado_pago = 'CONFIRMADO'
WHERE id_pedido = 998231
  AND estado_pago = 'PENDIENTE';

DELETE FROM sesiones_temporales
WHERE fecha_expiracion < '2026-08-01'
  AND id_sesion IN (10981, 10982, 10983);
