# 09 — Offline-First & Sync (Deep Dive)

## 1. Principles
1. **The phone never waits for the network** to accept a user action.
2. **Every change is an op** (command) with a globally unique `op_id`; ops are replayable and idempotent.
3. **Honest states.** We never say "sent" when it is only saved.
4. **Single writer per entity (MVP)** removes most conflicts by design.

## 2. The four visible states

| State | Meaning | Icon / label (ta / en) | Colour |
|---|---|---|---|
| Saved locally | Written to this phone's DB | 📱 "போனில் சேமிக்கப்பட்டது" / Saved on phone | grey |
| Queued | Waiting for network in sync queue | ⏳ "அனுப்ப காத்திருக்கிறது" / Waiting to send | amber |
| Synced | Server accepted (has `server_seq`) | ☁️✓ "சேமிக்கப்பட்டது" / Saved to group | green |
| Delivered | Reached the other person's phone (pull ack) | ✓✓ "அவர் போனில் சேர்ந்தது" / Reached her phone | green double |

"Delivered" applies to things addressed to a person (tasks, announcements, payout receipts) and is set when the recipient device's pull includes it and it acks.

## 3. Sync protocol

```mermaid
sequenceDiagram
    participant D as Device SyncWorker
    participant S as Server /v1/sync
    participant P as Postgres
    Note over D: trigger = connectivity change | app open | op written | every 15 min
    D->>D: pick ≤200 ops WHERE state IN (savedLocally, queued) ORDER BY created_at
    D->>S: POST /push {ops}
    loop each op (own transaction)
        S->>P: INSERT ops_applied(op_id) ON CONFLICT DO NOTHING
        alt duplicate
            S-->>D: duplicate (previous result)
        else base_version matches / commutative
            S->>P: apply change, version+1, server_seq
            S-->>D: applied(server_seq)
        else stale
            S-->>D: rejected(STALE_VERSION, current)
        end
    end
    D->>D: mark ops synced / rejected
    D->>S: GET /pull?cursor=last_seq
    S-->>D: changes since cursor
    D->>D: upsert entities (skip if local unsynced op on same entity → conflict handler)
    D->>S: ack delivered ids (for person-addressed items)
```

Backoff: 2 s, 4 s, 8 s … max 5 min, ± 20% jitter. Poison op (rejected 5× for non-stale reason) → `state=rejected`, shown in Sync Center (L14) for leader action; never silently dropped.

## 4. Conflict policy

| Entity | Writer | Policy |
|---|---|---|
| progress_entry | member / operator | **Append-only, commutative** — never conflicts. Corrections are new "adjustment" entries. |
| order, allocation, reassignment | leader | Optimistic version; if leader used two phones → reject later op, show diff, leader chooses |
| approval, dispute | the actor | Unique per (ledger, profile, role) → second identical op = duplicate |
| ledger | computed | Recomputed from inputs; never merged |
| member profile | leader | Last-writer-wins on non-financial fields (name spelling), version-checked on rate/role |

## 5. Ledger verification across sync
1. Device computes ledger → `device_result_hash = sha256(canonical_json(lines))`.
2. Server, after all order ops are applied, recomputes → `server_result_hash`.
3. Equal → `verified=true`. Not equal → `LEDGER_MISMATCH`, release blocked, both versions stored for review.
Common cause: a progress entry not yet synced from a member's phone → UI says "Waiting for 2 phones to sync before payout."

## 6. "Not everyone is online" scenarios

| Scenario | Behaviour |
|---|---|
| Leader offline, members online | Members' progress reaches server; leader sees it next sync; server-side monitor still raises delay alerts on web |
| Member offline for days | Her entries queue locally; forecast treats her as "no report" after 2 days and flags (not penalises) |
| Payout approval with offline members | Acks counted when they sync; quorum check is server-side at release time |
| Brand-new phone (lost device) | Leader re-adds member; history pulled from server; unsynced ops on the lost phone are lost → this risk is shown in onboarding ("Sync daily when you can") |
| JanAI Café | Café laptop acts as a high-connectivity sync point; members' phones can sync over café Wi-Fi |

## 7. Roadmap: device-to-device
Nearby sync (Bluetooth/Wi-Fi Direct) of op-logs between the leader's and members' phones during the weekly group meeting, so the leader's view is complete even with zero internet. Same op format; server later dedupes by `op_id`.

> The core tradeoff is: an op-log with idempotent apply and single-writer rules costs us extra schema and a conflict screen, but it lets every phone act independently for days without ever losing or double-counting a member's work.
