# Together v1.0 product scope

## Included
- UK-first, GBP-only responsive web app.
- Mandatory accounts for organisers and contributors.
- Email/password sign-up, verification callback and login.
- Personal dashboard.
- Groups, active membership and email-based in-app invitations to registered users.
- One-off occasions with target amount, category, deadline and contribution style.
- Occasion invitations and acceptance.
- Contribution pledges recorded as `pending` (not payments).
- Group and occasion membership history.
- Supabase RLS and a basic admin flag foundation.

## Not enabled in v1.0
- Real card or wallet payment collection.
- Organiser payouts or merchant settlements.
- Merchant self-service onboarding.
- Refund execution or dispute management.
- Recurring payment mandates.
- Automated email / WhatsApp notifications.
- Public merchant marketplace.
- Native mobile apps.

## Payment activation gate
The payment API intentionally returns HTTP 503 and the Stripe webhook route returns HTTP 501. These are deliberate safety gates, not unfinished live payment code. Before implementation, obtain written provider approval for the exact organiser and merchant flows and a UK regulatory assessment. The next payment milestone should use a provider sandbox first, with signed webhook verification, idempotency, refunds, dispute handling and reconciliation.
