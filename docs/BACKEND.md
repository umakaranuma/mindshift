# MindShift backend: credentials, data and plans

## 1. Where the credentials live

| Secret | Where it goes | In the app? |
|---|---|---|
| Supabase **URL** + **anon key** | `env/supabase.json` (git-ignored) → `--dart-define-from-file` → `lib/core/env.dart` | Yes. Public by design; protected by row-level security |
| RevenueCat **public** Android SDK key | same file | Yes (public SDK key) |
| Supabase **service_role** key | Supabase dashboard / Edge Function runtime only | **Never** |
| Brevo SMTP / API key | Supabase → Auth → SMTP settings (or `supabase secrets set BREVO_API_KEY=…`) | **Never** |
| RevenueCat **webhook secret** | `supabase secrets set RC_WEBHOOK_SECRET=…` | **Never** |

Setup:

1. Copy `env/supabase.example.json` to `env/supabase.json` and fill the three values.
2. Run `flutter run --dart-define-from-file=env/supabase.json`.
3. Until the file exists the app stays fully local (`Env.hasSupabase == false`).

`env/*.json` is in `.gitignore`; only `*.example.json` is committed. Credentials are
never typed into the app, never logged and never stored in SharedPreferences.

## 2. What is stored in Supabase (metadata only)

Schema: `supabase/migrations/0001_init.sql`, with row-level security on every table.

| Table | Contents | Why |
|---|---|---|
| `profiles` | display name, focus areas, main drains, language, theme, baseline, currency, data price per GB, daily limit, bedtime | restore settings on a new phone |
| `resolutions` | title, icon, target, minutes, cadence, 30/90 days, distractor app ids, start date, archived | backup and multi-device |
| `check_ins` | resolution, day | streaks and milestones |
| `focus_sessions` | resolution, day, minutes | focus history |
| `daily_summary` | per **day totals** only: brain score, total/limited minutes, unlocks, scrolls, money saved, habits done/due | history on a new phone, circle progress |
| `subscriptions` | plan (free/pro), status, product, trial end, period end | plan state; written **only** by the RevenueCat webhook |
| `circles`, `circle_members`, `circle_progress` | group name, invite code, members, and shared completion %, streak, brain state | Accountability Circles (Pro) |

**Never uploaded:** per-app usage minutes, app names or lists of installed apps, scroll events,
notifications, anything typed or shown on screen. These stay in the on-device database
(BRD §7). Users can erase everything locally with "Erase all my data".

Server-side guards (so a modified app cannot cheat):
- Trigger `enforce_free_limit`: a Free account cannot have more than 3 active resolutions.
- `subscriptions` has no insert/update policy for users, so a plan can only change through the webhook.
- Circle data is visible only to members of that circle (`is_circle_member`).

## 3. Sign-in

Use Supabase Auth email OTP (`signInWithOtp`) with **Brevo as the custom SMTP provider**.
This gives a 6-digit code, expiry and rate limiting without custom OTP code. Guest data
(local database) is uploaded under the new `user_id` after the first successful verify.

## 4. Plans (Free vs Pro)

Single source of truth in the app: `lib/core/plans.dart` (limits, gated features and the
comparison rows shown on the Plans screen). `AppState.can(Feature)` is the one gate.

Billing flow when connected:
1. RevenueCat purchase → entitlement `pro` (7-day trial, monthly / yearly).
2. RevenueCat webhook → Edge Function → writes `subscriptions`.
3. App reads its own `subscriptions` row (and the RevenueCat SDK) → `isPro`.

Until then, "Pro preview (testing)" in You → Plan switches Pro on locally.
