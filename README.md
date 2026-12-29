<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
SPDX-License-Identifier: Apache-2.0
-->

# Real8:App - the real estate intelligence app

> Sentin8:App application. It uses the shared Sentin8 Flutter package
> (`sentin8/sentin8-flutter`) as a path dependency. For wire-level detail read
> `DESIGN.md`; for the business view read `BUSINESS.md`.

## 1. Summary

Real8:App is the product app of the Real8 vertical. It reads the Real8
services through Sentin8:BFF: search listings across registered boards, appraise
a property, review floorplans and places, read agents and offices, and manage
the personal workspace. Every call goes through the BFF proxy.

## 2. Motivation

Buyers, sellers and agents need one place to read the normalized real estate
data the vertical owns, without reaching a service host directly or holding a
token.

## 3. Architecture & High-Level Design

```mermaid
graph TD
    U[User browser] --> A[Real8:App]
    A -->|session cookie + CSRF| BFF[Sentin8:BFF]
    BFF -->|/proxy/real8-accounts/*| ACC[Real8:Accounts]
    BFF -->|/proxy/real8-listings/*| LST[Real8:Listings]
    BFF -->|/proxy/real8-valuation/*| VAL[Real8:Valuation]
    BFF -->|/proxy/real8-floorplan/*| FLP[Real8:Floorplan]
    BFF -->|/proxy/real8-geo/*| GEO[Real8:Geo]
    BFF -->|/proxy/real8-mls/*| MLS[Real8:MLS]
```

## 4. Key Traits and Data Structures

- `Real8AppContext` - the runtime context, BFF auth provider and per-service
  clients.
- `Real8Services` - one `BffApiClient` per service proxy subdomain.
- `JsonList` - the shared list widget that renders a JSON array of object rows.
- `_Real8Nav` - the sidebar page tree.

## 5. Rationale, Trade-offs, and Alternatives

- **BFF proxy only.** The browser never reaches a service host directly.
- **Thin pages over the read endpoints.** Each page loads a JSON array and
  renders it; the service owns the shape.
- **Shared Flutter SDK.** Bootstrap, auth, theme and the BFF client come from
  `sentin8/sentin8-flutter`.

## 6. Internal Implementation & Invariants

- No token, secret or private key is stored, read or logged by the app.
- Every mutation carries the session CSRF token.
- A failed bootstrap fails closed.

## 7. Unresolved Questions / Future Designs

- Whether the search page grows a full filter builder.
- Whether floorplan detection runs in the app or in the service.

## Full documentation

See [architecture](README.md), [detailed design](DESIGN.md), [business
requirements](BUSINESS.md) and the [security model](SECURITY.md).
