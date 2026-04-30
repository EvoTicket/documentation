-- Order-Service Task 1: OrderType + TicketAsset foundation
-- Run against the order_service schema.

CREATE SCHEMA IF NOT EXISTS order_service;

ALTER TABLE order_service.orders
    ADD COLUMN IF NOT EXISTS order_type VARCHAR(20) NOT NULL DEFAULT 'PRIMARY';

UPDATE order_service.orders
SET order_type = 'PRIMARY'
WHERE order_type IS NULL;

CREATE TABLE IF NOT EXISTS order_service.ticket_assets (
    id BIGSERIAL PRIMARY KEY,
    asset_code VARCHAR(255) NOT NULL,
    order_item_id BIGINT NOT NULL,
    original_order_id BIGINT NOT NULL,
    original_order_code VARCHAR(255) NOT NULL,
    event_id BIGINT NOT NULL,
    event_name VARCHAR(255),
    showtime_id BIGINT,
    event_start_time TIMESTAMP,
    event_end_time TIMESTAMP,
    venue_name VARCHAR(255),
    venue_address VARCHAR(255),
    ticket_type_id BIGINT NOT NULL,
    ticket_type_name VARCHAR(255),
    ticket_code VARCHAR(255),
    original_price NUMERIC(38, 2) NOT NULL,
    original_buyer_id BIGINT NOT NULL,
    current_owner_id BIGINT NOT NULL,
    access_status VARCHAR(50) NOT NULL,
    chain_status VARCHAR(50) NOT NULL,
    token_id VARCHAR(255),
    tx_hash VARCHAR(255),
    contract_address VARCHAR(255),
    qr_secret_hash VARCHAR(255),
    qr_secret_version INTEGER NOT NULL DEFAULT 1,
    current_resale_listing_id BIGINT,
    used_at TIMESTAMP,
    version BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT uk_ticket_assets_asset_code UNIQUE (asset_code),
    CONSTRAINT uk_ticket_assets_order_item_id UNIQUE (order_item_id),
    CONSTRAINT fk_ticket_assets_order_item
        FOREIGN KEY (order_item_id) REFERENCES order_service.order_items(id)
);

CREATE INDEX IF NOT EXISTS idx_ticket_asset_current_owner_id
    ON order_service.ticket_assets (current_owner_id);

CREATE INDEX IF NOT EXISTS idx_ticket_asset_event_id
    ON order_service.ticket_assets (event_id);

CREATE INDEX IF NOT EXISTS idx_ticket_asset_ticket_type_id
    ON order_service.ticket_assets (ticket_type_id);

CREATE INDEX IF NOT EXISTS idx_ticket_asset_access_status
    ON order_service.ticket_assets (access_status);

CREATE INDEX IF NOT EXISTS idx_ticket_asset_chain_status
    ON order_service.ticket_assets (chain_status);
