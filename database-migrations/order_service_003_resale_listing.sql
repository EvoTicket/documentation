-- Order-Service Task 4: Resale listing foundation
-- Run against the order_service schema.

CREATE SCHEMA IF NOT EXISTS order_service;

CREATE TABLE IF NOT EXISTS order_service.resale_listings (
    id BIGSERIAL PRIMARY KEY,
    listing_code VARCHAR(255) NOT NULL,
    ticket_asset_id BIGINT NOT NULL,
    seller_id BIGINT NOT NULL,
    buyer_id BIGINT,
    payment_order_id BIGINT,
    original_price NUMERIC(38, 2) NOT NULL,
    listing_price NUMERIC(38, 2) NOT NULL,
    price_cap NUMERIC(38, 2) NOT NULL,
    platform_fee_amount NUMERIC(38, 2) NOT NULL,
    organizer_royalty_amount NUMERIC(38, 2) NOT NULL DEFAULT 0,
    seller_payout_amount NUMERIC(38, 2) NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    expires_at TIMESTAMP,
    sold_at TIMESTAMP,
    cancelled_at TIMESTAMP,
    version BIGINT NOT NULL DEFAULT 0,
    CONSTRAINT uk_resale_listings_listing_code UNIQUE (listing_code),
    CONSTRAINT fk_resale_listings_ticket_asset
        FOREIGN KEY (ticket_asset_id) REFERENCES order_service.ticket_assets(id),
    CONSTRAINT fk_resale_listings_payment_order
        FOREIGN KEY (payment_order_id) REFERENCES order_service.orders(id)
);

CREATE INDEX IF NOT EXISTS idx_resale_listing_ticket_asset_id
    ON order_service.resale_listings (ticket_asset_id);

CREATE INDEX IF NOT EXISTS idx_resale_listing_seller_id
    ON order_service.resale_listings (seller_id);

CREATE INDEX IF NOT EXISTS idx_resale_listing_buyer_id
    ON order_service.resale_listings (buyer_id);

CREATE INDEX IF NOT EXISTS idx_resale_listing_status
    ON order_service.resale_listings (status);

CREATE INDEX IF NOT EXISTS idx_resale_listing_created_at
    ON order_service.resale_listings (created_at);

CREATE UNIQUE INDEX IF NOT EXISTS uk_resale_listing_active_ticket_asset
    ON order_service.resale_listings (ticket_asset_id)
    WHERE status IN ('ACTIVE', 'PAYMENT_PENDING');
