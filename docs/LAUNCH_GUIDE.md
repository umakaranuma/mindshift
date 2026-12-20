# MindShift: from this project to Google Play, RevenueCat and Supabase

Do the steps **in this order**. Several of them wait on the previous one (Play needs a build,
RevenueCat needs Play, the webhook needs Supabase).

Legend: [YOU] = only you can do it (accounts, passwords, payments). [CODE] = I add it to the app.

---------------------------------------------------------------------------------------------

## Step 0. App ID (decided)  [done]

The permanent app ID is **`com.fynux.mindshift`** (Flutter's placeholder `com.example.*` is rejected by Google Play).
It is set in `android/app/build.gradle.kts` (namespace + applicationId), the Kotlin package folders and the iOS bundle ID.
The ID can **never be changed after the first upload**. Play Console, RevenueCat and the service-account invite all use this exact ID.

## Step 1. Accounts to create  [YOU]

| Account | Link | Cost |
|---|---|---|
| Google Play Console developer account | play.google.com/console | US$25 one time. Needs ID verification (can take days) |
| Google payments profile (merchant) | inside Play Console → Setup | free; needed to sell subscriptions |
| Google Cloud Console | console.cloud.google.com | free (no billing needed for what we use) |
| RevenueCat | app.revenuecat.com | free until US$2.5k monthly tracked revenue |
| Supabase | supabase.com | free tier is enough to start |
| Brevo (email OTP) | brevo.com | free tier (300 emails/day) |

Use one Google account for Play Console and Cloud Console. Save every password in a password manager.
Personal developer accounts created after Nov 2023 must run a **closed test with at least 12 testers for
14 days** before they can publish to production. Start this early.

## Step 2. Release signing  [YOU run once, CODE already wired]

1. Create the upload key (run in PowerShell, keep the file safe, back it up):

   ```powershell
   keytool -genkey -v -keystore E:\fynux\keys\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Copy `android/key.properties.example` to `android/key.properties`, fill in the passwords and set
   `storeFile` to the full path of the `.jks`.
3. Both files are git-ignored. **Losing the keystore or leaking the passwords is serious.** Play also
   offers "Play App Signing" (on by default): Google keeps the real signing key, you only keep this upload key.

## Step 3. Build the first release file  [CODE + YOU]

```powershell
flutter build appbundle --release --dart-define-from-file=env/supabase.json
```

Output: `build/app/outputs/bundle/release/app-release.aab`. Raise `version:` in `pubspec.yaml`
(`1.0.0+1`, then `+2`, ...) for every upload.

## Step 4. Create the app in Play Console  [YOU]

1. Play Console → **Create app**: name "MindShift", default language, App, **Free** (subscriptions are
   in-app products, the app itself stays free to download).
2. **Testing → Internal testing → Create release** → upload the `.aab` → add your Gmail under "Testers" → roll out.
3. Fill **App content** (all required before production):
   - Privacy policy URL (a public page; say screen-time data stays on the device and what is synced).
   - Data safety form: email address, user-generated content (resolutions), purchase history. Not shared with third parties.
   - Target audience: 18+ (not a children's app). Ads: none.
   - **Accessibility service declaration** (video + justification): the opt-in scroll counter counts swipes on
     device only; nothing is transmitted. The in-app disclosure screen already exists.
   - **Foreground service** declaration (special use: floating score bubble) and **Display over other apps**.
   - `QUERY_ALL_PACKAGES`: justify as "the user picks which installed apps to limit". If Google pushes back,
     we replace it with a `<queries>` launcher-intent filter.
   - Usage Access (`PACKAGE_USAGE_STATS`): core purpose = screen-time analytics.
4. Store listing: 512×512 icon (`store/play_store_icon_512.png` is ready), 1024×500 feature graphic, ≥2 phone screenshots.
5. Health apps declaration: state that the Brain score is a behavioural index, **not** medical advice.

> Add the billing library **before** Step 6: Play only lets you create subscriptions once an uploaded build
> contains the `BILLING` permission. [CODE] adds `purchases_flutter` (it brings that permission); upload that build
> to Internal testing, then continue.

## Step 5. Supabase  [YOU + CODE]

1. supabase.com → **New project**. Name `mindshift`, a region near most of your users (e.g. Singapore for Asia, Frankfurt for Europe, N. Virginia for the Americas),
   and a strong **database password** (store it, you rarely need it again).
2. **Project Settings → API**: copy **Project URL** and the **anon / publishable key**.
   Put them in `env/supabase.json` (copy from `env/supabase.example.json`). **Never** use or copy the
   `service_role` / secret key into the app.
3. **SQL Editor** → paste all of `supabase/migrations/0001_init.sql` → Run. Check Table Editor: tables exist and
   show the RLS shield.
4. **Authentication → Providers → Email**: enable. Turn **off** "Confirm email via link"; we use the 6-digit code.
   **Authentication → Email Templates → Magic Link**: make the body contain `{{ .Token }}` (the code).
5. **Authentication → SMTP Settings → Custom SMTP** (Brevo): in Brevo go to SMTP & API → create an SMTP key. Host
   `smtp-relay.brevo.com`, port `587`, username = your Brevo login, password = the SMTP key, sender = a verified
   sender address. Set OTP expiry (5-10 min) and rate limits under Authentication → Rate limits.
6. Deploy the webhook (after Step 7 gives you a secret value):

   ```powershell
   npm i -g supabase
   supabase login
   supabase link --project-ref YOUR-PROJECT-REF
   supabase secrets set RC_WEBHOOK_SECRET=PASTE-A-LONG-RANDOM-STRING
   supabase functions deploy revenuecat-webhook --no-verify-jwt
   ```

   Function URL: `https://YOUR-PROJECT-REF.supabase.co/functions/v1/revenuecat-webhook`

## Step 6. Google Cloud project + service account (lets RevenueCat read Play)  [YOU]

1. console.cloud.google.com → project picker → **New project** → "MindShift Billing".
2. **APIs & Services → Library**: enable **Google Play Android Developer API** and
   **Google Play Developer Reporting API**. Also enable **Cloud Pub/Sub API** (for real-time notifications).
3. **IAM & Admin → Service accounts → Create service account** → name `revenuecat` → finish.
4. Open it → **Keys → Add key → Create new key → JSON**. A `.json` downloads. This file is a secret:
   store it outside the project, never commit it. (RevenueCat is the only place it is uploaded.)
5. In **IAM** give that service account the role **Pub/Sub Admin** (RevenueCat uses it to create the notification topic).
6. **Play Console → Users and permissions → Invite new users**: paste the service account's email
   (`revenuecat@<project>.iam.gserviceaccount.com`), and grant app permissions:
   *View app information and download bulk reports*, *View financial data*, *Manage orders and subscriptions*.
   Apply to the MindShift app.
7. Wait: permissions can take **up to 36 hours** to start working. RevenueCat shows a validation error until then.

## Step 7. Subscriptions in Play Console  [YOU]

Play Console → your app → **Monetize with Play → Products → Subscriptions → Create subscription**.

1. Product ID: `mindshift_pro` (cannot change later), name "MindShift Pro".
2. **Add a base plan** twice:
   - ID `monthly`: billing period 1 month, auto-renewing, set a price (e.g. USD; Play converts it to local currencies).
   - ID `annual`: billing period 1 year, auto-renewing, price (typically ~40% below 12 × monthly).
3. On each base plan **Add offer** → type **Free trial** → duration **7 days** → eligibility "New customer acquisition".
   This is what creates the "7-day free trial".
4. **Activate** the base plans and offers. (Status must be Active, otherwise RevenueCat cannot import them.)
5. **Monetization setup → Real-time developer notifications**: leave for Step 8, RevenueCat gives you the topic name.

## Step 8. RevenueCat  [YOU]

1. app.revenuecat.com → create account → **New project** "MindShift".
2. **Add app → Play Store**: app name, **package name** = your final ID from Step 0.
3. **Service account credentials**: upload the JSON from Step 6. Wait for the green "valid" tick.
4. Click **Connect to Google / set up real-time developer notifications**. RevenueCat shows a Pub/Sub topic like
   `projects/…/topics/…`. Paste it in Play Console → **Monetization setup → Real-time developer notifications**
   (topic name) → save → "Send test notification".
5. **Product catalog → Products → Import from Play Store**: select `mindshift_pro:monthly` and `mindshift_pro:annual`.
6. **Entitlements → New** → identifier `pro` → attach both products. (The app checks only `pro`.)
7. **Offerings → New** → `default` → add two packages: **Monthly** (`$rc_monthly`) and **Annual** (`$rc_annual`),
   each pointing at the matching product. Mark `default` as **Current**.
8. **API keys**: copy the **Public SDK key** for Android (starts with `goog_`) into `env/supabase.json` as
   `REVENUECAT_ANDROID_KEY`. Do not use the secret keys in the app.
9. **Integrations → Webhooks → Add**: URL from Step 5.6, Authorization header `Bearer <the RC_WEBHOOK_SECRET value>`,
   events: all, environment: both. Use "Send test event" to confirm it returns 200.

## Step 9. Test before launch  [YOU]

1. Play Console → **Setup → License testing**: add your Gmail as a license tester (you can buy without being charged).
2. Install from the **Internal testing** link (not by `flutter run`), sign in with the tester Gmail.
3. Start the trial. In sandbox, a "7-day trial" and monthly renewals are accelerated (minutes). Check that:
   RevenueCat → Customers shows the purchase; Supabase → `subscriptions` row becomes `pro` / `trialing`;
   cancel → status stays active until expiry, then `expired`; the app unlocks and relocks Pro features.
4. Closed test with 12+ testers for 14 days, then **Production → Create release**.

---------------------------------------------------------------------------------------------

## What is already done in the project

- Launcher icon (adaptive, round, themed/monochrome, legacy) and Play Store 512 icon: `store/play_store_icon_512.png`.
- Release signing wiring (`android/app/build.gradle.kts`, `android/key.properties.example`).
- Supabase schema + RLS + free-plan trigger: `supabase/migrations/0001_init.sql`.
- RevenueCat → Supabase webhook function: `supabase/functions/revenuecat-webhook/index.ts` (not yet deployed or tested).
- Credential loading: `lib/core/env.dart`, `env/supabase.example.json`.
- Plans screen and Pro feature gates.

## Still to build in the app  [CODE]

1. `purchases_flutter`: configure with the `goog_` key, `Purchases.logIn(supabaseUserId)`, show real prices
   from the `default` offering on the Plans screen, buy / restore, and set `isPro` from the `pro` entitlement.
2. `supabase_flutter`: email-OTP sign-in screen, guest-data merge, background sync of the tables in `docs/BACKEND.md`.
3. Switch the Pro preview toggle to a debug-only option.
