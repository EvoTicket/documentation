-- Order-Service Task 3: TicketProvenance foundation
-- Run against the order_service schema.

CREATE SCHEMA IF NOT EXISTS order_service;

CREATE TABLE IF NOT EXISTS order_service.ticket_provenance (
    id BIGSERIAL PRIMARY KEY,
    ticket_asset_id BIGINT NOT NULL,
    from_user_id BIGINT,
    to_user_id BIGINT,
    action_type VARCHAR(50) NOT NULL,
    order_code VARCHAR(255),
    resale_listing_code VARCHAR(255),
    price NUMERIC(38, 2),
    tx_hash VARCHAR(255),
    token_id VARCHAR(255),
    chain_status VARCHAR(50),
    description VARCHAR(255),
    created_at TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_ticket_provenance_ticket_asset_id
    ON order_service.ticket_provenance (ticket_asset_id);

CREATE INDEX IF NOT EXISTS idx_ticket_provenance_action_type
    ON order_service.ticket_provenance (action_type);

CREATE INDEX IF NOT EXISTS idx_ticket_provenance_created_at
    ON order_service.ticket_provenance (created_at);

CREATE UNIQUE INDEX IF NOT EXISTS uk_ticket_provenance_primary_issued
    ON order_service.ticket_provenance (ticket_asset_id, action_type, order_code)
    WHERE action_type = 'PRIMARY_ISSUED' AND order_code IS NOT NULL;
