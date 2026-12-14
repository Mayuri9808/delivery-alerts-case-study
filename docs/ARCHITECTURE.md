# Delivery-delay notifications: architecture (Day 7)

*Fictional marketplace "Marketly". Design exercise, not a built system.*

**Goal:** when a shipment is likely to arrive later than the date we promised, tell the customer early with the new date, so they do not have to ask "where is my order?" and are less likely to leave a bad review.

![Architecture](architecture.png)

## How an event flows
1. The carrier sends a signed webhook (an HTTPS POST) when something changes: scan, ETA change, delivered.
2. The ingestion API checks the signature, puts the event on a queue and returns 200 quickly. Heavy work never happens inside the request.
3. The event processor reads the queue and saves the event in the event store. If this event_id was already stored, it stops (idempotency).
4. The lateness evaluator compares the new ETA with the promised date. If the delay crosses the threshold, it asks the notification service to send a message.
5. The notification service checks consent and preferences, then sends email, SMS or push through a provider. Provider errors are retried with backoff. Delivery receipts are stored.
6. Events that keep failing go to a dead-letter queue for a person to inspect. Metrics feed the SLO dashboards.

## Event schema (v1.0)
See `api/sample_event.json`.

| Field | Meaning |
|---|---|
| schema_version | Lets consumers handle future changes safely |
| event_id | Unique ID from the source; the idempotency key |
| event_type | e.g. shipment.in_transit, shipment.eta_changed, shipment.delivered |
| occurred_at | When it happened at the carrier (UTC) |
| carrier, tracking_number | Who and which parcel |
| order_id, shipment_id | Our internal links |
| status | Current shipment status |
| eta.previous, eta.current, eta.reason_code | The change that may trigger a message |
| location | Last known place |

Notification dedupe key: `order_id + eta_version`, so the same delay is told to the customer once.

## Concepts used
- **Idempotency:** doing the same request twice has the same effect as doing it once. Needed because senders retry. Stripe-style APIs accept an Idempotency-Key header for this.
- **Webhook:** the other system calls you when something happens, instead of you asking repeatedly. Verify the signature, answer fast, process later.
- **At-least-once delivery:** webhook senders retry until they get a 2xx, so duplicates and out-of-order events are normal. Design for them.
- **Queue, retry with backoff, dead-letter queue:** a queue absorbs spikes; backoff avoids hammering a failing service; the dead-letter queue holds events that cannot be processed.
- **Event store:** the saved history of events, so you can audit, replay and debug.

## Postman call
`api/postman_collection.json`: import into Postman and click Send. It posts the sample event with an Idempotency-Key header to Postman Echo (a public mock that echoes your request). I could not run Postman from this workspace, so this is untested here. Send it twice and note that Echo does not dedupe; a real service must.

## Assumptions and limits
This is a design on paper. Thresholds, volumes and carrier behavior are assumptions to validate in a pilot.
