<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
SPDX-License-Identifier: Apache-2.0
-->

# Real8:App - Business Requirements & Functionality

> Audience: product owners and business analysts. See [architecture](README.md)
> and [detailed design](DESIGN.md).

## 1. Business Purpose

Real8:App gives a user one place to read the real estate data the vertical
owns: search listings across registered boards, appraise a property, review
floorplans and places, and manage the personal workspace.

## 2. Business Capabilities

| Capability | Business rule |
|---|---|
| Listing search | Search by address fragment across every registered board |
| Appraisal view | Read recorded appraisals with their accuracy tier |
| Floorplan review | Read floorplan designs |
| Place review | Read the geocoded place index |
| Personal workspace | Read the person record and workspace summary |

## 3. Business Events

The app emits no event of its own; every mutation rides the owning service's
event.

## 4. Target-User Roles & Use Cases

| Role | Use case |
|---|---|
| Buyer or seller | Views a listing, reviews a floorplan, checks an estimate |
| Real estate agent | Searches listings, appraises a property, reviews places |
| Analyst | Reads the place index and the board registry |

## 5. KPIs / Success Criteria

- A listing read shows the matching normalized record.
- An appraisal shows the accuracy tier that matched.
- A refused scope shows a readable refusal, never a silent failure.

## 6. Dependencies

| Dependency | Purpose |
|---|---|
| Sentin8:Auth | User sign-in |
| Sentin8:BFF | Session custody, tenant resolution, proxy |
| Shield | Authorization decisions |

## 7. Open Questions

- Whether search grows a full filter builder.
- Whether floorplan detection runs in the service or the app.
