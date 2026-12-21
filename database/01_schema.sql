CREATE SCHEMA IF NOT EXISTS bancocore;

CREATE TABLE bancocore.persons (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name VARCHAR(150) NOT NULL,
  document_type VARCHAR(20) NOT NULL,
  document_number VARCHAR(30) NOT NULL,
  document_country VARCHAR(3) NOT NULL,
  date_of_birth DATE NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(150),
  nationality VARCHAR(3),
   created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_person_document
        UNIQUE (
          document_type, 
          document_country, 
          document_number
        )
);

SELECT * FROM bancocore.persons;

CREATE TABLE bancocore.customers (
    id BIGINT PRIMARY KEY,
    customer_number VARCHAR(20) UNIQUE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    opened_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_customer_person
        FOREIGN KEY (id)
        REFERENCES bancocore.persons(id),

    CONSTRAINT chk_customer_status
        CHECK (status IN ('ACTIVE', 'SUSPENDED', 'CLOSED'))
);

SELECT * FROM bancocore.customers;

CREATE TABLE bancocore.employees (
    id BIGINT PRIMARY KEY,
    employee_code VARCHAR(20) UNIQUE NOT NULL,
    department VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    hired_at DATE NOT NULL,
    terminated_at DATE,

    CONSTRAINT fk_employee_person
        FOREIGN KEY (id)
        REFERENCES bancocore.persons(id),

    CONSTRAINT chk_employee_status
        CHECK (status IN ('ACTIVE', 'INACTIVE', 'TERMINATED')),

    CONSTRAINT chk_employee_dates
        CHECK (terminated_at IS NULL OR terminated_at >= hired_at),

    CONSTRAINT chk_employee_termination
        CHECK (status <> 'TERMINATED' OR terminated_at IS NOT NULL)
);

CREATE TABLE bancocore.roles (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_name VARCHAR(30) UNIQUE NOT NULL,
    description VARCHAR(255) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT chk_role_name
        CHECK (role_name IN (
            'CLIENT',
            'TELLER',
            'SUPERVISOR',
            'ADMIN',
            'AUDITOR'
        ))
);

CREATE TABLE bancocore.users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    person_id BIGINT NOT NULL,
    role_id BIGINT NOT NULL,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    access_channel VARCHAR(20) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    failed_attempts INTEGER NOT NULL DEFAULT 0,
    locked_until TIMESTAMPTZ,
    last_login_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_user_person
        FOREIGN KEY (person_id)
        REFERENCES bancocore.persons(id),

    CONSTRAINT fk_user_role
        FOREIGN KEY (role_id)
        REFERENCES bancocore.roles(id),

    CONSTRAINT uq_user_channel
        UNIQUE (person_id, access_channel),

    CONSTRAINT chk_access_channel
        CHECK (access_channel IN ('INTERNAL', 'WEB')),

    CONSTRAINT chk_failed_attempts
        CHECK (failed_attempts >= 0)
);

CREATE TABLE bancocore.guardian_links (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    guardian_id BIGINT NOT NULL,
    minor_id BIGINT NOT NULL,
    relationship VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    revoked_at TIMESTAMPTZ,

    CONSTRAINT fk_guardian
        FOREIGN KEY (guardian_id)
        REFERENCES bancocore.customers(id),

    CONSTRAINT fk_minor
        FOREIGN KEY (minor_id)
        REFERENCES bancocore.customers(id),

    CONSTRAINT chk_guardian_person
        CHECK (guardian_id <> minor_id),

    CONSTRAINT chk_guardian_status
        CHECK (status IN ('ACTIVE', 'REVOKED', 'EXPIRED')),

    CONSTRAINT chk_guardian_revocation
        CHECK (status <> 'REVOKED' OR revoked_at IS NOT NULL)
);

CREATE UNIQUE INDEX uq_active_guardian_link
ON bancocore.guardian_links (guardian_id, minor_id)
WHERE status = 'ACTIVE';


CREATE TABLE bancocore.account_types (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_name VARCHAR(50) UNIQUE NOT NULL,
    description VARCHAR(255) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    minimum_balance NUMERIC(19,2) NOT NULL DEFAULT 0,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_minimum_balance
        CHECK (
            minimum_balance >= 0
            AND minimum_balance <> 'NaN'::NUMERIC
        )
);

CREATE TABLE bancocore.accounts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    customer_id BIGINT NOT NULL,
    account_type_id BIGINT NOT NULL,
    balance NUMERIC(19,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    block_reason VARCHAR(255),
    opened_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_at TIMESTAMPTZ,

    CONSTRAINT fk_account_customer
        FOREIGN KEY (customer_id)
        REFERENCES bancocore.customers(id),

    CONSTRAINT fk_account_type
        FOREIGN KEY (account_type_id)
        REFERENCES bancocore.account_types(id),

    CONSTRAINT chk_account_balance
        CHECK (balance >= 0 AND balance <> 'NaN'::NUMERIC),

    CONSTRAINT chk_account_status
        CHECK (status IN ('ACTIVE', 'BLOCKED', 'CLOSED')),

    CONSTRAINT chk_account_block
        CHECK (
            status <> 'BLOCKED'
            OR (block_reason IS NOT NULL AND TRIM(block_reason) <> '')
        ),

    CONSTRAINT chk_account_closed
        CHECK (
            status <> 'CLOSED'
            OR (balance = 0 AND closed_at IS NOT NULL)
        )
);

CREATE TABLE bancocore.operations (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reference_number VARCHAR(40) UNIQUE NOT NULL,
    idempotency_key UUID NOT NULL,
    operation_type VARCHAR(30) NOT NULL,
    source_account_id BIGINT,
    target_account_id BIGINT,
    original_operation_id BIGINT,
    amount NUMERIC(19,2) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    requested_by BIGINT NOT NULL,
    rejection_reason VARCHAR(255),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ,

    CONSTRAINT fk_operation_source
        FOREIGN KEY (source_account_id)
        REFERENCES bancocore.accounts(id),

    CONSTRAINT fk_operation_target
        FOREIGN KEY (target_account_id)
        REFERENCES bancocore.accounts(id),

    CONSTRAINT fk_original_operation
        FOREIGN KEY (original_operation_id)
        REFERENCES bancocore.operations(id),

    CONSTRAINT fk_operation_user
        FOREIGN KEY (requested_by)
        REFERENCES bancocore.users(id),

    CONSTRAINT uq_operation_request
        UNIQUE (requested_by, idempotency_key),

    CONSTRAINT chk_operation_amount
        CHECK (amount > 0 AND amount <> 'NaN'::NUMERIC),

    CONSTRAINT chk_operation_type
        CHECK (operation_type IN (
            'DEPOSIT',
            'WITHDRAWAL',
            'TRANSFER',
            'SERVICE_PAYMENT',
            'REVERSAL'
        )),

    CONSTRAINT chk_operation_status
        CHECK (status IN (
            'PENDING',
            'PENDING_APPROVAL',
            'APPROVED',
            'REJECTED',
            'COMPLETED',
            'FAILED'
        )),

    CONSTRAINT chk_operation_accounts
        CHECK (
            (
                operation_type = 'DEPOSIT'
                AND source_account_id IS NULL
                AND target_account_id IS NOT NULL
            )
            OR
            (
                operation_type IN ('WITHDRAWAL', 'SERVICE_PAYMENT')
                AND source_account_id IS NOT NULL
                AND target_account_id IS NULL
            )
            OR
            (
                operation_type = 'TRANSFER'
                AND source_account_id IS NOT NULL
                AND target_account_id IS NOT NULL
                AND source_account_id <> target_account_id
            )
            OR
            (
                operation_type = 'REVERSAL'
                AND original_operation_id IS NOT NULL
                AND (
                    source_account_id IS NOT NULL
                    OR target_account_id IS NOT NULL
                )
            )
        ),

    CONSTRAINT chk_original_operation
        CHECK (
            (operation_type = 'REVERSAL')
            = (original_operation_id IS NOT NULL)
        ),

    CONSTRAINT chk_operation_completion
        CHECK (
            (status = 'COMPLETED')
            = (completed_at IS NOT NULL)
        ),

    CONSTRAINT chk_rejection_reason
        CHECK (
            status <> 'REJECTED'
            OR (rejection_reason IS NOT NULL AND TRIM(rejection_reason) <> '')
        )
);

CREATE UNIQUE INDEX uq_active_or_completed_reversal
ON bancocore.operations (original_operation_id)
WHERE operation_type = 'REVERSAL'
AND status IN (
    'PENDING',
    'PENDING_APPROVAL',
    'APPROVED',
    'COMPLETED'
);


CREATE TABLE bancocore.transactions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    operation_id BIGINT NOT NULL,
    account_id BIGINT NOT NULL,
    direction VARCHAR(10) NOT NULL,
    amount NUMERIC(19,2) NOT NULL,
    balance_before NUMERIC(19,2) NOT NULL,
    balance_after NUMERIC(19,2) NOT NULL,
    executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_transaction_operation
        FOREIGN KEY (operation_id)
        REFERENCES bancocore.operations(id),

    CONSTRAINT fk_transaction_account
        FOREIGN KEY (account_id)
        REFERENCES bancocore.accounts(id),

    CONSTRAINT chk_transaction_direction
        CHECK (direction IN ('DEBIT', 'CREDIT')),

    CONSTRAINT chk_transaction_amount
        CHECK (amount > 0 AND amount <> 'NaN'::NUMERIC),

    CONSTRAINT chk_transaction_balances
        CHECK (
            balance_before >= 0
            AND balance_after >= 0
            AND balance_before <> 'NaN'::NUMERIC
            AND balance_after <> 'NaN'::NUMERIC
        ),

    CONSTRAINT chk_transaction_calculation
        CHECK (
            (direction = 'CREDIT'
                AND balance_after = balance_before + amount)
            OR
            (direction = 'DEBIT'
                AND balance_after = balance_before - amount)
        ),

    CONSTRAINT uq_transaction_movement
        UNIQUE (operation_id, account_id, direction)
);

CREATE TABLE bancocore.fund_holds (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id BIGINT NOT NULL,
    operation_id BIGINT UNIQUE NOT NULL,
    amount NUMERIC(19,2) NOT NULL,
    reason VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ,
    released_at TIMESTAMPTZ,

    CONSTRAINT fk_hold_account
        FOREIGN KEY (account_id)
        REFERENCES bancocore.accounts(id),

    CONSTRAINT fk_hold_operation
        FOREIGN KEY (operation_id)
        REFERENCES bancocore.operations(id),

    CONSTRAINT chk_hold_amount
        CHECK (amount > 0 AND amount <> 'NaN'::NUMERIC),

    CONSTRAINT chk_hold_status
        CHECK (status IN (
            'ACTIVE',
            'RELEASED',
            'CONSUMED',
            'EXPIRED'
        )),

    CONSTRAINT chk_hold_expiration
        CHECK (expires_at IS NULL OR expires_at > created_at),

    CONSTRAINT chk_hold_release
        CHECK (
            (status = 'ACTIVE' AND released_at IS NULL)
            OR
            (status <> 'ACTIVE' AND released_at IS NOT NULL)
        )
);

CREATE TABLE bancocore.approvals (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    operation_id BIGINT UNIQUE NOT NULL,
    supervisor_id BIGINT,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    reason VARCHAR(255),
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    decided_at TIMESTAMPTZ,

    CONSTRAINT fk_approval_operation
        FOREIGN KEY (operation_id)
        REFERENCES bancocore.operations(id),

    CONSTRAINT fk_approval_supervisor
        FOREIGN KEY (supervisor_id)
        REFERENCES bancocore.users(id),

    CONSTRAINT chk_approval_status
        CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED')),

    CONSTRAINT chk_approval_decision
        CHECK (
            (
                status = 'PENDING'
                AND decided_at IS NULL
                AND supervisor_id IS NULL
            )
            OR
            (
                status IN ('APPROVED', 'REJECTED')
                AND decided_at IS NOT NULL
                AND supervisor_id IS NOT NULL
            )
        ),

    CONSTRAINT chk_approval_rejection
        CHECK (
            status <> 'REJECTED'
            OR (reason IS NOT NULL AND TRIM(reason) <> '')
        )
);

CREATE TABLE bancocore.operation_limits (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_id BIGINT NOT NULL,
    account_type_id BIGINT NOT NULL,
    operation_type VARCHAR(30) NOT NULL,
    max_amount NUMERIC(19,2) NOT NULL,
    approval_threshold NUMERIC(19,2),
    daily_limit NUMERIC(19,2),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ,

    CONSTRAINT fk_limit_role
        FOREIGN KEY (role_id)
        REFERENCES bancocore.roles(id),

    CONSTRAINT fk_limit_account_type
        FOREIGN KEY (account_type_id)
        REFERENCES bancocore.account_types(id),

    CONSTRAINT chk_limit_operation
        CHECK (operation_type IN (
            'DEPOSIT',
            'WITHDRAWAL',
            'TRANSFER',
            'SERVICE_PAYMENT',
            'REVERSAL'
        )),

    CONSTRAINT chk_max_amount
        CHECK (max_amount > 0 AND max_amount <> 'NaN'::NUMERIC),

    CONSTRAINT chk_approval_threshold
        CHECK (
            approval_threshold IS NULL
            OR (
                approval_threshold > 0
                AND approval_threshold <= max_amount
            )
        ),

    CONSTRAINT chk_daily_limit
        CHECK (
            daily_limit IS NULL
            OR (daily_limit > 0 AND daily_limit <> 'NaN'::NUMERIC)
        )
);

CREATE UNIQUE INDEX uq_active_operation_limit
ON bancocore.operation_limits (
    role_id,
    account_type_id,
    operation_type
)
WHERE active = TRUE;

CREATE TABLE bancocore.service_providers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    provider_code VARCHAR(20) UNIQUE NOT NULL,
    provider_name VARCHAR(100) NOT NULL,
    service_type VARCHAR(30) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_service_type
        CHECK (service_type IN (
            'ELECTRICITY',
            'WATER',
            'INTERNET'
        ))
);

CREATE TABLE bancocore.service_payments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    operation_id BIGINT UNIQUE NOT NULL,
    provider_id BIGINT NOT NULL,
    bill_reference VARCHAR(50) NOT NULL,
    payment_reference VARCHAR(50) UNIQUE NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_payment_operation
        FOREIGN KEY (operation_id)
        REFERENCES bancocore.operations(id),

    CONSTRAINT fk_payment_provider
        FOREIGN KEY (provider_id)
        REFERENCES bancocore.service_providers(id)
);

CREATE TABLE bancocore.notifications (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL,
    operation_id BIGINT,
    notification_type VARCHAR(40) NOT NULL,
    title VARCHAR(120) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    read_at TIMESTAMPTZ,

    CONSTRAINT fk_notification_user
        FOREIGN KEY (user_id)
        REFERENCES bancocore.users(id),

    CONSTRAINT fk_notification_operation
        FOREIGN KEY (operation_id)
        REFERENCES bancocore.operations(id),

    CONSTRAINT chk_notification_type
        CHECK (notification_type IN (
            'DEPOSIT_COMPLETED',
            'WITHDRAWAL_COMPLETED',
            'TRANSFER_COMPLETED',
            'PAYMENT_COMPLETED',
            'APPROVAL_PENDING',
            'OPERATION_REJECTED',
            'ACCOUNT_BLOCKED',
            'ACCOUNT_UNBLOCKED'
        )),

    CONSTRAINT chk_notification_read
        CHECK (
            (is_read = FALSE AND read_at IS NULL)
            OR
            (is_read = TRUE AND read_at IS NOT NULL)
        )
);

CREATE TABLE bancocore.audit_logs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    actor_user_id BIGINT,
    action VARCHAR(50) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id BIGINT,
    details JSONB,
    result VARCHAR(20) NOT NULL,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_audit_user
        FOREIGN KEY (actor_user_id)
        REFERENCES bancocore.users(id)
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'bancocore'
AND table_type = 'BASE TABLE'
ORDER BY table_name;

SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = 'bancocore'
AND table_type = 'BASE TABLE';

SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = 'bancocore'
AND table_type = 'BASE TABLE';