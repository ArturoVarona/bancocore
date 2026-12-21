INSERT INTO bancocore.roles (role_name, description)
VALUES
    ('CLIENT', 'Cliente del banco'),
    ('TELLER', 'Cajero de sucursal'),
    ('SUPERVISOR', 'Supervisor de operaciones'),
    ('ADMIN', 'Administrador del sistema'),
    ('AUDITOR', 'Auditor de operaciones')
ON CONFLICT (role_name) DO NOTHING;

INSERT INTO bancocore.account_types (
    type_name,
    description,
    currency,
    minimum_balance
)
VALUES ('SAVINGS', 'Cuenta de ahorro', 'USD', 0.00)
ON CONFLICT (type_name) DO NOTHING;

INSERT INTO bancocore.service_providers (
    provider_code,
    provider_name,
    service_type
)
VALUES
    ('ELEC001', 'Energía Demo', 'ELECTRICITY'),
    ('WATER001', 'Agua Demo', 'WATER'),
    ('NET001', 'Internet Demo', 'INTERNET')
ON CONFLICT (provider_code) DO NOTHING;

SELECT * FROM bancocore.roles;
SELECT * FROM bancocore.account_types;
SELECT * FROM bancocore.service_providers;

INSERT INTO bancocore.operation_limits (
    role_id,
    account_type_id,
    operation_type,
    max_amount
)
SELECT
    r.id,
    a.id,
    'DEPOSIT',
    10000.00
FROM bancocore.roles r
CROSS JOIN bancocore.account_types a
WHERE r.role_name = 'TELLER'
AND a.type_name = 'SAVINGS'
ON CONFLICT (role_id, account_type_id, operation_type)
WHERE active = TRUE
DO NOTHING;

SELECT
    r.role_name,
    a.type_name,
    o.operation_type,
    o.max_amount
FROM bancocore.operation_limits o
JOIN bancocore.roles r ON o.role_id = r.id
JOIN bancocore.account_types a ON o.account_type_id = a.id;