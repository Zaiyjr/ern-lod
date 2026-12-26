# GoGoDriving Glossary

Canonical domain language for the GoGoDriving ride-hailing passenger app.

## Core Actors

- **Rider**: A passenger who requests, tracks, pays for, and reviews a trip.
- **Driver**: A verified operator who accepts a Ride, navigates to the Pickup, completes the trip to the Destination, and receives payment directly.
- **Trusted Contact**: A person chosen by the Rider to receive live trip details during an active Ride or emergency.

## Trip Concepts

- **Ride**: A single point-to-point transport request from a Pickup to a Destination under a chosen Ride Category.
- **Pickup**: The location where the Driver meets the Rider.
- **Destination**: The location where the Ride ends.
- **Ride Category**: The service tier selected by the Rider (`Ride`, `XL`, or `Share`), each with a seat capacity, base fare, and per-kilometer rate.
- **Upfront Fixed Fare**: The locked price in Lao kip (`₭`) computed from base fare and road distance before confirmation, so both Rider and Driver agree on the total in advance.
- **Direct Driver Payment**: Settlement of the Upfront Fixed Fare directly between Rider and Driver at the end of the Ride using cash or the Driver's QR code (such as BCEL OnePay), without in-app payment processing.
- **Trip History Entry**: An immutable record of a completed or cancelled Ride, including route, Driver details, locked fare, payment method note, and optional Rider rating and feedback tags.

## Lifecycle & Recovery States

- **Matching**: The interval after a Rider confirms a Ride while nearby Drivers are invited to accept.
- **No Driver Found**: A recoverable outcome when Matching ends without an accepting Driver, allowing the Rider to retry the same request or return Home.
- **Driver Cancelled**: A recoverable outcome when an assigned Driver cancels before reaching the Pickup, allowing the Rider to search for another Driver or return Home.
