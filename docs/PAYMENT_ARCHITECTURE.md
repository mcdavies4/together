# Together payment architecture (foundation)

## Product decisions
- UK launch, GBP only; 0% platform fee initially.
- Organisers must have Together accounts and complete provider recipient onboarding.
- Contributors may use guest checkout; a Together account is optional.
- Each occasion selects one settlement intent: `immediate` (recipient allocation as each payment succeeds) or `target` (provider-managed allocation with conditional release).
- Payments remain disabled until provider approval, UK regulatory review, sandbox testing and operational readiness.

## Money movement boundary
Together is not a wallet, payment institution, escrow agent or custodian. It stores coordination records and calls an approved provider. Customer money must never be paid into a Together-owned bank account or represented as an internally withdrawable balance.

The target route is conditional on the provider confirming it can contractually support the exact fund flow, safeguarding treatment, holding period, recipient model, refunds, disputes and payout trigger. Do not simulate holding by delaying transfers from a platform-owned balance without express provider and legal approval.

## Provider assessment
Mangopay is the first provider to assess because its marketplace wallet/pay-in/transfer/payout model may fit target-based contributions. Stripe Connect remains a candidate, particularly for direct recipient allocation. Neither is approved for Together until its compliance/commercial team confirms both flows in writing.

## Guest contributor design
- Create guest checkout only in trusted server-side code after validating that the occasion is published and accepting contributions.
- Collect only the name and email needed for receipts and transaction operations.
- Generate a cryptographically random guest access token and store only its SHA-256 hash.
- Never expose guest contribution rows through anonymous Supabase table access.
- Send receipts only after provider-confirmed payment.
- Rate-limit checkout creation and protect against enumeration and replay.
- Allow a guest to claim their contribution after account creation through verified email.

The schema adds guest identity fields but intentionally does not create public RLS policies or anonymous insert access. A future server-only endpoint must use a service-role client, strict validation, rate limiting and provider checkout session creation.

## Payment state model
A browser return URL is never proof of payment. Only authenticated provider webhooks or a server-side provider status query can mark a transaction succeeded. Verify webhook signatures, persist unique provider event IDs, process idempotently and reconcile amount, currency and recipient against the original transaction.

Suggested lifecycle:
- Contribution: pending -> processing -> succeeded | failed | refunded
- Payout: pending -> processing -> succeeded | failed | reversed
- Recipient onboarding: pending -> in_review -> verified | rejected | restricted

## Release controls
- Freeze payment mode and destination after the first successful payment.
- Target release requires a server-side check of verified net available balance and the approved release policy.
- Select and display deadline outcomes before the first payment: extend, partial release if provider-approved, or refund.
- Require organiser authentication and server-side eligibility checks; higher-risk releases should support a second review.
- Never release more than the provider-reported available funds.
- Record gross amount, fees, net amount, recipient, provider references and timestamps.

## Implementation stages
1. Foundation schema and organiser payment-mode selection (this branch).
2. Guest checkout identity and receipt claim flow.
3. Provider onboarding and sandbox adapter.
4. Immediate recipient allocation.
5. Provider-approved target accumulation and release.
6. Refunds, disputes, reconciliation, admin tooling and production readiness.

## Future environment configuration
Keep `PAYMENTS_ENABLED=false` until launch approval. Provider credentials must be server-only and must never use a `NEXT_PUBLIC_` prefix.
