-- PostgreSQL schema base for SGA WCARO

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =========================
-- Security and access
-- =========================
CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE permissions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE role_permissions (
    role_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    permission_id UUID NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE user_roles (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- =========================
-- Core masters
-- =========================
CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(150) NOT NULL,
    tax_id VARCHAR(30),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE contracts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id),
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    location VARCHAR(200),
    status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
    start_date DATE,
    end_date DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE warehouses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id),
    contract_id UUID REFERENCES contracts(id),
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    type VARCHAR(30) NOT NULL CHECK (type IN ('CENTRAL', 'OBRA')),
    city VARCHAR(100),
    address TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE user_scopes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    contract_id UUID REFERENCES contracts(id),
    warehouse_id UUID REFERENCES warehouses(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sku VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    category_id UUID REFERENCES categories(id),
    unit VARCHAR(20) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =========================
-- Inventory
-- =========================
CREATE TABLE warehouse_stock (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    product_id UUID NOT NULL REFERENCES products(id),
    qty_on_hand NUMERIC(14,3) NOT NULL DEFAULT 0,
    qty_reserved NUMERIC(14,3) NOT NULL DEFAULT 0,
    qty_available NUMERIC(14,3) NOT NULL DEFAULT 0,
    min_stock NUMERIC(14,3) NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (warehouse_id, product_id)
);

CREATE TABLE inventory_movements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    product_id UUID NOT NULL REFERENCES products(id),
    movement_type VARCHAR(30) NOT NULL,
    qty NUMERIC(14,3) NOT NULL,
    unit_cost NUMERIC(14,4),
    ref_type VARCHAR(40) NOT NULL,
    ref_id UUID NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL REFERENCES users(id),
    notes TEXT
);

CREATE INDEX idx_inventory_movements_wh_prod_date
    ON inventory_movements (warehouse_id, product_id, occurred_at);

-- =========================
-- Requests and approvals
-- =========================
CREATE TABLE material_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_number VARCHAR(40) UNIQUE NOT NULL,
    company_id UUID NOT NULL REFERENCES companies(id),
    contract_id UUID NOT NULL REFERENCES contracts(id),
    warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    requested_by UUID NOT NULL REFERENCES users(id),
    status VARCHAR(40) NOT NULL,
    need_date DATE,
    justification TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE material_request_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_id UUID NOT NULL REFERENCES material_requests(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES products(id),
    qty_requested NUMERIC(14,3) NOT NULL,
    qty_approved NUMERIC(14,3) NOT NULL DEFAULT 0,
    qty_supplied NUMERIC(14,3) NOT NULL DEFAULT 0,
    notes TEXT
);

CREATE TABLE request_approvals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_id UUID NOT NULL REFERENCES material_requests(id) ON DELETE CASCADE,
    level VARCHAR(30) NOT NULL CHECK (level IN ('RESIDENTE', 'ADMIN')),
    action VARCHAR(20) NOT NULL CHECK (action IN ('APPROVED', 'REJECTED', 'PARTIAL_APPROVED')),
    approved_by UUID NOT NULL REFERENCES users(id),
    approved_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    comments TEXT
);

-- =========================
-- Purchases
-- =========================
CREATE TABLE suppliers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(180) NOT NULL,
    tax_id VARCHAR(30),
    contact_name VARCHAR(120),
    contact_phone VARCHAR(30),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE purchase_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    po_number VARCHAR(40) UNIQUE NOT NULL,
    company_id UUID NOT NULL REFERENCES companies(id),
    supplier_id UUID NOT NULL REFERENCES suppliers(id),
    buyer_id UUID NOT NULL REFERENCES users(id),
    status VARCHAR(30) NOT NULL,
    expected_date DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE purchase_order_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    purchase_order_id UUID NOT NULL REFERENCES purchase_orders(id) ON DELETE CASCADE,
    request_item_id UUID REFERENCES material_request_items(id),
    product_id UUID NOT NULL REFERENCES products(id),
    qty_ordered NUMERIC(14,3) NOT NULL,
    qty_received NUMERIC(14,3) NOT NULL DEFAULT 0,
    unit_price NUMERIC(14,4)
);

-- =========================
-- Reception and dispatch
-- =========================
CREATE TABLE central_receptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    reception_number VARCHAR(40) UNIQUE NOT NULL,
    purchase_order_id UUID NOT NULL REFERENCES purchase_orders(id),
    central_warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    received_by UUID NOT NULL REFERENCES users(id),
    status VARCHAR(30) NOT NULL,
    received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    notes TEXT
);

CREATE TABLE central_reception_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    reception_id UUID NOT NULL REFERENCES central_receptions(id) ON DELETE CASCADE,
    purchase_order_item_id UUID NOT NULL REFERENCES purchase_order_items(id),
    qty_received NUMERIC(14,3) NOT NULL,
    qty_rejected NUMERIC(14,3) NOT NULL DEFAULT 0,
    condition_status VARCHAR(30) NOT NULL DEFAULT 'OK',
    notes TEXT
);

CREATE TABLE dispatches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    dispatch_number VARCHAR(40) UNIQUE NOT NULL,
    request_id UUID NOT NULL REFERENCES material_requests(id),
    from_warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    to_warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    dispatched_by UUID NOT NULL REFERENCES users(id),
    status VARCHAR(30) NOT NULL,
    dispatched_at TIMESTAMPTZ,
    arrived_at TIMESTAMPTZ,
    transport_reference VARCHAR(120),
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE dispatch_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    dispatch_id UUID NOT NULL REFERENCES dispatches(id) ON DELETE CASCADE,
    request_item_id UUID REFERENCES material_request_items(id),
    product_id UUID NOT NULL REFERENCES products(id),
    qty_dispatched NUMERIC(14,3) NOT NULL,
    qty_received NUMERIC(14,3) NOT NULL DEFAULT 0,
    qty_rejected NUMERIC(14,3) NOT NULL DEFAULT 0
);

CREATE TABLE site_receptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    reception_number VARCHAR(40) UNIQUE NOT NULL,
    dispatch_id UUID NOT NULL REFERENCES dispatches(id),
    site_warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    received_by UUID NOT NULL REFERENCES users(id),
    status VARCHAR(30) NOT NULL,
    received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    notes TEXT
);

CREATE TABLE site_reception_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    site_reception_id UUID NOT NULL REFERENCES site_receptions(id) ON DELETE CASCADE,
    dispatch_item_id UUID NOT NULL REFERENCES dispatch_items(id),
    qty_accepted NUMERIC(14,3) NOT NULL DEFAULT 0,
    qty_rejected NUMERIC(14,3) NOT NULL DEFAULT 0,
    condition_status VARCHAR(30) NOT NULL DEFAULT 'OK',
    notes TEXT
);

-- =========================
-- Warehouse transfers
-- =========================
CREATE TABLE warehouse_transfers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transfer_number VARCHAR(40) UNIQUE NOT NULL,
    from_warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    to_warehouse_id UUID NOT NULL REFERENCES warehouses(id),
    requested_by UUID NOT NULL REFERENCES users(id),
    approved_by UUID REFERENCES users(id),
    status VARCHAR(30) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    dispatched_at TIMESTAMPTZ,
    received_at TIMESTAMPTZ,
    notes TEXT
);

CREATE TABLE warehouse_transfer_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transfer_id UUID NOT NULL REFERENCES warehouse_transfers(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES products(id),
    qty_requested NUMERIC(14,3) NOT NULL,
    qty_dispatched NUMERIC(14,3) NOT NULL DEFAULT 0,
    qty_received NUMERIC(14,3) NOT NULL DEFAULT 0
);

-- =========================
-- Evidence and audit
-- =========================
CREATE TABLE evidence_files (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    entity_type VARCHAR(40) NOT NULL,
    entity_id UUID NOT NULL,
    incident_type VARCHAR(40) NOT NULL,
    file_url TEXT NOT NULL,
    uploaded_by UUID NOT NULL REFERENCES users(id),
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    comments TEXT
);

CREATE TABLE audit_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_type VARCHAR(80) NOT NULL,
    entity_type VARCHAR(40) NOT NULL,
    entity_id UUID NOT NULL,
    actor_user_id UUID REFERENCES users(id),
    actor_role VARCHAR(40),
    company_id UUID REFERENCES companies(id),
    contract_id UUID REFERENCES contracts(id),
    warehouse_id UUID REFERENCES warehouses(id),
    before_data JSONB,
    after_data JSONB,
    metadata JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audit_events_entity ON audit_events(entity_type, entity_id);
CREATE INDEX idx_audit_events_created ON audit_events(created_at);

-- =========================
-- Notifications
-- =========================
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(180) NOT NULL,
    body TEXT NOT NULL,
    type VARCHAR(30) NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    read_at TIMESTAMPTZ
);

CREATE INDEX idx_notifications_user_read ON notifications(user_id, is_read, created_at);
