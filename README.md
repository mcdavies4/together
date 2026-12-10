# Together — UK group funding platform

Together helps people organise group occasions, invite participants and coordinate contributions. This repository is the first deployable product foundation: Next.js 15, React 19, Supabase Auth/Postgres and a responsive mobile-first interface.

**Payments are deliberately disabled by default.** The product includes payment-domain scaffolding and deployment notes, but does not collect, hold, route or pay out real money. Before enabling any live payment flow, obtain written approval from the chosen payment provider and UK payments-regulatory advice for both organiser and merchant destinations.

## Included in this release

- Public landing page and responsive design system.
- Email/password registration and login through Supabase Auth.
- Authenticated dashboard.
- Create and view groups.
- Create and view occasions (equal, suggested or flexible contribution modes).
- Invite registered users by email address (membership invitations are stored in-app; email delivery is not yet wired).
- Contribution pledges and progress summaries (pledges are not payments; no real payment collection).
- In-app invitation and acceptance for registered group and occasion members.
- Supabase migration with core tables, indexes, RLS and profile trigger.
- Admin role foundation (`profiles.is_admin`, set manually by a trusted database operator).
- Health endpoint and deployment documentation.

## Requirements

- Node.js 20.9+ (Node 22 recommended)
- npm
- Supabase project
- Vercel account for hosted deployment

## Local setup

1. Copy `.env.example` to `.env.local`.
2. Create a Supabase project and copy its Project URL and publishable/anon key into `.env.local`.
3. In Supabase SQL Editor, run `supabase/migrations/202612100001_initial_schema.sql`.
4. In Supabase Authentication → URL Configuration, set Site URL to your local URL during development and add `http://localhost:3000/auth/callback` to Redirect URLs.
5. Install and run:

```bash
npm install
npm run dev
```

Open http://localhost:3000.

## Supabase notes

- Enable email/password authentication.
- For production, configure an email provider and custom SMTP so verification emails are delivered reliably.
- Never expose `SUPABASE_SERVICE_ROLE_KEY` to client-side code.
- RLS is enabled on all application tables in the initial migration.
- The current product requires accounts for both organisers and contributors. Invitation links do not bypass authentication.
- The initial release supports GBP only.

## Deploy to GitHub and Vercel

1. Create a new GitHub repository named `together` (or your preferred name).
2. From this folder run:

```bash
git init
git add .
git commit -m "Build Together v1.0 foundation"
git branch -M main
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/together.git
git push -u origin main
```

3. In Vercel, choose **Add New → Project**, import the GitHub repository and keep the detected Next.js settings.
4. Add the variables from `.env.example` in Vercel Project Settings → Environment Variables. Add production Supabase values and set `NEXT_PUBLIC_APP_URL` to your Vercel domain.
5. Deploy.
6. In Supabase Authentication → URL Configuration, set the production Site URL and add `https://YOUR_DOMAIN/auth/callback` to Redirect URLs.

## Environment variables

| Variable | Required | Notes |
|---|---|---|
| `NEXT_PUBLIC_APP_URL` | Yes | Local or deployed base URL |
| `NEXT_PUBLIC_SUPABASE_URL` | Yes | Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Yes | Publishable/anon key |
| `SUPABASE_SERVICE_ROLE_KEY` | No | Reserved for trusted server-only jobs; not used by browser code |
| `PAYMENTS_ENABLED` | No | Must remain `false` until approved live integration |
| `STRIPE_SECRET_KEY` | No | Not used in this release |
| `STRIPE_WEBHOOK_SECRET` | No | Not used in this release |
| `NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY` | No | Not used in this release |
| `RESEND_API_KEY` | No | Email delivery integration is a later milestone |

## Payment and compliance boundary

The database stores contributions as coordination records, not proof that money has moved. Do not manually mark a record paid to imply a real settlement. Do not create a Together-controlled pooled bank balance or a withdrawable internal wallet. A future provider integration must be approved for the precise group-collection and merchant-payment funds flows, implement signed webhooks and idempotency, and reconcile provider records against Together records.

See `docs/PRODUCT_SCOPE.md` for the exact v1.0 scope and deliberately disabled capabilities.

## Current limitations / next build milestones

- Payment provider onboarding and checkout are not active.
- Email invitations and transactional notifications are not connected.
- Merchant onboarding and merchant settlement are not active.
- Recurring direct-debit/card mandates are not active.
- Admin UI and dispute operations need a dedicated follow-up milestone.
- Add automated tests and production security review before public launch.

## License

Proprietary project scaffold. Add your chosen commercial licence before public distribution.
