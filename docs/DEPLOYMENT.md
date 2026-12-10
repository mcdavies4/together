# Deployment checklist

## Supabase
1. Create a project in the UK region if available and appropriate for your data-residency requirements.
2. Copy the project URL and publishable/anon key.
3. Run the initial SQL migration in the SQL Editor, or apply it with the Supabase CLI.
4. Enable email/password authentication.
5. Configure SMTP and email verification templates.
6. Set local and production redirect URLs.
7. Confirm RLS policies with at least two test users before launch.

## GitHub
Create an empty repository, then from the project root:

```bash
git init
git add .
git commit -m "Build Together v1.0 foundation"
git branch -M main
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/together.git
git push -u origin main
```

## Vercel
1. Import the GitHub repository.
2. Framework preset: Next.js.
3. Add environment variables from `.env.example`.
4. Deploy.
5. Add the final production domain to Supabase Auth redirect URLs.

## Before real payments
- Obtain written provider approval for the exact organiser and merchant flows.
- Obtain UK payments-regulatory legal advice.
- Complete provider KYC and account capability checks.
- Implement provider-hosted checkout and connected-account onboarding.
- Implement signed webhook verification, event deduplication and reconciliation.
- Test payment failures, refunds, disputes, payout failures and account restrictions.
- Keep `PAYMENTS_ENABLED=false` until all of the above is signed off.
