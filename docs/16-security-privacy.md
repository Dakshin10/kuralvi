# 16 — Security, Privacy & Compliance

## 1. Threat model (top risks first)

| # | Threat | Impact | Control |
|---|---|---|---|
| 1 | **Leader inflates/deflates units or deductions** to capture money | Member loss, trust collapse | Member sees & hears her own line; dispute window; **second approver ≠ leader**; member ack quorum; append-only hash-chained audit; deductions only of allowed types with approval id |
| 2 | **Impersonation on shared phone** (someone reports or agrees for another) | False records | Per-profile PIN (argon2id); PIN re-prompt on approvals/disputes; assisted entries labelled with operator + consent |
| 3 | **LLM hallucinates a number / prompt injection** | Wrong order/pay | LLM output schema-validated; numbers must appear in transcript; LLM has no money tools; read-back mandatory |
| 4 | Fake progress claims | Overpayment | Pace anomaly flag (> 2× member's usual or > capacity); leader QC on acceptance; roadmap photo proof |
| 5 | Stolen/lost phone | Data exposure | Encrypted local DB (SQLCipher) keyed via Android Keystore; remote sign-out of device; short JWT TTL |
| 6 | API abuse / scraping | Data leak, cost | JWT scoped to `group_id`; RBAC; rate limits; AI budget caps |
| 7 | Bank/UPI detail tampering | Diverted payout | Prototype stores no real VPA; roadmap: change of payout handle requires member PIN + leader approval + 24 h cool-off |
| 8 | Insider at server | Bulk data exposure | Least-privilege DB roles; audit table no UPDATE/DELETE grant; encrypted backups |

## 2. Authentication & authorisation
- **Device login:** phone + OTP (**simulated** in prototype) → access JWT (30 min) + refresh (30 days, device-bound, rotation).
- **Profile unlock:** local PIN per profile; server trusts device-signed profile claims only for ops of that profile and role.
- **RBAC:**

| Action | Member | Approver | Leader | Operator |
|---|---|---|---|---|
| Report own progress | ✓ | ✓ | ✓ | on behalf + consent |
| See own earnings | ✓ | ✓ | ✓ | — |
| See all members' earnings | — | ✓ | ✓ | — |
| Create order / allocation / reassignment | — | — | ✓ | — |
| Publish ledger, resolve dispute | — | — | ✓ | — |
| Raise dispute / ack payout | ✓ | ✓ | ✓ | — |
| Approve payout | — | ✓ (2nd) | ✓ (1st) | — |
| Release payout | — | — | ✓ (server checks quorum) | — |

## 3. Privacy (DPDP Act 2023 alignment)
- **Consent:** purpose-specific (`core_records`, `cloud_ai`, `share_with_lender`), captured in Tamil by voice or tap, stored with method + timestamp + transcript hash; revocable in Settings.
- **Minimisation:** no Aadhaar, no bank account numbers, no health details (availability reasons are codes), no raw audio retained by default.
- **Purpose limitation:** data used only for the group's orders/payouts; no sharing with buyers/lenders without separate consent (roadmap).
- **Rights:** view (member sees own data), correction (dispute), erasure (PII nulled; financial lines pseudonymised for group accounting).
- **Grievance contact** shown in Settings.
- **Data residency:** host in an Indian region; MeitY-empanelled cloud when working with government partners.
- **Cloud AI:** only transcript text (not audio) sent when possible; providers chosen with no-training/zero-retention options where available; call metadata logged, content not retained > 90 days.

## 4. Data protection
- In transit: TLS 1.2+ everywhere; certificate pinning in app (release build).
- At rest: SQLCipher on device; Postgres disk encryption + encrypted backups.
- Secrets: env vars / platform secret store; never in the APK (cloud AI keys stay server-side; app calls our server).
- Logs: no PII in logs (member ids only); transcripts excluded from logs.

## 5. Payments boundary (UPI handoff)
- Kuralvi **never holds or moves funds**. The leader pays from **her own UPI app**: the Android app fires a standard UPI intent (`upi://pay?pa&pn&am&cu=INR&tn`), the website shows the same URI as a QR to scan.
- Kuralvi only **records** the payment (amount, method, txn ref/UTR if available) after the human confirms; the intent response (if the UPI app returns one) is stored as evidence, not trusted blindly.
- Some UPI apps restrict intent payments to personal (non-merchant) VPAs or cap amounts. **Test on GPay/PhonePe/Paytm during build**; fallback = QR scan or "mark as paid + enter UTR". If neither works on demo day, use the labelled **Simulated** method.
- Member confirms receipt ("Not received?" → dispute). Member UPI ID changes require member PIN + leader approval + 24 h cool-off and are logged.
- No bank account numbers stored; UPI IDs shown masked except to leader/approver.
- Real automation later: an RBI-licensed payment aggregator payout API with maker-checker.

## 6. Mocks disclosure (must appear in README, Settings → Disclosures, and pitch)

| Integration | Prototype status |
|---|---|
| OTP SMS | Simulated (fixed demo code) |
| UPI payouts | **Real handoff to the leader's UPI app** (intent/QR); Kuralvi records only. "Simulated" method available for demo if intents are blocked |
| WhatsApp / SMS notifications | Sandbox / simulated (in-app notifications are real) |
| Groq cloud LLM + Whisper STT | Real (free tier) when online + consented; disabled otherwise |
| LokOS records (My Records) | Mock / roadmap |
| ONDC / GeM / eSARAS | Roadmap only |

## 7. Security tests (in `18`)
RBAC matrix tests per endpoint; member cannot read another's ledger lines (403); replayed op = duplicate; release without quorum = 409; PIN brute force lockout; LLM extraction rejects numbers not present in transcript.
