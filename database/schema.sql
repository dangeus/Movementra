CREATE TABLE companies
(
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name       VARCHAR(150) NOT NULL,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE users
(
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email         VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT         NOT NULL,
    first_name    VARCHAR(100),
    last_name     VARCHAR(100),
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE company_members
(
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id BIGINT      NOT NULL,
    user_id    BIGINT      NOT NULL,
    status     VARCHAR(20) NOT NULL DEFAULT 'active',
    joined_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_company_members_company
        FOREIGN KEY (company_id)
            REFERENCES companies (id)
            ON DELETE CASCADE,

    CONSTRAINT fk_company_members_user
        FOREIGN KEY (user_id)
            REFERENCES users (id)
            ON DELETE CASCADE,

    CONSTRAINT uq_company_member
        UNIQUE (company_id, user_id),

    CONSTRAINT uq_company_member_id
        UNIQUE (id, company_id),

    CONSTRAINT chk_company_member_status
        CHECK (status IN ('active', 'invited', 'suspended'))
);

CREATE TABLE warehouses
(
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id  BIGINT       NOT NULL,
    name        VARCHAR(150) NOT NULL,
    address     TEXT,
    description TEXT,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_warehouses_company
        FOREIGN KEY (company_id)
            REFERENCES companies (id)
            ON DELETE CASCADE,

    CONSTRAINT uq_warehouse_id_company
        UNIQUE (id, company_id),

    CONSTRAINT uq_warehouse_name
        UNIQUE (company_id, name)
);

CREATE TABLE products
(
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id  BIGINT       NOT NULL,
    sku         VARCHAR(100) NOT NULL,
    name        VARCHAR(200) NOT NULL,
    description TEXT,
    unit        VARCHAR(30)  NOT NULL DEFAULT 'pcs',
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_products_company
        FOREIGN KEY (company_id)
            REFERENCES companies (id)
            ON DELETE CASCADE,

    CONSTRAINT uq_product_id_company
        UNIQUE (id, company_id),

    CONSTRAINT uq_product_sku
        UNIQUE (company_id, sku)
);

CREATE TABLE inventory
(
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id        BIGINT         NOT NULL,
    warehouse_id      BIGINT         NOT NULL,
    product_id        BIGINT         NOT NULL,
    quantity          NUMERIC(15, 3) NOT NULL DEFAULT 0,
    reserved_quantity NUMERIC(15, 3) NOT NULL DEFAULT 0,
    updated_at        TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_inventory_warehouse
        FOREIGN KEY (warehouse_id, company_id)
            REFERENCES warehouses (id, company_id),

    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id, company_id)
            REFERENCES products (id, company_id),

    CONSTRAINT uq_inventory_location_product
        UNIQUE (warehouse_id, product_id),

    CONSTRAINT chk_inventory_quantity
        CHECK (quantity >= 0),

    CONSTRAINT chk_inventory_reserved
        CHECK (
            reserved_quantity >= 0
                AND reserved_quantity <= quantity
            )
);

CREATE TABLE roles
(
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id  BIGINT       NOT NULL,
    code        VARCHAR(50)  NOT NULL,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_roles_company
        FOREIGN KEY (company_id)
            REFERENCES companies (id)
            ON DELETE CASCADE,

    CONSTRAINT uq_role_id_company
        UNIQUE (id, company_id),

    CONSTRAINT uq_role_code
        UNIQUE (company_id, code)
);

CREATE TABLE permissions
(
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code        VARCHAR(100) NOT NULL UNIQUE,
    name        VARCHAR(150) NOT NULL,
    description TEXT
);

CREATE TABLE user_roles
(
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id        BIGINT      NOT NULL,
    company_member_id BIGINT      NOT NULL,
    role_id           BIGINT      NOT NULL,
    assigned_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_user_roles_member
        FOREIGN KEY (company_member_id, company_id)
            REFERENCES company_members (id, company_id)
            ON DELETE CASCADE,

    CONSTRAINT fk_user_roles_role
        FOREIGN KEY (role_id, company_id)
            REFERENCES roles (id, company_id)
            ON DELETE CASCADE,

    CONSTRAINT uq_user_role
        UNIQUE (company_member_id, role_id)
);

CREATE TABLE role_permissions
(
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_id       BIGINT NOT NULL,
    permission_id BIGINT NOT NULL,

    CONSTRAINT fk_role_permissions_role
        FOREIGN KEY (role_id)
            REFERENCES roles (id)
            ON DELETE CASCADE,

    CONSTRAINT fk_role_permissions_permission
        FOREIGN KEY (permission_id)
            REFERENCES permissions (id)
            ON DELETE CASCADE,

    CONSTRAINT uq_role_permission
        UNIQUE (role_id, permission_id)
);

CREATE TABLE warehouse_access
(
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id        BIGINT      NOT NULL,
    company_member_id BIGINT      NOT NULL,
    warehouse_id      BIGINT      NOT NULL,
    granted_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_warehouse_access_member
        FOREIGN KEY (company_member_id, company_id)
            REFERENCES company_members (id, company_id)
            ON DELETE CASCADE,

    CONSTRAINT fk_warehouse_access_warehouse
        FOREIGN KEY (warehouse_id, company_id)
            REFERENCES warehouses (id, company_id)
            ON DELETE CASCADE,

    CONSTRAINT uq_warehouse_access
        UNIQUE (company_member_id, warehouse_id)
);

CREATE TABLE receipts
(
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id           BIGINT      NOT NULL,
    warehouse_id         BIGINT      NOT NULL,
    created_by_member_id BIGINT      NOT NULL,
    document_number      VARCHAR(100),
    supplier_name        VARCHAR(200),
    status               VARCHAR(20) NOT NULL DEFAULT 'draft',
    notes                TEXT,
    received_at          TIMESTAMPTZ,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_receipts_warehouse
        FOREIGN KEY (warehouse_id, company_id)
            REFERENCES warehouses (id, company_id),

    CONSTRAINT fk_receipts_member
        FOREIGN KEY (created_by_member_id, company_id)
            REFERENCES company_members (id, company_id),

    CONSTRAINT uq_receipt_id_company
        UNIQUE (id, company_id),

    CONSTRAINT chk_receipt_status
        CHECK (status IN ('draft', 'completed', 'cancelled'))
);

CREATE TABLE receipt_items
(
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id BIGINT         NOT NULL,
    receipt_id BIGINT         NOT NULL,
    product_id BIGINT         NOT NULL,
    quantity   NUMERIC(15, 3) NOT NULL,
    unit_cost  NUMERIC(15, 2) NOT NULL DEFAULT 0,

    CONSTRAINT fk_receipt_items_receipt
        FOREIGN KEY (receipt_id, company_id)
            REFERENCES receipts (id, company_id)
            ON DELETE CASCADE,

    CONSTRAINT fk_receipt_items_product
        FOREIGN KEY (product_id, company_id)
            REFERENCES products (id, company_id),

    CONSTRAINT chk_receipt_item_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_receipt_item_cost
        CHECK (unit_cost >= 0)
);

CREATE TABLE write_offs
(
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id           BIGINT      NOT NULL,
    warehouse_id         BIGINT      NOT NULL,
    created_by_member_id BIGINT      NOT NULL,
    document_number      VARCHAR(100),
    reason               TEXT        NOT NULL,
    status               VARCHAR(20) NOT NULL DEFAULT 'draft',
    notes                TEXT,
    written_off_at       TIMESTAMPTZ,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_write_offs_warehouse
        FOREIGN KEY (warehouse_id, company_id)
            REFERENCES warehouses (id, company_id),

    CONSTRAINT fk_write_offs_member
        FOREIGN KEY (created_by_member_id, company_id)
            REFERENCES company_members (id, company_id),

    CONSTRAINT uq_write_off_id_company
        UNIQUE (id, company_id),

    CONSTRAINT chk_write_off_status
        CHECK (status IN ('draft', 'completed', 'cancelled'))
);

CREATE TABLE write_off_items
(
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id   BIGINT         NOT NULL,
    write_off_id BIGINT         NOT NULL,
    product_id   BIGINT         NOT NULL,
    quantity     NUMERIC(15, 3) NOT NULL,

    CONSTRAINT fk_write_off_items_document
        FOREIGN KEY (write_off_id, company_id)
            REFERENCES write_offs (id, company_id)
            ON DELETE CASCADE,

    CONSTRAINT fk_write_off_items_product
        FOREIGN KEY (product_id, company_id)
            REFERENCES products (id, company_id),

    CONSTRAINT chk_write_off_item_quantity
        CHECK (quantity > 0)
);

CREATE TABLE transfers
(
    id                       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id               BIGINT      NOT NULL,
    source_warehouse_id      BIGINT      NOT NULL,
    destination_warehouse_id BIGINT      NOT NULL,
    created_by_member_id     BIGINT      NOT NULL,
    document_number          VARCHAR(100),
    status                   VARCHAR(20) NOT NULL DEFAULT 'draft',
    notes                    TEXT,
    transferred_at           TIMESTAMPTZ,
    created_at               TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at               TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_transfers_source_warehouse
        FOREIGN KEY (source_warehouse_id, company_id)
            REFERENCES warehouses (id, company_id),

    CONSTRAINT fk_transfers_destination_warehouse
        FOREIGN KEY (destination_warehouse_id, company_id)
            REFERENCES warehouses (id, company_id),

    CONSTRAINT fk_transfers_member
        FOREIGN KEY (created_by_member_id, company_id)
            REFERENCES company_members (id, company_id),

    CONSTRAINT uq_transfer_id_company
        UNIQUE (id, company_id),

    CONSTRAINT chk_transfer_warehouses
        CHECK (source_warehouse_id <> destination_warehouse_id),

    CONSTRAINT chk_transfer_status
        CHECK (status IN ('draft', 'in_transit', 'completed', 'cancelled'))
);

CREATE TABLE transfer_items
(
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id  BIGINT         NOT NULL,
    transfer_id BIGINT         NOT NULL,
    product_id  BIGINT         NOT NULL,
    quantity    NUMERIC(15, 3) NOT NULL,

    CONSTRAINT fk_transfer_items_transfer
        FOREIGN KEY (transfer_id, company_id)
            REFERENCES transfers (id, company_id)
            ON DELETE CASCADE,

    CONSTRAINT fk_transfer_items_product
        FOREIGN KEY (product_id, company_id)
            REFERENCES products (id, company_id),

    CONSTRAINT chk_transfer_item_quantity
        CHECK (quantity > 0)
);

CREATE TABLE stocktakes
(
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id           BIGINT      NOT NULL,
    warehouse_id         BIGINT      NOT NULL,
    created_by_member_id BIGINT      NOT NULL,
    document_number      VARCHAR(100),
    status               VARCHAR(20) NOT NULL DEFAULT 'draft',
    notes                TEXT,
    counted_at           TIMESTAMPTZ,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_stocktakes_warehouse
        FOREIGN KEY (warehouse_id, company_id)
            REFERENCES warehouses (id, company_id),

    CONSTRAINT fk_stocktakes_member
        FOREIGN KEY (created_by_member_id, company_id)
            REFERENCES company_members (id, company_id),

    CONSTRAINT uq_stocktake_id_company
        UNIQUE (id, company_id),

    CONSTRAINT chk_stocktake_status
        CHECK (status IN ('draft', 'completed', 'cancelled'))
);

CREATE TABLE stocktake_items
(
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id        BIGINT         NOT NULL,
    stocktake_id      BIGINT         NOT NULL,
    product_id        BIGINT         NOT NULL,
    expected_quantity NUMERIC(15, 3) NOT NULL,
    actual_quantity   NUMERIC(15, 3) NOT NULL,

    CONSTRAINT fk_stocktake_items_stocktake
        FOREIGN KEY (stocktake_id, company_id)
            REFERENCES stocktakes (id, company_id)
            ON DELETE CASCADE,

    CONSTRAINT fk_stocktake_items_product
        FOREIGN KEY (product_id, company_id)
            REFERENCES products (id, company_id),

    CONSTRAINT chk_stocktake_expected
        CHECK (expected_quantity >= 0),

    CONSTRAINT chk_stocktake_actual
        CHECK (actual_quantity >= 0),

    CONSTRAINT uq_stocktake_product
        UNIQUE (stocktake_id, product_id)
);

CREATE TABLE inventory_transactions
(
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id           BIGINT         NOT NULL,
    warehouse_id         BIGINT         NOT NULL,
    product_id           BIGINT         NOT NULL,
    created_by_member_id BIGINT,
    transaction_type     VARCHAR(30)    NOT NULL,
    quantity_change      NUMERIC(15, 3) NOT NULL,
    source_type          VARCHAR(30),
    source_id            BIGINT,
    notes                TEXT,
    created_at           TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_inventory_transactions_warehouse
        FOREIGN KEY (warehouse_id, company_id)
            REFERENCES warehouses (id, company_id),

    CONSTRAINT fk_inventory_transactions_product
        FOREIGN KEY (product_id, company_id)
            REFERENCES products (id, company_id),

    CONSTRAINT fk_inventory_transactions_member
        FOREIGN KEY (created_by_member_id, company_id)
            REFERENCES company_members (id, company_id),

    CONSTRAINT chk_inventory_transaction_type
        CHECK (
            transaction_type IN (
                                 'receipt',
                                 'write_off',
                                 'transfer_in',
                                 'transfer_out',
                                 'stocktake',
                                 'adjustment'
                )
            ),

    CONSTRAINT chk_inventory_transaction_quantity
        CHECK (quantity_change <> 0)
);

CREATE INDEX idx_company_members_user
    ON company_members (user_id);

CREATE INDEX idx_warehouses_company
    ON warehouses (company_id);

CREATE INDEX idx_products_company
    ON products (company_id);

CREATE INDEX idx_inventory_warehouse
    ON inventory (warehouse_id);

CREATE INDEX idx_inventory_product
    ON inventory (product_id);

CREATE INDEX idx_user_roles_member
    ON user_roles (company_member_id);

CREATE INDEX idx_warehouse_access_member
    ON warehouse_access (company_member_id);

CREATE INDEX idx_receipts_warehouse
    ON receipts (warehouse_id);

CREATE INDEX idx_receipts_created_at
    ON receipts (created_at);

CREATE INDEX idx_receipt_items_receipt
    ON receipt_items (receipt_id);

CREATE INDEX idx_write_offs_warehouse
    ON write_offs (warehouse_id);

CREATE INDEX idx_write_off_items_document
    ON write_off_items (write_off_id);

CREATE INDEX idx_transfers_source_warehouse
    ON transfers (source_warehouse_id);

CREATE INDEX idx_transfers_destination_warehouse
    ON transfers (destination_warehouse_id);

CREATE INDEX idx_transfer_items_transfer
    ON transfer_items (transfer_id);

CREATE INDEX idx_stocktakes_warehouse
    ON stocktakes (warehouse_id);

CREATE INDEX idx_stocktake_items_stocktake
    ON stocktake_items (stocktake_id);

CREATE INDEX idx_inventory_transactions_product
    ON inventory_transactions (product_id);

CREATE INDEX idx_inventory_transactions_warehouse
    ON inventory_transactions (warehouse_id);

CREATE INDEX idx_inventory_transactions_created_at
    ON inventory_transactions (created_at);
