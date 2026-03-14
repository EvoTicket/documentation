# Project Baseline

## 1. Active and Frozen Repositories

At the current stage of the project, all existing repositories remain within the implementation scope and are subject to active observation and maintenance. No repository is officially frozen at this moment.

### Active repositories
- `Order-Service`
- `Inventory-Service`
- `IAM-Service`
- `Api-Gateway`
- `Notification-Service`
- `Server-Discovery`
- `Payment-Service`
- `blockchain-contracts`
- `web3-worker-service`
- `EvoTicket_FE`
- `documentation`
- `.github`

### Frozen repositories
- None at the moment.

### Source of truth by domain
- **Backend:** the set of core backend service repositories  
  (`IAM-Service`, `Inventory-Service`, `Order-Service`, `Payment-Service`, `Api-Gateway`, `Notification-Service`, `Server-Discovery`)
- **Frontend:** `EvoTicket_FE`
- **Blockchain contracts:** `blockchain-contracts`
- **Web3 worker/integration:** `web3-worker-service`
- **Documentation:** `documentation`
- **Infrastructure:** there is currently **no dedicated infrastructure repository**. Infrastructure-related configuration is currently maintained inside service repositories and deployment environments.

### Current repository notes
- All repositories remain under observation to prevent small but impactful inconsistencies across services.

---

## 2. Service Boundary

| Service | Responsible for | Not responsible for | Main data |
|---|---|---|---|
| **IAM** | Authentication and authorization.<br>User profile management.<br>Organization profile management.<br>Identity-related security and access control. | Event inventory.<br>Order creation.<br>Payment processing.<br>Blockchain minting or resale. | Users.<br>Roles.<br>Organization profiles.<br>Authentication-related data. |
| **Inventory / Event** | Event management.<br>Ticket type management.<br>Event-related metadata.<br>Reviews and favorite events.<br>Event-facing AI features currently integrated in the service. | Payment confirmation.<br>Wallet ownership.<br>Blockchain minting.<br>Final resale settlement. | Events.<br>Ticket types.<br>Reviews.<br>Favorite events.<br>Event-facing AI/chat data where applicable. |
| **Order / Booking** | Order creation.<br>Order item management.<br>Voucher application.<br>Booking-related order state before and after payment confirmation.<br>Producing order-related events for downstream processing. | Payment provider implementation.<br>NFT minting.<br>Smart contract execution. | Orders.<br>Order items.<br>Vouchers.<br>Order-related event payloads. |
| **Payment** | Payment link generation.<br>Payment callback and webhook handling.<br>Payment verification.<br>Closing the payment loop with order-related business flow. | Event inventory ownership.<br>NFT minting.<br>On-chain resale logic. | Payment requests.<br>Callback and webhook payloads.<br>Payment status.<br>Provider responses. |
| **Wallet** | Custodial wallet creation and management.<br>Wallet address ownership mapping.<br>Signing support for system-controlled blockchain actions. | Event management.<br>Order creation.<br>UI rendering.<br>Payment processing. | Wallet accounts.<br>Wallet address mapping.<br>Encrypted key material or equivalent wallet control data. |
| **Minting Worker** | Consuming order-paid events.<br>Creating wallet linkage if needed.<br>Triggering mint operations.<br>Updating mint-related status back to the system. | User authentication.<br>Payment verification.<br>Event inventory management. | Mint jobs.<br>Order-to-ticket-to-token mapping.<br>Minting status.<br>Transaction metadata. |
| **Resale** | Controlled secondary listing flow.<br>Price-cap-aware resale execution.<br>Ownership transition coordination between business state and on-chain state.<br>Internal resale state synchronization. | Primary payment flow.<br>Event creation.<br>Authentication. | Resale listings.<br>Seller-buyer resale state.<br>Ownership transition references.<br>Resale-related transaction metadata. |
| **Check-in** | Ticket validation at entry.<br>Dynamic QR and TOTP verification.<br>Check-in status update.<br>Entry log recording. | Order creation.<br>Payment processing.<br>Blockchain contract deployment.<br>AI recommendation. | Check-in logs.<br>Ticket validation status.<br>Entry scan results. |
| **AI** | Chatbot interaction.<br>Event-related assistance.<br>Recommendation logic.<br>RAG or knowledge-refresh support where applicable. | Core transactional integrity.<br>Payment verification.<br>Blockchain ownership logic.<br>Check-in enforcement. | User preference signals.<br>Event-facing content.<br>FAQ and policy content.<br>Recommendation inputs. |

---

## 3. Frontend Structure

The recommended frontend structure is a **single frontend repository** (`EvoTicket_FE`) with three main functional zones instead of splitting the frontend into multiple repositories. This is the most practical and maintainable approach for the current team size, project timeline, and integration needs.

### Frontend zones

#### Buyer
Main purpose:
- Browse events
- View event details
- Select tickets or seats
- Checkout and payment flow
- View owned tickets
- View on-chain ticket proof
- Access AI chatbot and recommendation features
- Access resale-related buyer flows

Suggested main routes / zones:
- `/`
- `/events`
- `/events/[id]`
- `/checkout`
- `/payment-result`
- `/my-tickets`
- `/tickets/[id]`
- `/marketplace`
- `/chat`

---

#### Organizer
Main purpose:
- Create and manage events
- Monitor ticket sales
- View organizer-level dashboard data
- Access simplified payout-related views

Suggested main routes / zones:
- `/organizer`
- `/organizer/events`
- `/organizer/events/create`
- `/organizer/dashboard`
- `/organizer/payout`

---

#### Checker
Main purpose:
- Scan ticket QR codes
- Validate check-in results
- Handle success/failure/used ticket states
- Operate with minimal UI complexity

Suggested main routes / zones:
- `/checker`
- `/checker/scan`
- `/checker/result`

---

### Frontend repository strategy
The frontend is currently organized as **one repository with shared UI foundations**, which is the recommended structure for this project because it:
- reduces duplicated configuration
- simplifies shared component reuse
- keeps design token usage consistent
- makes buyer, organizer, and checker flows easier to integrate and maintain

---

## 4. Blockchain Baseline

The current blockchain baseline for EvoTicket is defined as follows:

### Chosen stack
- **Development framework:** Hardhat
- **Test network:** Polygon Amoy
- **Token standard:** ERC-1155

### Core contracts
- `EvoTicket1155`
- `EvoMarketplace`

### Rationale
- **Hardhat** is suitable for smart contract development, testing, scripting, and deployment.
- **Polygon Amoy** is a practical testnet baseline for EVM-compatible deployment and demo integration.
- **ERC-1155** is more suitable than ERC-721 for ticketing scenarios with multiple ticket classes and efficient contract-level management.
- `EvoTicket1155` is used as the ticket ownership layer.
- `EvoMarketplace` is used as the controlled resale layer.

### Custodial ownership decision
EvoTicket uses a **custodial wallet model**. Users interact with the system through standard Web2 UX, while blockchain operations are managed by the system underneath.

### Withdrawal policy
NFT withdrawal to an external user-controlled wallet is **not allowed** in the baseline architecture.

This decision is intentional in order to:
- preserve controlled ownership flow
- reduce uncontrolled speculative transfer
- maintain enforceable resale constraints within the system boundary

---

## 5. Payment Baseline

Based on the current backend implementation, the payment layer already includes provider-oriented integration structure.

### Recommended primary provider for demo
- **PayOS** should be treated as the primary payment provider for the demo baseline.
- `SePay` may remain as a secondary or support implementation, but the main demo flow should be standardized around a single primary provider.

### Standard payment flow
1. Buyer creates an order from the frontend.
2. The order service persists the order and prepares business data.
3. The payment service generates a payment link through the selected provider.
4. The buyer completes payment externally.
5. The payment provider sends a callback/webhook to the payment service.
6. The payment service verifies the callback.
7. The payment-success result must lead to order-state closure in the business flow.
8. The system then prepares downstream hybrid actions such as minting trigger through event flow.

### Responsibility for closing the payment → order loop
The **Payment-Service** is responsible for handling provider integration and callback verification, while the business flow must be closed in coordination with the order layer.

### Current architectural note
The exact final implementation detail of whether the payment service directly updates order status or triggers an internal business update flow must remain consistent with the hybrid event-driven architecture. In the current baseline, the system should move toward:

- verified payment callback
- order status update
- event emission for downstream minting flow

---

## 6. Environments

### Local
**Purpose**
- Development
- Service-level debugging
- Integration testing between services
- Frontend-backend coordination during implementation

**Primary users**
- All team members

---

### VPS Demo / Staging
**Purpose**
- Public or semi-public demonstration
- Cross-service integration verification
- Deployment validation before final presentation
- Demo rehearsal and environment-level testing

**Primary owner**
- Nguyễn Tuấn Phong for backend deployment and service setup

**Coordination**
- Trần Thanh Phong for frontend and blockchain-related integration validation
- Hoàng Phúc for demo verification, flow validation, and presentation readiness

---

### Current infrastructure note
There is currently no separate infrastructure repository. Deployment-related setup is maintained through:
- service repositories where needed
- documentation notes
- direct VPS configuration and environment management

---

## 7. Working Rules and Definition of Done

### Definition of Done
A task is considered done only when:
- the implementation is completed or the required decision is finalized
- the output is available in the agreed place (code, documentation, sheet, Figma, or demo proof)
- the relevant owner has verified the result
- the task no longer blocks dependent tasks
- the task board status is updated accordingly

### Main owner and supporting members
- Each task must have **one main owner**
- Supporting members are expected to collaborate when the task depends on their domain
- The main owner is responsible for:
    - pushing the task forward
    - clarifying blockers
    - reporting concrete outputs
- Supporting members are responsible for:
    - reviewing relevant outputs
    - responding in time when their input is needed

### Task board update rule
- The official task board must be kept up to date
- Status should be updated whenever a task meaningfully changes state
- Blocked tasks must include a short blocker note
- Tasks should not remain ambiguous in status for long periods

### WBS update rule
- WBS may be adjusted when implementation reality differs from the original plan
- Any major WBS adjustment should preserve traceability to the original project goals
- Scope changes must be reflected in both task planning and documentation

### Scope freeze rule
- Core flow and baseline architecture should be frozen as early as possible
- New ideas should not override critical-path tasks unless the team explicitly agrees
- Optional features must not delay mandatory deliverables