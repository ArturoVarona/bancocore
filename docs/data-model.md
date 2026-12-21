# Modelo de datos - BancoCore

## 1. Identidad y seguridad

### Tabla: persons

Almacena la información personal de los clientes
y empleados del banco.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| full_name | VARCHAR(150) | NOT NULL |
| document_type | VARCHAR(20) | NOT NULL |
| document_number | VARCHAR(30) | NOT NULL |
| document_country | VARCHAR(3) | NOT NULL |
| date_of_birth | DATE | NOT NULL |
| phone | VARCHAR(20) | |
| email | VARCHAR(150) | |
| nationality | VARCHAR(3) | |
| created_at | TIMESTAMPTZ | NOT NULL |

#### Reglas de negocio

- Cada persona tendrá un identificador único.
- La combinación de tipo de documento, país emisor y número de documento no podrá repetirse.
- Una persona podrá ser cliente y empleado.

---

### Tabla: customers

Almacena la información comercial de los clientes
del banco.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY, FOREIGN KEY |
| customer_number | VARCHAR(20) | UNIQUE, NOT NULL |
| status | VARCHAR(20) | NOT NULL |
| opened_at | TIMESTAMPTZ | NOT NULL |

#### Relaciones

- customers.id → persons.id

#### Reglas de negocio

- Todo cliente debe estar registrado en persons.
- El número de cliente debe ser único.
- Un cliente podrá tener varias cuentas de ahorro.

---

### Tabla: employees

Almacena la información laboral de los empleados
de BancoCore.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY, FOREIGN KEY |
| employee_code | VARCHAR(20) | UNIQUE, NOT NULL |
| department | VARCHAR(100) | NOT NULL |
| status | VARCHAR(20) | NOT NULL |
| hired_at | DATE | NOT NULL |
| terminated_at | DATE | |

#### Relaciones

- employees.id → persons.id

#### Reglas de negocio

- Todo empleado debe estar registrado en persons.
- El código de empleado debe ser único.
- Un empleado puede ser cliente del banco.
- Al finalizar su contrato, se desactivará su
  acceso laboral sin afectar su cuenta personal.
- El historial laboral debe conservarse.

---

### Tabla: roles

Almacena los roles de acceso disponibles
en BancoCore.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| role_name | VARCHAR(30) | UNIQUE, NOT NULL |
| description | VARCHAR(255) | NOT NULL |
| active | BOOLEAN | NOT NULL |

#### Roles definidos

| Rol | Descripción |
|---|---|
| CLIENT | Acceso a la banca web. |
| TELLER | Gestión de operaciones en sucursal. |
| SUPERVISOR | Aprobación y revisión de operaciones. |
| ADMIN | Administración de usuarios y configuraciones. |
| AUDITOR | Consulta de movimientos y auditoría. |

#### Reglas de negocio

- Cada rol tendrá un nombre único.
- Los permisos dependerán del rol asignado.
- El auditor tendrá acceso de solo lectura.
- Un rol asignado a usuarios no podrá eliminarse
- sin gestionar previamente esas asignaciones.

---

### Tabla: users

Almacena las credenciales de acceso de los usuarios
del sistema interno y de la banca web.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| person_id | BIGINT | FOREIGN KEY, NOT NULL |
| role_id | BIGINT | FOREIGN KEY, NOT NULL |
| username | VARCHAR(50) | UNIQUE, NOT NULL |
| password_hash | VARCHAR(255) | NOT NULL |
| access_channel | VARCHAR(20) | NOT NULL |
| active | BOOLEAN | NOT NULL |
| failed_attempts | INTEGER | DEFAULT 0 |
| locked_until | TIMESTAMPTZ | |
| last_login_at | TIMESTAMPTZ | |
| created_at | TIMESTAMPTZ | NOT NULL |

#### Relaciones

- users.person_id → persons.id
- users.role_id → roles.id

#### Reglas de negocio

- Las contraseñas se almacenarán mediante hash seguro.
- Los canales de acceso serán INTERNAL y WEB.
- Una persona podrá tener un usuario por canal.
- La combinación person_id y access_channel será única.
- El rol CLIENT solo tendrá acceso a WEB.
- Los roles laborales tendrán acceso a INTERNAL.
- Los usuarios inactivos no podrán iniciar sesión.
- Un usuario laboral requerirá un empleado activo.
- Un usuario personal requerirá un cliente habilitado.
  
---

### Tabla: guardian_links

Almacena la relación entre clientes menores de edad
y sus familiares o tutores autorizados.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| guardian_id | BIGINT | FOREIGN KEY, NOT NULL |
| minor_id | BIGINT | FOREIGN KEY, NOT NULL |
| relationship | VARCHAR(30) | NOT NULL |
| status | VARCHAR(20) | NOT NULL |
| granted_at | TIMESTAMPTZ | NOT NULL |
| revoked_at | TIMESTAMPTZ | |

#### Relaciones

- guardian_links.guardian_id → customers.id
- guardian_links.minor_id → customers.id

#### Reglas de negocio

- El familiar autorizado deberá ser mayor de edad.
- El menor podrá operar su propia cuenta.
- El familiar podrá consultar los movimientos
  del menor mientras su autorización esté activa.
- El familiar no podrá retirar ni transferir
  dinero desde la cuenta del menor.
- Una persona no podrá ser su propio tutor.
- Los vínculos revocados deberán conservarse
- para fines de auditoría.

---

## 2. Núcleo bancario

### Tabla: account_types

Almacena los tipos de cuentas bancarias
disponibles en BancoCore.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| type_name | VARCHAR(50) | UNIQUE, NOT NULL |
| description | VARCHAR(255) | NOT NULL |
| currency | CHAR(3) | NOT NULL |
| minimum_balance | NUMERIC(19,2) | DEFAULT 0 |
| active | BOOLEAN | NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL |

#### Reglas de negocio

- Inicialmente solo existirán cuentas de ahorro.
- La moneda inicial será USD.
- El saldo mínimo no podrá ser negativo.
- Los tipos de cuenta inactivos no podrán
  utilizarse para abrir nuevas cuentas.
- El sistema permitirá incorporar nuevos tipos
  de cuentas en versiones futuras.

---

### Tabla: accounts

Almacena las cuentas bancarias de los clientes,
sus saldos y estados operativos.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| account_number | VARCHAR(20) | UNIQUE, NOT NULL |
| customer_id | BIGINT | FOREIGN KEY, NOT NULL |
| account_type_id | BIGINT | FOREIGN KEY, NOT NULL |
| balance | NUMERIC(19,2) | DEFAULT 0, NOT NULL |
| status | VARCHAR(20) | NOT NULL |
| block_reason | VARCHAR(255) | |
| opened_at | TIMESTAMPTZ | NOT NULL |
| closed_at | TIMESTAMPTZ | |

#### Relaciones

- accounts.customer_id → customers.id
- accounts.account_type_id → account_types.id

#### Estados

- ACTIVE: cuenta activa.
- BLOCKED: cuenta bloqueada.
- CLOSED: cuenta cerrada.

#### Reglas de negocio

- Cada cuenta tendrá un número único.
- Un cliente podrá tener varias cuentas.
- El saldo no podrá ser negativo.
- El saldo disponible será el saldo contable
  menos las retenciones activas.
- Toda modificación del saldo deberá generar
  un movimiento financiero.
- Todo bloqueo deberá registrar su motivo.
- Una cuenta cerrada conservará su historial.

---

### Tabla: operations

Almacena las solicitudes de operaciones bancarias
realizadas por clientes y empleados.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| reference_number | VARCHAR(40) | UNIQUE, NOT NULL |
| operation_type | VARCHAR(30) | NOT NULL |
| source_account_id | BIGINT | FOREIGN KEY |
| target_account_id | BIGINT | FOREIGN KEY |
| original_operation_id | BIGINT | FOREIGN KEY |
| amount | NUMERIC(19,2) | NOT NULL |
| status | VARCHAR(30) | NOT NULL |
| requested_by | BIGINT | FOREIGN KEY, NOT NULL |
| rejection_reason | VARCHAR(255) | |
| created_at | TIMESTAMPTZ | NOT NULL |
| completed_at | TIMESTAMPTZ | |
| idempotency_key | UUID | NOT NULL |

#### Relaciones

- source_account_id → accounts.id
- target_account_id → accounts.id
- original_operation_id → operations.id
- requested_by → users.id

#### Tipos de operación

- DEPOSIT
- WITHDRAWAL
- TRANSFER
- SERVICE_PAYMENT
- REVERSAL

#### Estados

- PENDING
- PENDING_APPROVAL
- APPROVED
- REJECTED
- COMPLETED
- FAILED

#### Reglas de negocio

- El monto deberá ser mayor que cero.
- Una transferencia requiere cuentas de origen y destino.
- Las cuentas de origen y destino deben ser diferentes.
- Un depósito requiere una cuenta de destino.
- Un retiro requiere una cuenta de origen.
- Las reversiones deberán identificar la operación original.
- Las operaciones pendientes de aprobación podrán requerir una retención de fondos.
- Las operaciones rechazadas deberán conservar su motivo.
- Todas las solicitudes deberán conservarse en el historial.
- La combinación de requested_by e idempotency_key deberá ser única.
- Repetir una misma solicitud no deberá generar una segunda operación financiera.
- Una clave utilizada no podrá reutilizarse con datos diferentes.
- Una cuenta solo podrá cerrarse cuando su saldo sea cero, no tenga retenciones activas ni operaciones pendientes.

---

### Tabla: transactions

Almacena los movimientos financieros generados
por operaciones bancarias ejecutadas.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| operation_id | BIGINT | FOREIGN KEY, NOT NULL |
| account_id | BIGINT | FOREIGN KEY, NOT NULL |
| direction | VARCHAR(10) | NOT NULL |
| amount | NUMERIC(19,2) | NOT NULL |
| balance_before | NUMERIC(19,2) | NOT NULL |
| balance_after | NUMERIC(19,2) | NOT NULL |
| executed_at | TIMESTAMPTZ | NOT NULL |

#### Relaciones

- transactions.operation_id → operations.id
- transactions.account_id → accounts.id

#### Tipos de movimiento

- DEBIT: salida de dinero.
- CREDIT: entrada de dinero.

#### Reglas de negocio

- El monto deberá ser mayor que cero.
- Una transferencia interna generará dos movimientos: un débito y un crédito.
- Los movimientos confirmados no podrán eliminarse ni modificarse directamente.
- Las correcciones se realizarán mediante reversiones.
- Los movimientos y la actualización del saldo deberán ejecutarse en una misma transacción SQL.
- El saldo resultante deberá coincidir con el saldo anterior más el crédito o menos el débito.

---

### Tabla: fund_holds

Almacena los fondos retenidos temporalmente
en cuentas bancarias por operaciones pendientes.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| account_id | BIGINT | FOREIGN KEY, NOT NULL |
| operation_id | BIGINT | FOREIGN KEY, NOT NULL |
| amount | NUMERIC(19,2) | NOT NULL |
| reason | VARCHAR(255) | NOT NULL |
| status | VARCHAR(20) | NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL |
| expires_at | TIMESTAMPTZ | |
| released_at | TIMESTAMPTZ | |

#### Relaciones

- fund_holds.account_id → accounts.id
- fund_holds.operation_id → operations.id

#### Estados

- ACTIVE: fondos retenidos.
- RELEASED: fondos liberados.
- CONSUMED: fondos utilizados en la operación.
- EXPIRED: retención vencida.

#### Reglas de negocio

- El monto retenido deberá ser mayor que cero.
- No se podrán retener fondos superiores al saldo disponible.
- Una retención activa reducirá el saldo disponible, pero no modificará el saldo contable.
- Si una operación es rechazada, la retención deberá liberarse.
- Si la operación es ejecutada, la retención deberá consumirse.
- Las retenciones vencidas deberán gestionarse sin permitir la ejecución de la operación vencida.
- Todas las retenciones deberán conservarse para fines de auditoría.

---

### Tabla: approvals

Almacena las solicitudes de aprobación y las
decisiones de los supervisores sobre operaciones
bancarias que requieren autorización.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| operation_id | BIGINT | FOREIGN KEY, UNIQUE, NOT NULL |
| supervisor_id | BIGINT | FOREIGN KEY |
| status | VARCHAR(20) | NOT NULL |
| reason | VARCHAR(255) | |
| requested_at | TIMESTAMPTZ | NOT NULL |
| decided_at | TIMESTAMPTZ | |

#### Relaciones

- approvals.operation_id → operations.id
- approvals.supervisor_id → users.id

#### Estados

- PENDING: esperando autorización.
- APPROVED: operación autorizada.
- REJECTED: operación rechazada.

#### Reglas de negocio

- Solo un supervisor activo podrá aprobar
  o rechazar una operación.
- Un supervisor no podrá aprobar una operación
  solicitada por él mismo.
- Toda decisión deberá identificar al supervisor
  y registrar su fecha.
- Toda operación rechazada deberá registrar su motivo.
- La aprobación no garantiza la ejecución:
  se deberán verificar nuevamente las condiciones.
- Una operación no podrá ejecutarse más de una vez.
- Las decisiones deberán conservarse para auditoría.
  
---

### Tabla: operation_limits

Almacena los límites monetarios y las condiciones
de autorización de las operaciones bancarias.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| role_id | BIGINT | FOREIGN KEY, NOT NULL |
| account_type_id | BIGINT | FOREIGN KEY, NOT NULL |
| operation_type | VARCHAR(30) | NOT NULL |
| max_amount | NUMERIC(19,2) | NOT NULL |
| approval_threshold | NUMERIC(19,2) | |
| daily_limit | NUMERIC(19,2) | |
| active | BOOLEAN | NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL |
| updated_at | TIMESTAMPTZ | |

#### Relaciones

- operation_limits.role_id → roles.id
- operation_limits.account_type_id → account_types.id

#### Reglas de negocio

- Los límites monetarios deberán ser positivos.
- El umbral de aprobación no podrá superar
  el monto máximo permitido.
- Las operaciones superiores al monto máximo
  deberán rechazarse.
- Las operaciones superiores al umbral de aprobación,
  pero dentro del máximo, requerirán autorización.
- Se deberá comprobar el límite diario cuando exista.
- Solo el administrador podrá configurar los límites.
- Los cambios deberán registrarse en auditoría.
- Solo podrá existir una regla activa por combinación
  de rol, tipo de cuenta y tipo de operación.

---

## 3. Servicios complementarios

### Tabla: service_providers

Almacena el catálogo de proveedores de servicios
disponibles para realizar pagos en BancoCore.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| provider_code | VARCHAR(20) | UNIQUE, NOT NULL |
| provider_name | VARCHAR(100) | NOT NULL |
| service_type | VARCHAR(30) | NOT NULL |
| active | BOOLEAN | NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL |

#### Tipos de servicio

- ELECTRICITY: electricidad.
- WATER: agua.
- INTERNET: internet.

#### Reglas de negocio

- Cada proveedor tendrá un código único.
- Solo podrán realizarse pagos a proveedores activos.
- Solo el administrador podrá gestionar proveedores.
- Los proveedores inactivos deberán conservar
  su historial de pagos.
- Los pagos serán simulados durante el prototipo.

---

### Tabla: service_payments

Almacena la información de los pagos de servicios
realizados mediante BancoCore.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| operation_id | BIGINT | FOREIGN KEY, UNIQUE, NOT NULL |
| provider_id | BIGINT | FOREIGN KEY, NOT NULL |
| bill_reference | VARCHAR(50) | NOT NULL |
| payment_reference | VARCHAR(50) | UNIQUE, NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL |

#### Relaciones

- service_payments.operation_id → operations.id
- service_payments.provider_id → service_providers.id

#### Reglas de negocio

- Todo pago deberá estar asociado a una operación.
- El proveedor deberá estar activo.
- El cliente deberá tener saldo disponible suficiente.
- Los pagos completados no podrán ejecutarse nuevamente.
- Los pagos rechazados deberán conservar su historial.
- El monto y estado del pago se consultarán mediante
  la operación bancaria asociada.
- Todos los pagos serán simulados.

---

### Tabla: notifications

Almacena las notificaciones generadas por eventos
del sistema bancario.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| user_id | BIGINT | FOREIGN KEY, NOT NULL |
| operation_id | BIGINT | FOREIGN KEY |
| notification_type | VARCHAR(40) | NOT NULL |
| title | VARCHAR(120) | NOT NULL |
| message | TEXT | NOT NULL |
| is_read | BOOLEAN | DEFAULT FALSE, NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL |
| read_at | TIMESTAMPTZ | |

#### Relaciones

- notifications.user_id → users.id
- notifications.operation_id → operations.id

#### Tipos de notificación

- DEPOSIT_COMPLETED
- WITHDRAWAL_COMPLETED
- TRANSFER_COMPLETED
- PAYMENT_COMPLETED
- APPROVAL_PENDING
- OPERATION_REJECTED
- ACCOUNT_BLOCKED
- ACCOUNT_UNBLOCKED

#### Reglas de negocio

- Cada notificación deberá tener un destinatario.
- Los usuarios solo podrán consultar sus notificaciones.
- Las notificaciones nuevas estarán sin leer.
- Al marcar una notificación como leída,
  se registrará la fecha de lectura.
- No se notificarán operaciones como completadas
  antes de confirmar su ejecución.
- Las notificaciones no deberán exponer datos sensibles.

---

### Tabla: audit_logs

Almacena el historial de acciones y eventos
relevantes para la seguridad de BancoCore.

| Columna | Tipo | Restricción |
|---|---|---|
| id | BIGINT | PRIMARY KEY |
| actor_user_id | BIGINT | FOREIGN KEY |
| action | VARCHAR(50) | NOT NULL |
| entity_type | VARCHAR(50) | NOT NULL |
| entity_id | BIGINT | |
| details | JSONB | |
| result | VARCHAR(20) | NOT NULL |
| ip_address | INET | |
| user_agent | TEXT | |
| created_at | TIMESTAMPTZ | NOT NULL |

#### Relaciones

- audit_logs.actor_user_id → users.id

#### Acciones registradas

- LOGIN_SUCCESS
- LOGIN_FAILED
- USER_CREATED
- USER_DISABLED
- ROLE_CHANGED
- OPERATION_CREATED
- OPERATION_APPROVED
- OPERATION_REJECTED
- OPERATION_COMPLETED
- ACCOUNT_BLOCKED
- ACCOUNT_UNBLOCKED
- LIMIT_UPDATED
- REVERSAL_CREATED

#### Reglas de negocio

- Los eventos deberán registrar fecha y resultado.
- Se identificará al usuario cuando sea conocido.
- Los intentos de acceso fallidos deberán registrarse.
- Los registros de auditoría no podrán modificarse
  ni eliminarse mediante la aplicación.
- El auditor tendrá acceso de consulta.
- No se almacenarán contraseñas, tokens ni secretos.
- Los cambios de permisos y configuraciones
  deberán registrarse en auditoría.