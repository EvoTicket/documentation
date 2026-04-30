# Web2 Resale Local Verification Plan

## Prerequisites

- Start PostgreSQL, Redis, Eureka, and Order-Service with the local profile.
- Confirm Order-Service uses the `order_service` schema.
- Apply the manual SQL files in order:
  - `documentation/database-migrations/order_service_001_ticket_asset_foundation.sql`
  - `documentation/database-migrations/order_service_002_ticket_provenance.sql`
  - `documentation/database-migrations/order_service_003_resale_listing.sql`

## Database Checks

- In DBeaver, verify these tables exist in `order_service`:
  - `orders`
  - `order_items`
  - `ticket_assets`
  - `ticket_provenance`
  - `resale_listings`
- Verify `orders.order_type` exists and defaults to `PRIMARY`.
- Verify `ticket_assets.order_item_id` and `ticket_assets.asset_code` are unique.
- Verify `resale_listings` has a partial unique index for one `ACTIVE` or `PAYMENT_PENDING` listing per ticket asset.
- Verify `ticket_provenance` has the `PRIMARY_ISSUED` idempotency index.

## Primary Ticket Asset Issuance

1. Create and pay a normal primary order.
2. Let the existing primary flow run:
   `payment-success -> order-paid -> inventory commit -> commit-ticket-success -> markPaid`.
3. Confirm one row exists in `ticket_assets` for each confirmed `order_items` row.
4. Confirm each asset has:
   - `current_owner_id` equal to the primary buyer.
   - `access_status = VALID`.
   - `chain_status = WEB2_ONLY`.
5. Confirm `ticket_provenance` contains `PRIMARY_ISSUED`.

## My Tickets

1. Call `GET /api/v1/tickets/me` as the buyer.
2. Confirm returned tickets are based on `ticket_assets.current_owner_id`.
3. Call `GET /api/v1/tickets/{ticketAssetId}`.
4. Confirm QR secret/hash fields are not exposed.
5. Call `GET /api/v1/tickets/{ticketAssetId}/resale-eligibility`.

## Resale Listing

1. Call `POST /api/v1/resale/quote`.
2. Call `POST /api/v1/resale/listings`.
3. Confirm `ticket_assets.access_status = LOCKED_RESALE`.
4. Confirm `ticket_assets.current_resale_listing_id` points to the listing.
5. Confirm `resale_listings.status = ACTIVE`.
6. Confirm `ticket_provenance` contains `RESALE_LISTED`.

## Marketplace And Checkout

1. Call `GET /api/v1/resale/listings`.
2. Call `GET /api/v1/resale/listings/{listingCode}`.
3. As a different authenticated buyer, call `POST /api/v1/resale/listings/{listingCode}/checkout`.
4. Confirm a resale order exists with:
   - `order_type = RESALE`
   - `order_status = PENDING`
   - one `order_items` snapshot
5. Confirm the listing changed to:
   - `status = PAYMENT_PENDING`
   - `buyer_id` set to the buyer
   - `payment_order_id` set to the resale order
6. Confirm the ticket asset still belongs to the seller and remains `LOCKED_RESALE`.

## Payment Success Transfer

1. Simulate or process payment success for the resale order after Task 7 code is present.
2. Confirm no `order-paid` event is published for the resale order.
3. Confirm:
   - `orders.order_status = CONFIRMED`
   - `resale_listings.status = SOLD`
   - `ticket_assets.current_owner_id` changed to the buyer
   - `ticket_assets.access_status = VALID`
   - `ticket_assets.current_resale_listing_id` is null
   - `ticket_assets.qr_secret_version` incremented
4. Confirm provenance contains:
   - `RESALE_PURCHASED`
   - `OWNERSHIP_TRANSFERRED`
   - `QR_ROTATED`
5. Confirm the seller no longer sees the ticket in My Tickets and the buyer does.

## Pending Resale Expiration

1. Create a resale checkout and leave the resale order `PENDING`.
2. Let `OrderScheduler.releaseExpiredOrders()` process it after the timeout.
3. Confirm no Inventory-Service release/commit is called for the resale order.
4. Confirm:
   - `orders.order_status = EXPIRED`
   - `resale_listings.status = ACTIVE`
   - `resale_listings.buyer_id` is null
   - `resale_listings.payment_order_id` is null
   - `ticket_assets.current_owner_id` remains the seller
   - `ticket_assets.access_status = LOCKED_RESALE`
   - `ticket_assets.current_resale_listing_id` still points to the listing

## Failure And Cancellation

1. For payment failure, call the existing failure path for a resale order.
2. Confirm the order becomes `PAYMENT_FAILED` and the listing returns to `ACTIVE`.
3. For cancellation, call the existing order cancellation path for a pending resale order.
4. Confirm the order becomes `CANCELLED` and the listing returns to `ACTIVE`.
5. Confirm neither path calls Inventory-Service or transfers ownership.

## API Surface

- Open Swagger for Order-Service.
- Confirm existing APIs remain visible.
- Confirm no new Task 8 public APIs were added.
