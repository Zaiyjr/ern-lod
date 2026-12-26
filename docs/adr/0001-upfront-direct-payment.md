# ADR 0001: Upfront Fixed Fare and Direct Driver Payment

- **Status:** Accepted
- **Date:** 2026-12-26

## Context

GoGoDriving targets urban ride-hailing in Laos (initially Vientiane), where riders and drivers strongly prefer transparent prices before boarding and instant local settlement via cash or bank QR transfer (e.g., BCEL OnePay). Building card acquiring, wallets, or metered pricing in V1 would add regulatory, integration, and UX complexity while offering little user benefit over direct settlement.

## Decision

1. **Upfront Fixed Fare:** Compute the trip price in Lao kip (`₭`) from the selected Ride Category's base fare (covering the first 2 km) plus a per-kilometer rate based on real road distance, rounded to the nearest `1,000 ₭`. Lock this fare when the Rider confirms the request so both parties see the same total through completion and in the receipt. If road routing is unavailable, fall back to a haversine road estimate (`straight-line × 1.25`).
2. **Direct Driver Payment:** Remove the in-app payment method selector from V1 (`Account` and `Ride Selection`). Display a single clear expectation: **"Pay driver directly · Cash or QR"**, and record receipts as direct-to-driver settlement.

## Alternatives Considered

- **Metered / post-trip fare:** Rejected because riders want price certainty before booking and variable pricing increases disputes on arrival.
- **In-app payment selector (`Cash / BCEL OnePay / Card`):** Rejected for V1 because no payment gateway is integrated yet, so selectable methods created misleading UI and unnecessary taps.
- **Cash-only messaging:** Rejected because QR transfers are already ubiquitous in Laos and riders routinely pay drivers via QR.

## Consequences

- **Positive:** Cleaner UI with zero dead controls, faster booking confirmation, fewer fare disputes, and no payment-gateway dependency for V1 launch.
- **Negative / Trade-offs:** GoGoDriving cannot automatically charge cancellation fees or deduct commissions in-app during V1; if in-app wallet or card payments are introduced in a later release, a dedicated payment domain and gateway ADR will be required.
