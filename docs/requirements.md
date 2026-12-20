
# Documento de requisitos - BancoCore

## 1. Información del proyecto

- Nombre: BancoCore
- Desarrollador: Arturo Varona
- Versión: 0.1.0
- Duración del prototipo: 4 meses
- Tipo: Simulador bancario educativo

## 2. Objetivo general

Desarrollar un sistema bancario que permita administrar
clientes, cuentas de ahorro y operaciones financieras,
aplicando principios de seguridad, integridad de datos,
control de acceso y auditoría.

## 3. Alcance

El sistema estará dividido en dos plataformas:

### 3.1 Sistema interno

- Administración de clientes y empleados.
- Apertura de cuentas de ahorro.
- Depósitos y retiros.
- Supervisión de operaciones bancarias.
- Gestión de usuarios y permisos.
- Bloqueo y desbloqueo de cuentas.
- Auditoría de operaciones.

### 3.2 Banca web

- Inicio de sesión de clientes.
- Consulta de cuentas y saldos.
- Consulta de movimientos recientes.
- Transferencias internas.
- Retiros simulados.
- Pagos de servicios.
- Notificaciones.
- Consulta autorizada de cuentas de menores.

## 4. Roles del sistema

| Rol | Responsabilidad |
|---|---|
| CLIENT | Gestionar sus propias cuentas. |
| TELLER | Atender clientes y registrar operaciones. |
| SUPERVISOR | Aprobar, rechazar y supervisar operaciones. |
| ADMIN | Administrar usuarios, roles y configuraciones. |
| AUDITOR | Consultar movimientos y registros de auditoría. |

## 5. Requisitos funcionales

| Código | Requisito | Prioridad |
|---|---|---|
| RF-001 | Registrar personas. | Alta |
| RF-002 | Registrar clientes. | Alta |
| RF-003 | Registrar empleados. | Alta |
| RF-004 | Autenticar usuarios. | Alta |
| RF-005 | Gestionar roles y permisos. | Alta |
| RF-006 | Abrir cuentas de ahorro. | Alta |
| RF-007 | Consultar saldos. | Alta |
| RF-008 | Realizar depósitos. | Alta |
| RF-009 | Realizar retiros. | Alta |
| RF-010 | Realizar transferencias internas. | Alta |
| RF-011 | Consultar historial de movimientos. | Alta |
| RF-012 | Aprobar y rechazar operaciones. | Alta |
| RF-013 | Retener y liberar fondos. | Alta |
| RF-014 | Gestionar límites de operaciones. | Alta |
| RF-015 | Bloquear y desbloquear cuentas. | Alta |
| RF-016 | Realizar reversiones autorizadas. | Alta |
| RF-017 | Vincular menores con familiares autorizados. | Media |
| RF-018 | Pagar servicios de electricidad, agua e internet. | Media |
| RF-019 | Generar notificaciones. | Media |
| RF-020 | Registrar eventos de auditoría. | Alta |
| RF-021 | Cerrar cuentas bancarias. | Media |
| RF-022 | Desactivar accesos laborales. | Alta |

## 6. Requisitos no funcionales

| Código | Requisito |
|---|---|
| RNF-001 | El backend será desarrollado en Java. |
| RNF-002 | La base de datos será PostgreSQL. |
| RNF-003 | Maven gestionará las dependencias. |
| RNF-004 | Las contraseñas utilizarán hash seguro. |
| RNF-005 | Las credenciales no se almacenarán en el repositorio. |
| RNF-006 | Las operaciones financieras utilizarán transacciones ACID. |
| RNF-007 | Se deberá controlar la concurrencia. |
| RNF-008 | Se utilizará BigDecimal para importes monetarios en Java. |
| RNF-009 | Se utilizará Git y GitHub para el control de versiones. |
| RNF-010 | Se realizarán pruebas automatizadas con JUnit. |
| RNF-011 | El backend aplicará los permisos de cada rol. |
| RNF-012 | Las operaciones financieras confirmadas serán trazables. |
| RNF-013 | El acceso laboral estará separado de la banca web. |
| RNF-014 | No se permitirán operaciones duplicadas por reintentos. |

## 7. Restricciones del prototipo

- No se procesará dinero real.
- Se utilizarán datos personales ficticios.
- Inicialmente solo existirán cuentas de ahorro en USD.
- No existirán transferencias hacia otros bancos.
- Los pagos de servicios serán simulados.
- No se implementarán préstamos ni tarjetas de crédito.
- El cliente consultará movimientos recientes.
- El personal interno autorizado podrá consultar el historial completo.
- El límite máximo de depósito por cajero será de 10,000 USD.
- Los demás límites y umbrales estarán pendientes de validación.

## 8. Plan de entregas

| Mes | Entrega |
|---|---|
| 1 | Requisitos, modelo de datos y configuración del proyecto. |
| 2 | Núcleo bancario y operaciones financieras. |
| 3 | Sistema interno, banca web e integración de servicios. |
| 4 | Seguridad, pruebas, documentación y presentación del prototipo. |

## 9. Documentación relacionada

- data-model.md: modelo de datos.
- business-rules.md: reglas de negocio.
