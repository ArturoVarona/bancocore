
# Reglas de negocio - BancoCore

## 1. Identidad y seguridad

- RN-001: Cada persona tendrá una identidad única.
- RN-002: Una persona podrá ser cliente y empleado.
- RN-003: Las credenciales laborales y personales deberán ser independientes.
- RN-004: El sistema interno tendrá acceso restringido.
- RN-005: La finalización de un contrato laboral no afectará las cuentas personales del empleado.

## 2. Cuentas bancarias

- RN-006: Cada cuenta tendrá un número único.
- RN-007: Un cliente podrá tener varias cuentas.
- RN-008: Ninguna cuenta tendrá saldo negativo.
- RN-009: Todo bloqueo deberá registrar su motivo.
- RN-010: Una cuenta solo podrá cerrarse cuando no tenga saldo, retenciones ni operaciones pendientes.

## 3. Operaciones financieras

- RN-011: Toda operación tendrá un importe positivo.
- RN-012: El cajero podrá registrar depósitos de hasta 10,000 USD por operación.
- RN-013: Las transferencias internas deberán generar un débito y un crédito.
- RN-014: Las operaciones financieras serán atómicas.
- RN-015: Se rechazará toda operación que requiera fondos superiores al saldo disponible.
- RN-016: Cada solicitud deberá ejecutarse una sola vez.
- RN-017: El saldo contable deberá coincidir con los movimientos financieros registrados.

## 4. Supervisión

- RN-018: Las operaciones que superen el umbral establecido requerirán aprobación.
- RN-019: Los fondos comprometidos quedarán retenidos.
- RN-020: Una operación rechazada liberará los fondos retenidos.
- RN-021: Un supervisor no podrá aprobar sus propias solicitudes.
- RN-022: Las reversiones requerirán autorización.
- RN-023: Los movimientos confirmados no podrán eliminarse ni modificarse directamente.

## 5. Clientes menores de edad

- RN-024: Los menores tendrán un familiar autorizado.
- RN-025: El menor podrá operar su propia cuenta.
- RN-026: El familiar autorizado podrá consultar los movimientos del menor.
- RN-027: El familiar no podrá retirar ni transferir dinero desde la cuenta del menor.
- RN-028: Al alcanzar la mayoría de edad, finalizará el acceso por supervisión familiar.

## 6. Auditoría y notificaciones

- RN-029: Las acciones relevantes serán auditadas.
- RN-030: El auditor tendrá acceso de solo lectura.
- RN-031: Las operaciones rechazadas conservarán su motivo.
- RN-032: Los registros de auditoría se conservarán.
- RN-033: Las notificaciones de operaciones exitosas se generarán después de confirmar su ejecución.

## 7. Decisiones pendientes

- Límites de retiros.
- Límites de transferencias.
- Límites diarios por tipo de operación.
- Umbrales de aprobación del supervisor.
- Cantidad de movimientos recientes visibles al cliente.
- Tiempo máximo de retención de fondos.
- Procedimiento de reversión sin fondos suficientes.
- Verificación del vínculo familiar.
- Definición de los permisos de cuentas bloqueadas.
