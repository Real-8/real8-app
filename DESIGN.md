<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
SPDX-License-Identifier: Apache-2.0
-->

# Real8:App - Detailed Design Document

Overview-level material lives in `README.md`; the business view lives in
`BUSINESS.md`.

## 1. Scope & Context

**What the app owns:** the product presentation layer; the `Real8AppContext`
state holder; the per-service BFF clients; the hash-router shell and sidebar;
the pages (profile, listings, appraisal, floorplans, places, agents, offices,
boards); the shared `JsonList` widget; the app listing
(`service-registration.json`).

**What the app does NOT own (delegates):** identity (Sentin8:Auth); session
custody, tenant resolution and CSRF (Sentin8:BFF); board metadata
(Real8:MLS); listings (Real8:Listings); appraisals (Real8:Valuation);
floorplans (Real8:Floorplan); places (Real8:Geo); authorization decisions
(Shield inside each service).

```mermaid
graph TD
    U[User browser] --> A[Real8:App]
    A -->|session cookie + CSRF| BFF[Sentin8:BFF]
    BFF -->|SDUI + reads| SVC[real8 services]
```

## 2. Runtime Architecture

```mermaid
graph TD
    subgraph App[App process (web build)]
        MAIN[main.dart: bootstrap + theme] --> CTX[Real8AppContext: runtime context + auth + clients]
        CTX --> AUTH[BffAuthProvider: user session]
        CTX --> SVC[Real8Services: BffApiClient per service]
        SHELL[Real8AppShell: hash router + sidebar] --> BRAND[SidebarBrand]
        SHELL --> MENU[UserMenu]
        SHELL --> PAGES[pages: profile, listings, appraisal, floorplans, places, agents, offices, boards]
        PAGES --> SVC
    end
```

**Bootstrap.** `main.dart` calls `fetchRuntimeContext` against the app's own
origin so the TLS proxy injects the instance hostname. A failure renders an
explicit bootstrap error page (fail closed).

**Session.** `Real8AppContext` builds a `BffAuthProvider` for the instance
BFF and calls `init()` to read the existing BFF session. A signed-out user
sees a sign-in page; a signed-in user sees the shell.

**Service clients.** Six `BffApiClient` instances, one per Real8 service
subdomain, carry the CSRF token and correlation id and target
`{bff}/proxy/{service}/...`.

**Pages.** Each page loads its read endpoint on open and renders the JSON array
through `JsonList`. A failure shows the service message rather than a blank
panel.

**One shell, one route.** The shell reads `location.hash` and listens to
`hashchange`; every hash route is rendered by the shell itself. The `MaterialApp`
carries an `onGenerateRoute` that renders `_home()` and keeps the route
`settings`, so a browser route change (deep link, back/forward, address-bar edit)
never pushes a second page and Flutter never asks for a missing route handler
(the Flutter 3.50 Router would null-check a missing handler and throw). A route
with no name makes Flutter report `/` back to the engine and reset the address
bar, which is why the settings ride the route.

## 3. Data Model

The app holds no persistent data. Its in-memory state is:

| State | Contents |
|---|---|
| `AppRuntimeContext` | tenant org, environment, auth domain, BFF domain, branding, theme mode |
| `AuthState` | loaded flag, signed-in user, scopes, CSRF token |
| `Real8Services` | the six BFF clients and their base URL |
| page rows | the loaded JSON arrays of the current page |

No token, secret or key material is stored.

## 4. API Surface

| Call | Service | Request |
|---|---|---|
| Profile | accounts | `GET /v1/persons`, `GET /v1/persons/{id}` |
| Listings | listings | `GET /v1/listings`, `GET /v1/listings/search` |
| Appraisal | valuation | `GET /v1/appraisals` |
| Floorplans | floorplan | `GET /v1/designs` |
| Places | geo | `GET /v1/places` |
| Agents, offices | listings | `GET /v1/agents`, `GET /v1/offices` |
| Boards | mls | `GET /v1/boards` |

## 5. Cross-Cutting Concerns

### Authentication and authorization

The app authenticates only through the BFF session. Each service runs Shield
step 5 from live-resolved roles and the app renders the outcome.

### Tenant resolution and branding

The tenant is resolved by the BFF from the request hostname; branding comes
from the runtime context.

### Idempotency and failure handling

Reads are safe to repeat. A mutation carries the session CSRF token; a failure
is rendered with the service message and never retried silently.

## 6. Failure Modes & Recovery

- **Bootstrap failure.** An explicit error page shows the failure.
- **Signed-out session.** The sign-in page is shown.
- **Refused scope.** The page shows the service refusal.
- **Service unavailable.** The page shows the error; the user can retry.

## 7. Concurrency & Performance Model

The app is a stateless browser client: each page loads its own data on open,
with no background polling.

## 8. Invariants, Insecure-Defaults Rejected, Unsafe Rationale

- No token, secret or private key is stored, read or logged by the app.
- Every call rides the BFF proxy; the browser never reaches a service host.
- Every mutation carries the session CSRF token.
- A failed bootstrap fails closed.

## 9. Testing Strategy

- `make lint` runs the analyzer over the app.
- `make test` runs the widget tests (`JsonList` renders its rows and empty
  state under the shared theme).
- `make build` produces `build/web`, which the app listing points at.

## 10. Open Questions

- Whether a full filter builder replaces the address search box.
- Whether floorplan detection runs in the service or the app.
