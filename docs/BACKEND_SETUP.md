# Backend staging setup

This migration is an implementation starting point, not a deployed database. It deliberately has no sample medical inventory and checkout is disabled by default.

1. Create a dedicated Supabase staging project. Apply supabase/migrations/202612080001_core.sql via the Supabase CLI or SQL editor. Never put a service-role key in Flutter or GitHub.
2. Configure email confirmation, allowed redirect URLs, SMTP and rate limits in Auth. Use the public publishable key in the client. Staff/admin API and privileged workflows must be developed and tested separately.
3. Add verified products and pricing in minor currency units (100 per YER in this schema; confirm local pricing convention). Keep prescription medicines blocked from ordering until a licensed review and dispensing workflow is implemented. No automatic substitutions.
4. Enable checkout only after stock, delivery fees, cash-on-delivery operations, address validation and staff order management are verified. Current migration atomically locks stock, snapshots prices and deduplicates retries by user/request ID. It does not implement cancellation/restocking, payment settlement, delivery zoning or staff tools.
5. Test with two independent authenticated accounts: cross-account profile/address/order/file reads denied; direct order writes and approval denied; invalid/duplicate quantities and inactive/Rx products denied; concurrent order cannot oversell; repeated request ID returns same order; private upload rejects another user's folder. Test storage retention and clinical review before enabling real uploads.
6. Live mode now has a separate authenticated email-OTP entry, real catalog, pickup cash checkout (including server price confirmation) and user order history. Other demo screens remain isolated from live mode. Secure prescription upload UI, staff administration, delivery, electronic payment, notifications, secure session persistence review, durable pending order request IDs and real device tests remain release blockers. Do not use with actual customer data until reviewed. Configure Supabase Auth email templates to include {{ .Token }} (not only a magic link), SMTP and rate limits. Run staging with the following arguments; no real keys are committed.

    flutter run --dart-define=AL_OLA_LIVE=true --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLIC_KEY

A release build without live configuration displays a service-not-configured screen, never the demo. The staging UI deliberately does not expose unavailable services. The SDK lockfile must be regenerated and committed after successful dependency resolution.

Official references: https://supabase.com/docs/guides/database/postgres/row-level-security and https://supabase.com/docs/guides/storage/security/access-control.
