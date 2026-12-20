
CREATE DATABASE IF NOT EXISTS amedias
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE amedias;

-- 1. USUARIOS

CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

--2. ESPACIOS DE TRABAJO

CREATE TABLE workspaces (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type ENUM('personal', 'shared') NOT NULL DEFAULT 'personal',
    created_by BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_workspaces_creator
        FOREIGN KEY (created_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    UNIQUE KEY uq_workspace_id_creator (id, created_by)
) ENGINE=InnoDB;

-- 3. MIEMBROS DE ESPACIOS

CREATE TABLE workspace_members (
    workspace_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    role ENUM('owner', 'admin', 'member')
        NOT NULL DEFAULT 'member',
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (workspace_id, user_id),

    CONSTRAINT fk_members_workspace
        FOREIGN KEY (workspace_id)
        REFERENCES workspaces(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_members_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    INDEX idx_members_user (user_id)
) ENGINE=InnoDB;

-- 4. CUENTAS

CREATE TABLE accounts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    workspace_id BIGINT UNSIGNED NOT NULL,
    name VARCHAR(100) NOT NULL,

    type ENUM('cash', 'bank', 'digital_wallet') NOT NULL,

    initial_balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_accounts_workspace
        FOREIGN KEY (workspace_id)
        REFERENCES workspaces(id)
        ON DELETE RESTRICT,

    UNIQUE KEY uq_account_workspace_id (workspace_id, id),
    INDEX idx_accounts_workspace (workspace_id, is_active)
) ENGINE=InnoDB;

-- 5. CATEGORÍAS

CREATE TABLE categories (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    workspace_id BIGINT UNSIGNED NOT NULL,
    name VARCHAR(80) NOT NULL,

    type ENUM('income', 'expense') NOT NULL,
    color VARCHAR(7) DEFAULT '#6C8EBF',
    icon VARCHAR(50) DEFAULT 'tag',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_categories_workspace
        FOREIGN KEY (workspace_id)
        REFERENCES workspaces(id)
        ON DELETE RESTRICT,

    UNIQUE KEY uq_category_workspace_id (workspace_id, id),
    UNIQUE KEY uq_category_name_type (workspace_id, name, type),

    INDEX idx_categories_workspace_type (workspace_id, type)
) ENGINE=InnoDB;

-- 6. MOVIMIENTOS

CREATE TABLE transactions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    workspace_id BIGINT UNSIGNED NOT NULL,

    source_account_id BIGINT UNSIGNED NULL,
    destination_account_id BIGINT UNSIGNED NULL,
    category_id BIGINT UNSIGNED NULL,

    type ENUM('income', 'expense', 'transfer') NOT NULL,
    amount DECIMAL(15,2) NOT NULL,

    description VARCHAR(255) NULL,
    transaction_date DATE NOT NULL,

    created_by BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_transaction_amount
        CHECK (amount > 0),

    CONSTRAINT chk_transaction_accounts
        CHECK (
            (type = 'income'
                AND source_account_id IS NULL
                AND destination_account_id IS NOT NULL
                AND category_id IS NOT NULL)
            OR
            (type = 'expense'
                AND source_account_id IS NOT NULL
                AND destination_account_id IS NULL
                AND category_id IS NOT NULL)
            OR
            (type = 'transfer'
                AND source_account_id IS NOT NULL
                AND destination_account_id IS NOT NULL
                AND source_account_id <> destination_account_id
                AND category_id IS NULL)
        ),

    CONSTRAINT fk_transactions_workspace
        FOREIGN KEY (workspace_id)
        REFERENCES workspaces(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_transactions_source
        FOREIGN KEY (workspace_id, source_account_id)
        REFERENCES accounts(workspace_id, id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_transactions_destination
        FOREIGN KEY (workspace_id, destination_account_id)
        REFERENCES accounts(workspace_id, id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_transactions_category
        FOREIGN KEY (workspace_id, category_id)
        REFERENCES categories(workspace_id, id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_transactions_creator
        FOREIGN KEY (created_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    INDEX idx_transactions_workspace_date
        (workspace_id, transaction_date),

    INDEX idx_transactions_source
        (workspace_id, source_account_id, transaction_date),

    INDEX idx_transactions_destination
        (workspace_id, destination_account_id, transaction_date),

    INDEX idx_transactions_category
        (workspace_id, category_id, transaction_date),

    INDEX idx_transactions_type
        (workspace_id, type, transaction_date)
) ENGINE=InnoDB;

-- 7. PRESUPUESTOS

CREATE TABLE budgets (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    workspace_id BIGINT UNSIGNED NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,

    amount_limit DECIMAL(15,2) NOT NULL,
    month TINYINT UNSIGNED NOT NULL,
    year SMALLINT UNSIGNED NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_budget_amount
        CHECK (amount_limit > 0),

    CONSTRAINT chk_budget_month
        CHECK (month BETWEEN 1 AND 12),

    CONSTRAINT fk_budgets_workspace
        FOREIGN KEY (workspace_id)
        REFERENCES workspaces(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_budgets_category
        FOREIGN KEY (workspace_id, category_id)
        REFERENCES categories(workspace_id, id)
        ON DELETE RESTRICT,

    UNIQUE KEY uq_budget_period
        (workspace_id, category_id, year, month),

    INDEX idx_budgets_period (workspace_id, year, month)
) ENGINE=InnoDB;

-- 8. METAS DE AHORRO

CREATE TABLE savings_goals (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    workspace_id BIGINT UNSIGNED NOT NULL,

    name VARCHAR(120) NOT NULL,
    description TEXT NULL,

    target_amount DECIMAL(15,2) NOT NULL,
    deadline DATE NULL,

    status ENUM('active', 'completed', 'cancelled')
        NOT NULL DEFAULT 'active',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_goal_amount
        CHECK (target_amount > 0),

    CONSTRAINT fk_goals_workspace
        FOREIGN KEY (workspace_id)
        REFERENCES workspaces(id)
        ON DELETE RESTRICT,

    UNIQUE KEY uq_goal_workspace_id (workspace_id, id),
    INDEX idx_goals_workspace_status (workspace_id, status)
) ENGINE=InnoDB;

-- 9. APORTES A METAS

CREATE TABLE goal_contributions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    goal_id BIGINT UNSIGNED NOT NULL,

    amount DECIMAL(15,2) NOT NULL,
    contribution_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_contribution_amount
        CHECK (amount > 0),

    CONSTRAINT fk_contributions_goal
        FOREIGN KEY (goal_id)
        REFERENCES savings_goals(id)
        ON DELETE RESTRICT,

    INDEX idx_contributions_goal_date
        (goal_id, contribution_date)
) ENGINE=InnoDB;

-- 10. REGISTRO DE ACTIVIDAD

CREATE TABLE audit_logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    workspace_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,

    action VARCHAR(50) NOT NULL,
    entity VARCHAR(50) NOT NULL,
    entity_id BIGINT UNSIGNED NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_audit_workspace
        FOREIGN KEY (workspace_id)
        REFERENCES workspaces(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_audit_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    INDEX idx_audit_workspace_date
        (workspace_id, created_at),

    INDEX idx_audit_user (user_id)
) ENGINE=InnoDB;

-- 11. RECUPERACIÓN DE CONTRASEÑA

CREATE TABLE password_reset_tokens (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,

    token_hash VARCHAR(255) NOT NULL UNIQUE,
    expires_at DATETIME NOT NULL,
    used_at DATETIME NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_reset_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    INDEX idx_reset_expiration (expires_at)
) ENGINE=InnoDB;
