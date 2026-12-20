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
- La combinación de tipo de documento, país emisor
  y número de documento no podrá repetirse.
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
  para fines de auditoría.