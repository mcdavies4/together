# Together product scope

## Included
- UK-first, GBP-only responsive web app.
- Mandatory accounts for organisers; contributors may use guest checkout once provider integration is approved.
- Email/password sign-up, verification callback and login.
- Personal dashboard, groups, active membership and in-app invitations.
- One-off occasions with target amount, category, deadline and contribution style.
- Organiser-selected payment intent: pay as you go or build towards a target (intent only in this release).
- Contribution pledges recorded as pending (not payments).
- Supabase RLS and basic admin role foundation.

## Not enabled
- Real card or wallet payment collection.
- Organiser payouts or merchant settlements.
- Guest payment checkout or guest receipts.
- Merchant self-service onboarding.
- Refund execution or dispute management.
- Recurring payment mandates.
- Automated email / WhatsApp notifications.
- Public merchant marketplace or native mobile apps.

## Payment activation gate
Payment endpoints remain deliberately disabled. The payment foundation migration stores organiser payment intent and prepares guest-contributor metadata, but does not create anonymous database write access or enable payment processing. Before live funds movement, obtain written provider approval for the exact organiser and merchant flows and a UK regulatory assessment. Use a provider sandbox first, with signed webhook verification, idempotency, refunds, dispute handling and reconciliation.
